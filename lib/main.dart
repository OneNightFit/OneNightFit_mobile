import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:onenightfit_mobile/core/services/auth_service.dart';
import 'package:onenightfit_mobile/core/theme/app_theme.dart';
import 'package:onenightfit_mobile/screens/home_screen.dart';

const _devUser = String.fromEnvironment('DEV_USER');
const _devPass = String.fromEnvironment('DEV_PASS');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (kDebugMode && _devUser.isNotEmpty && _devPass.isNotEmpty) {
    try {
      await AuthService.login(_devUser, _devPass);
    } catch (e) {
      debugPrint('Login dev gagal: $e');
    }
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'OneNightFit',
      theme: AppTheme.dark,
      home: const HomeScreen(),
    );
  }
}
