import 'package:buah_hati/data/services/navigation_service.dart';
import 'package:buah_hati/utils/app_colors.dart';
import 'package:buah_hati/utils/app_routes.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    _checkLoginWithFirebase();
  }

  Future<void> _checkLoginWithFirebase() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        // Optionally refresh user data
        await user.reload();
        final refreshedUser = FirebaseAuth.instance.currentUser;
        if (refreshedUser != null) {
          // WidgetsBinding.instance.addPostFrameCallback((_) {
          // if (!mounted) return;
          NavigationService.pushAndRemoveUntil(AppRoutes.home);
          // });
          return;
        }
      }
      WidgetsBinding.instance.addPostFrameCallback((_) {
        // if (!mounted) return;
        NavigationService.pushAndRemoveUntil(AppRoutes.login);
      });
    } catch (_) {
      // On error, navigate to login as a safe fallback
      WidgetsBinding.instance.addPostFrameCallback((_) {
        // if (!mounted) return;
        NavigationService.pushAndRemoveUntil(AppRoutes.login);
      });
    }
  }

  // _navigateToHome() async {
  //   Future.delayed(const Duration(seconds: 3), () {
  //     // getIt.get<NoteBloc>().add(GetNotes());
  //     NavigationService.pushAndRemoveUntil(AppRoutes.home);
  //   });
  // }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: MediaQuery.of(context).size.width,
        height: MediaQuery.of(context).size.height,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.primaryColor,
              AppColors.secondaryColor,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.backgroundColor,
                  borderRadius: BorderRadius.circular(100),
                ),
                child: Image.asset(
                  'assets/images/buah hati.png',
                  width: 150,
                  height: 150,
                ),
              ),
              Text(
                'SAMUDRA',
                style: Theme.of(context).textTheme.displayMedium!.copyWith(
                      color: AppColors.backgroundColor,
                    ),
              ),
              const SizedBox(
                height: 8,
              ),
              const Text(
                'Salam sapa untuk ODHA di Pusakanagara',
                style: TextStyle(
                  color: AppColors.backgroundColor,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
