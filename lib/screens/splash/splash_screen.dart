import 'package:firebase_complet_project/screens/auth/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/auth_controller.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final AuthController authController = Get.find<AuthController>();
  @override
  void initState() {
    super.initState();
    authController.loginCheckController();
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(child: CircleAvatar(),),
    );
  }
}
