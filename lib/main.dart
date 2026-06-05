import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:repair_man_test/auth/AuthWrapper.dart';
import 'package:repair_man_test/pages/SplashScreen.dart';
import 'package:repair_man_test/routes/DynamicRoutes.dart';
import 'package:repair_man_test/ui/app_components.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: ' Man',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: AppColors.bg,
        colorScheme: const ColorScheme.dark(
          primary: AppColors.primary,
          onPrimary: AppColors.bg,
          surface: AppColors.surface,
          onSurface: Colors.white,
        ),
        dialogTheme:
            const DialogThemeData(backgroundColor: AppColors.card),
        snackBarTheme: const SnackBarThemeData(
          backgroundColor: AppColors.card,
          contentTextStyle: TextStyle(color: Colors.white),
        ),
      ),
      home: SplashScreen(nextScreen: AuthWrapper()),
      onGenerateRoute: generateRoute,
    );
  }
}
