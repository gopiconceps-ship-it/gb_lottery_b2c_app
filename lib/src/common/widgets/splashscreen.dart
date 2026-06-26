import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:gb_lottery/src/app/app_theme.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final String iconLogo = "assets/images/auth/logo.webp";

  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    // ✅ Small delay just for logo visibility — not 3 seconds
    await Future.delayed(const Duration(milliseconds: 400));

    final prefs = await SharedPreferences.getInstance();
    final alreadyGranted = prefs.getBool('permissions_granted') ?? false;

    // ✅ Skip permission request entirely if already done before
    if (!alreadyGranted) {
      final statuses = await [
        Permission.notification,
        Permission.camera,
        Permission.locationWhenInUse,
        Permission.photos,
        Permission.storage,
      ].request();

      final allGranted = statuses.values.every((s) => s.isGranted);
      if (allGranted) {
        await prefs.setBool('permissions_granted', true);
      }
    }

    if (!mounted) return;
    context.go('/onboarding');
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    const figmaWidth = 390.0;
    final scale = (size.width / figmaWidth).clamp(0.8, 1.4);
    final logoSize = 110 * scale;

    return Scaffold(
      backgroundColor: theme.context.of(context).scaffoldBackgroundColor,
      body: Center(
        child: Image.asset(
          iconLogo,
          width: logoSize,
          height: logoSize,
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}