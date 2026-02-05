import 'package:flutter/material.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_instance/src/extension_instance.dart';

import '../controllers/auth_controller.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AuthController authController = Get.find<AuthController>();
    return Scaffold(
    appBar: AppBar(
      title: Text("Home Screen"),
    ),
      body: Column(
        children: [
          Center(
            child: Text("${authController.user?.displayName}"),
          ),
          TextButton(onPressed: (){
            authController.logoutController();
          }, child: Text("Logout"))
        ],
      ),
    );
  }
}
