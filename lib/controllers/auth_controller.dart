import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_complet_project/services/auth_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AuthController extends GetxController {
  final AuthService _authService = AuthService();

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final numberController = TextEditingController();
  final otpController = TextEditingController();

  User? user;

  bool isEmailAndPassword = false;
  bool isNumberLogin = false;
  bool isGoogleLogin = false;
  String _verificationId = "";

  Future<void> signUpEmailAndPasswordController() async {
    String name = nameController.text.trim();
    String email = emailController.text.trim();
    String password = passwordController.text.trim();

    if (name.isEmpty || email.isEmpty || password.isEmpty) {
      Get.snackbar("Error", "All fields are required");
      return;
    }

    try{
      isEmailAndPassword = true;
      update();

      User? newUser = await _authService.signUpEmailAndPassword(name, email, password);
      if (newUser != null) {
        user = newUser;
        Get.snackbar("Success", "Signup Successful");
        Get.offAllNamed('/login');
      }

    }catch(error){
      Get.snackbar("Error", "Something went wrong : $error");
    }finally {
      isEmailAndPassword = false;
      update();
    }
  }
  Future<void> loginEmailAndPasswordController() async {
    String email = emailController.text.trim();
    String password = passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      Get.snackbar("Error", "All fields are required");
      return;
    }

    try{
      isEmailAndPassword = true;
      update();

      User? oldUser = await _authService.loginEmailAndPassword(email, password);
      if (oldUser != null) {
        user = oldUser;
        Get.snackbar("Success", "Login Successful");
        Get.offAllNamed('/home');
      }

    }catch(error){
      Get.snackbar("Error", "Something went wrong : $error");
    }finally {
      isEmailAndPassword = false;
      update();
    }
  }
  Future<void> loginWithGoogleController() async {
    try {
      isGoogleLogin = true;
      update();

      User? loggedInUser = await _authService.signInWithGoogle();

      if (loggedInUser != null) {
        user = loggedInUser;
        Get.snackbar("Success", "Welcome ${user!.displayName}");
        Get.offAllNamed('/home');
      } else {
        Get.snackbar("Error", "Google Sign-In cancelled");
      }
    } catch (error) {
      Get.snackbar("Error", "Google login failed");
    } finally {
      isGoogleLogin = false;
      update();
    }
  }
  Future<void> loginWithNumberController(String number) async {
    if (number.isEmpty) {
      Get.snackbar("Error", "Enter phone number");
      return;
    }

    isNumberLogin = true;
    update();

    await _authService.loginWithNumber(
      number,
      onCodeSent: (vid) {
        _verificationId = vid;
        isNumberLogin = false;
        update();
        Get.toNamed('/otp');
      },
      onVerified: () {
        isNumberLogin = false;
        update();
        Get.offAllNamed('/home');
      },
      onError: (error) {
        isNumberLogin = false;
        update();
        Get.snackbar("Error", error);
      },
    );
  }
  Future<void> verifyOtpController(String otp) async {
    try {
      isNumberLogin = true;
      update();

      PhoneAuthCredential credential =
      PhoneAuthProvider.credential(
        verificationId: _verificationId, // ✅ controller ka value
        smsCode: otp,
      );

      UserCredential userCredential =
      await FirebaseAuth.instance.signInWithCredential(credential);

      user = userCredential.user;

      if (user != null) {
        Get.snackbar("Success", "Login Successful");
        Get.offAllNamed('/home');
      }
    } catch (e) {
      Get.snackbar("Error", "Invalid OTP");
    } finally {
      isNumberLogin = false;
      update();
    }
  }
  Future<void> loginCheckController() async {
    User? currentUser = await _authService.checkLoginStatus();
    if (currentUser != null) {
      user = currentUser;
      Get.offAllNamed('/home');
    } else {
      Get.offAllNamed('/login');
    }
  }
  Future<void> logoutController() async {
    await _authService.logoutUser();
  }

}