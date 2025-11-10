import 'package:buah_hati/data/services/navigation_service.dart';
import 'package:buah_hati/utils/app_colors.dart';
import 'package:buah_hati/utils/app_routes.dart';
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
    _navigateToHome();
  }

  _navigateToHome() async {
    Future.delayed(const Duration(seconds: 3), () {
      // getIt.get<NoteBloc>().add(GetNotes());
      NavigationService.pushAndRemoveUntil(AppRoutes.home);
    });
  }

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
                'Buah Hati',
                style: Theme.of(context).textTheme.displaySmall!.copyWith(
                      color: AppColors.backgroundColor,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
