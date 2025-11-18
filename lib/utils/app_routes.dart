import 'package:buah_hati/use_case/home_page/home_page.dart';
import 'package:buah_hati/use_case/login/login_page.dart';
import 'package:buah_hati/use_case/register/register_page.dart';
import 'package:buah_hati/use_case/splash/pages/splash_page.dart';
import 'package:flutter/material.dart';

class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';
  static const String notes = '/notes';
  static const String searchNotes = '/searchNotes';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return MaterialPageRoute(builder: (_) => const SplashPage());
      case login:
        return MaterialPageRoute(builder: (_) => const LoginPage());
      case register:
        return MaterialPageRoute(builder: (_) => const RegisterPage());
      case home:
        return MaterialPageRoute(builder: (_) => const HomePage());
      // case notes:
      //   return MaterialPageRoute(builder: (_) => const NotesPage());
      // case searchNotes:
      //   return MaterialPageRoute(
      //       builder: (_) => SearchNotePage(
      //             notes: settings.arguments as List<Note>,
      //           ));
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(
              child: Text('No route defined for ${settings.name}'),
            ),
          ),
        );
    }
  }
}
