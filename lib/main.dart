import 'package:firebase_complet_project/screens/auth/login_screen.dart';
import 'package:firebase_complet_project/screens/auth/otp_screen.dart';
import 'package:firebase_complet_project/screens/auth/phone_screen.dart';
import 'package:firebase_complet_project/screens/auth/signup_screen.dart';
import 'package:firebase_complet_project/screens/home_screen.dart';
import 'package:firebase_complet_project/screens/splash/splash_screen.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'bindings/auth_binding.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(MyApp());
}
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      initialRoute: '/splash',
      getPages: [
        GetPage(name: '/splash', page: () => SplashScreen(),binding: AuthBinding()),
        GetPage(name: '/login', page: () => LoginScreen(), binding: AuthBinding(),),
        GetPage(name: '/signup', page: () => SignupScreen(), binding: AuthBinding(),),
        GetPage(name: '/phone', page: () => PhoneScreen(), binding: AuthBinding(),),
        GetPage(name: '/otp', page: () => OtpScreen(), binding: AuthBinding(),),
        GetPage(name: '/home', page: () => HomeScreen()),
      ],
    );
  }
}
