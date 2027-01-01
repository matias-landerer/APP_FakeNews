import 'package:flutter/material.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'auth_guard.dart';
import 'guest_guard.dart';
import 'login_page.dart';
import 'home_page.dart';
import 'register_page.dart';
import 'show_data.dart';
import 'info.dart';
import 'install_page.dart';
import 'session.dart';
import 'buy_credits_page.dart';
import 'welcome_page.dart';
import 'parametros.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  usePathUrlStrategy();
  final userId = await getSession();
  runApp(MyApp(initialUserId: userId));
}

class MyApp extends StatelessWidget {
  final String? initialUserId;
  const MyApp({super.key, this.initialUserId});

  @override
  Widget build(BuildContext context) {
    const primary = Color(0xFFE4E4D8);
    const secondary = Color(0xFFEF342A);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: secondary,
          primary: secondary,
          secondary: secondary,
          surface: Colors.white,
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: primary,
        appBarTheme: const AppBarTheme(
          backgroundColor: primary,
          foregroundColor: Color(0xFF1D1D1B),
          elevation: 0,
          centerTitle: false,
          titleTextStyle: TextStyle(
            color: Color(0xFF1D1D1B),
            fontSize: 22,
            fontWeight: FontWeight.w700,
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: secondary, width: 1.5),
          ),
          labelStyle: const TextStyle(color: Color(0xFF6C6C66)),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: secondary,
            foregroundColor: Colors.white,
            minimumSize: const Size.fromHeight(52),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            textStyle: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 16,
            ),
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: secondary,
            textStyle: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      ),
      initialRoute: initialUserId != null ? "/home" : "/welcome",
      onGenerateInitialRoutes: initialUserId != null
          ? (route) => [
                MaterialPageRoute(
                  builder: (_) => const HomePage(),
                  settings: RouteSettings(
                    name: "/home",
                    arguments: initialUserId,
                  ),
                ),
              ]
          : null,
      routes: {
        "/welcome": (context) => const GuestGuard(child: WelcomePage()),
        "/login": (context) => const GuestGuard(child: LoginPage()),
        "/register": (context) => const GuestGuard(child: RegisterPage()),
        "/home": (context) => AuthGuard(
              builder: (userId) => HomePage(initialUserId: userId),
            ),
        "/statistics": (context) => AuthGuard(
              builder: (userId) => ShowDataPage(initialUserId: userId),
            ),
        "/info": (context) => const InfoPage(),
        "/install": (context) => const InstallPage(),
        if (PAYMENTS_ENABLED)
          "/buy-credits": (context) => AuthGuard(
                builder: (userId) => BuyCreditsPage(initialUserId: userId),
              ),
      },
      onUnknownRoute: (settings) => MaterialPageRoute(
        builder: (_) => const GuestGuard(child: WelcomePage()),
        settings: const RouteSettings(name: "/welcome"),
      ),
    );
  }
}