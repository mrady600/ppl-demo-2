import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'core/controllers/config_controller.dart';
import 'core/services/sync_service.dart';
import 'core/theme/theme.dart';
import 'features/auth/auth_controller.dart';
import 'features/auth/splash_screen.dart';
import 'features/auth/login_screen.dart';
import 'features/home/home_screen.dart';
import 'features/home/home_controller.dart';
import 'features/history/history_screen.dart';
import 'features/manage/manage_days_screen.dart';
import 'features/progress/progress_screen.dart';
import 'features/profile/profile_screen.dart';
import 'features/workout/workout_selection_screen.dart';
import 'features/workout/logging_screen.dart';
import 'features/workout/summary_screen.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // ── Permanent singletons ──────────────────────────────
  Get.put(AuthController(),    permanent: true);
  Get.put(ConfigController(),  permanent: true);
  SyncService.instance.init();

  runApp(const MyPPLGymApp());
}

class MyPPLGymApp extends StatelessWidget {
  const MyPPLGymApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'My PPL Gym',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      initialRoute: '/splash',
      getPages: [
        GetPage(name: '/splash',  page: () => const SplashScreen()),
        GetPage(name: '/login',   page: () => const LoginScreen()),
        GetPage(
          name: '/home',
          page: () => const HomeScreen(),
          binding: BindingsBuilder(() {
            Get.delete<HomeController>(force: true);
            Get.put(HomeController());
          }),
        ),
        GetPage(name: '/history',           page: () => const HistoryScreen()),
        GetPage(name: '/progress',          page: () => const ProgressScreen()),
        GetPage(name: '/profile',           page: () => const ProfileScreen()),
        GetPage(name: '/manage-days',       page: () => const ManageDaysScreen()),
        GetPage(name: '/workout-selection', page: () => const WorkoutSelectionScreen()),
        GetPage(name: '/logging',           page: () => const LoggingScreen()),
        GetPage(name: '/summary',           page: () => const SummaryScreen()),
      ],
    );
  }
}