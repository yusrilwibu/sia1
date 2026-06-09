import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'features/auth/providers/auth_provider.dart';
import 'features/assignment/providers/assignment_provider.dart';
import 'features/auth/screens/splash_screen.dart';
import 'features/auth/screens/login_screen.dart';
import 'features/auth/screens/change_password_screen.dart';
import 'features/auth/screens/forgot_password_screen.dart';
import 'features/angket/angket_screen.dart';
import 'features/dashboard/home_screen.dart';
import 'features/admin/admin_screen.dart';
import 'features/dosen/dosen_screen.dart';
import 'features/prodi/prodi_screen.dart';

import 'core/providers/theme_provider.dart';
import 'core/widgets/smooth_scroll_behavior.dart';
import 'features/khs/khs_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(statusBarColor: Colors.transparent));
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => AssignmentProvider()..loadData()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, _) {
          return MaterialApp(
            title: 'E-Learning STMIK KAPUTAMA',
            debugShowCheckedModeBanner: false,
            scrollBehavior: const SmoothScrollBehavior(),
            builder: (context, child) {
              final mq = MediaQuery.of(context);
              return MediaQuery(
                data: mq.copyWith(
                  textScaler: TextScaler.linear(mq.textScaler.scale(1.0).clamp(0.85, 1.15)),
                ),
                child: child ?? const SizedBox.shrink(),
              );
            },
            themeMode: themeProvider.themeMode,
            theme: ThemeData(
              useMaterial3: true,
              brightness: Brightness.light,
              colorScheme: ColorScheme.fromSeed(
                seedColor: const Color(0xFF1565C0),
                brightness: Brightness.light,
              ),
              scaffoldBackgroundColor: const Color(0xFFF2F2F2),
              cardColor: Colors.white,
              fontFamily: 'Roboto',
              appBarTheme: const AppBarTheme(backgroundColor: Colors.white, foregroundColor: Color(0xFF1A1A2E), elevation: 0),
              elevatedButtonTheme: ElevatedButtonThemeData(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1565C0), foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
            ),
            darkTheme: ThemeData(
              useMaterial3: true,
              brightness: Brightness.dark,
              colorScheme: ColorScheme.fromSeed(
                seedColor: const Color(0xFF3B82F6),
                brightness: Brightness.dark,
              ).copyWith(background: const Color(0xFF0F172A)),
              scaffoldBackgroundColor: const Color(0xFF0F172A),
              cardColor: const Color(0xFF1E293B),
              dialogBackgroundColor: const Color(0xFF1E293B),
              bottomSheetTheme: const BottomSheetThemeData(
                backgroundColor: Color(0xFF1E293B),
              ),
              fontFamily: 'Roboto',
              appBarTheme: const AppBarTheme(backgroundColor: Color(0xFF1E293B), foregroundColor: Colors.white, elevation: 0),
              elevatedButtonTheme: ElevatedButtonThemeData(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF3B82F6), foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
            ),
            initialRoute: '/',
            routes: {
              '/': (_) => const SplashScreen(),
              '/login': (_) => const LoginScreen(),
              '/home': (_) => const HomeScreen(),
              '/admin': (_) => const AdminScreen(),
              '/changePassword': (_) => const ChangePasswordScreen(),
              '/forgotPassword': (_) => const ForgotPasswordScreen(),
              '/angket': (_) => const AngketScreen(),
              '/khs': (_) => const KhsScreen(),
              '/dosen': (_) => const DosenScreen(),
              '/prodi': (_) => const ProdiScreen(),
            },
          );
        },
      ),
    );
  }
}
