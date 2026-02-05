import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_instance/src/extension_instance.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:pin_code_fields/pin_code_fields.dart';

import '../../controllers/auth_controller.dart';

class OtpScreen extends StatelessWidget {
  const OtpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AuthController authController = Get.find<AuthController>();
    return Scaffold(
      appBar: AppBar(),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20.0,vertical: 20),
        child: Column(
         children: [
           Center(
             child: Text("Verification",style: TextStyle(fontWeight: FontWeight.bold,fontSize: 30),),
           ),
           const SizedBox(height: 10,),
           Center(
             child: Text("Enter the code send to the number",style: TextStyle(fontWeight: FontWeight.w300,fontSize: 18),),
           ),
           const SizedBox(height: 10,),
           Center(
             child: Text("+91 7783065335",style: TextStyle(fontWeight: FontWeight.w400,fontSize: 18),),
           ),
           const SizedBox(height: 20,),
           PinCodeTextField(
             controller: authController.otpController,
             appContext: context,
             length: 6,
             animationType: AnimationType.fade,
             cursorColor: Colors.black,
             keyboardType: TextInputType.number,
             enableActiveFill: true,
             mainAxisAlignment: MainAxisAlignment.spaceBetween,
             pinTheme: PinTheme(
               shape: PinCodeFieldShape.box,
               borderRadius: BorderRadius.circular(8),
               fieldHeight: 55,
               fieldWidth: 50,
               activeColor: Colors.blue,
               selectedColor: Colors.blue,
               inactiveColor: Colors.grey.shade400,

               activeFillColor: Colors.white,
               selectedFillColor: Colors.white,
               inactiveFillColor: Colors.grey.shade100,

             ),
             animationDuration: const Duration(milliseconds: 300),
             onChanged: (value) {

             },
           ),
           const SizedBox(height: 15),

           /// Submit Bottom
           ///
           GetBuilder<AuthController>(builder: (controller) {
             return  SizedBox(
               width: double.infinity,
               child: ElevatedButton(
                 style: ElevatedButton.styleFrom(
                   padding: const EdgeInsets.symmetric(vertical: 14),
                   backgroundColor: Colors.red,
                   shape: RoundedRectangleBorder(
                     borderRadius: BorderRadius.circular(10),
                   ),
                 ),

                 onPressed: () async {
                   if (authController.otpController.text.length != 6) {
                     Get.snackbar("Error", "Please enter valid OTP");
                     return;
                   }

                   await controller.verifyOtpController(
                     authController.otpController.text.trim(),
                   );
                 },

                 child:  Text(
                   controller.isNumberLogin  ? "Please wait..." : "Continue",
                   style: TextStyle(
                     fontSize: 18,
                     color: Colors.white,
                     fontWeight: FontWeight.bold,
                   ),
                 ),
               ),
             );
           },)

         ],
        ),
      ),
    );
  }
}
