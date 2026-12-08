// main.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

// Import your custom User model
import 'package:balansing/models/user_model.dart' as app_user;

// Import your AuthService
import 'package:balansing/services/auth_services.dart';

// Import your new RiwayatProvider
import 'package:balansing/providers/KaderProvider.dart';
import 'package:balansing/providers/IbuProvider.dart';

// Other screens
import 'package:balansing/screens/onboarding_screen.dart';
import 'package:balansing/screens/Kader/kader_dahboard_screen.dart';
import 'package:balansing/screens/Ibu/ibu_dashboard_screen.dart';
import 'package:balansing/models/filter_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  final prefs = await SharedPreferences.getInstance();
  await initializeDateFormatting('id_ID', null);
  await app_user.User.loadFromPrefs();

  try {
    await dotenv.load(fileName: ".env");
    print('DEBUG: File .env berhasil dimuat.');
  } catch (e) {
    print('ERROR: Gagal memuat file .env: $e');
  }

  runApp(
    // Gunakan MultiProvider untuk mendaftarkan semua provider
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => DashboardProvider()),
        ChangeNotifierProvider.value(value: app_user.User.instance),
        ChangeNotifierProvider(
          create: (_) => FilterModel(), // Daftarkan FilterModel
        ),

        // Daftarkan provider baru untuk riwayat
        ChangeNotifierProvider(create: (_) => RiwayatProvider()),
        ChangeNotifierProvider(create: (_) => ProfileProvider()),
        ChangeNotifierProvider(create: (_) => RecapProvider()),
        ChangeNotifierProvider(create: (_) => DashboardIbuProvider()),
        ChangeNotifierProvider(create: (_) => RecapIbuProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff0678FF)),
        useMaterial3: true,
        navigationBarTheme: NavigationBarThemeData(
          labelTextStyle: WidgetStatePropertyAll(
              GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.w700)),
        ),
      ),
      home: Consumer<app_user.User>(
        builder: (context, user, child) {
          final authService = AuthService();

          if (authService.isUserTokenNullOrEmpty()) {
            print(
                'DEBUG: User token is null or empty. Navigating to OnboardingScreen.');
            return const OnboardingScreen();
          } else {
            final String? userType = authService.getUserType();
            print('DEBUG: User token exists. User type: $userType');

            if (userType == 'KADER') {
              // Jika user adalah kader, kita bisa mengarahkannya ke halaman yang relevan
              // seperti KaderDashboardScreen yang mungkin mengandung RiwayatScreen.
              return const KaderDashboardScreen();
            } else if (userType == 'IBU') {
              return const IbuDashboardScreen();
            } else {
              print(
                  'DEBUG: Unknown user type or empty. Navigating to OnboardingScreen.');
              return const OnboardingScreen();
            }
          }
        },
      ),
    );
  }
}
