import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<User?> signUpEmailAndPassword(String name, String email, String password) async {
    try {
      UserCredential userCredential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      User? user = userCredential.user;
      if (user != null) {
        await _firestore.collection("users").doc(user.uid).set({
          "uid": user.uid,
          "name": name,
          "email": email,
          "createdAt": FieldValue.serverTimestamp(),
        });
      }
      return user;
    } on FirebaseException catch (error) {
      if (error.code == 'weak-password') {
        Get.snackbar("Failed", "Weak Password");
      } else if (error.code == 'email-already-in-use') {
        Get.snackbar("Failed", "Email already in use");
      } else {
        Get.snackbar("Failed", error.code);
      }
    } catch (error) {
      print("Unknown error: $error");
    }
    return null;
  }
  Future<User?> loginEmailAndPassword(String email, String password) async {
     try{
       UserCredential userCredential = await _firebaseAuth.signInWithEmailAndPassword(email: email, password: password);
       User? user = userCredential.user;
       if (user != null) {
          String? name = await getCurrentUserData(user.uid);
          await user.updateDisplayName(name); // displayName update
          await user.reload(); // FirebaseAuth user ko refresh
          user = FirebaseAuth.instance.currentUser;
       }
       return user;
     }on FirebaseException catch(error){
       if (error.code == 'user-not-found') {
         Get.snackbar("Login Failed", "No user found for this email");
       } else if (error.code == 'wrong-password') {
         Get.snackbar("Login Failed", "Incorrect password");
       } else {
         Get.snackbar("Login Failed", error.code);
       }
     }catch(error){
       print("Unknown error: $error");
     }
     return null;
  }
  Future<User?> signInWithGoogle() async {
    try{
      final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) return null;
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      UserCredential userCredential = await _firebaseAuth.signInWithCredential(credential);
      User? user = userCredential.user;
      if(user != null){
        final doc = await _firestore.collection("users").doc(user.uid).get();
        await user.updateDisplayName(user.displayName);
        if(!doc.exists){
          await _firestore.collection("users").doc(user.uid).set({
            "uid": user.uid,
            "name": user.displayName ?? "",
            "email": user.email ?? "",
            "createdAt": FieldValue.serverTimestamp(),
          });
        }
      }
      return user;
    }catch(error){
      Get.snackbar("Error", "Google Sign-In failed: $error");
      return null;
    }
  }
  Future<void> loginWithNumber(String number, {required Function(String verificationId) onCodeSent, required Function() onVerified, required Function(String error) onError,}) async {
    try {
      await FirebaseAuth.instance.verifyPhoneNumber(
        phoneNumber: '+91$number',

        verificationCompleted: (PhoneAuthCredential credential) async {
          await _firebaseAuth.signInWithCredential(credential);
          onVerified();
        },

        verificationFailed: (FirebaseAuthException e) {
          onError(e.message ?? "Verification failed");
        },

        codeSent: (String verificationId, int? resendToken) {
          onCodeSent(verificationId);
        },

        codeAutoRetrievalTimeout: (String verificationId) {},
      );
    } catch (e) {
      onError("Something went wrong");
    }
  }

  Future<String?> getCurrentUserData(String uid) async {
    try{
      DocumentSnapshot documentSnapshot = await _firestore.collection("users").doc(uid).get();
      if (documentSnapshot.exists) {
        return documentSnapshot['name'];
      }
    }catch(error){
      print("Error fetching name: $error");
    }
    return null;
  }
  Future<User?> checkLoginStatus() async {
    await Future.delayed(Duration(seconds: 2));
    return _firebaseAuth.currentUser;
  }
  Future<void> logoutUser() async {
    try {
      await _firebaseAuth.signOut();
      Get.offAllNamed('/login');
    } catch (e) {
      Get.snackbar("Error", "Logout failed");
    }
  }
}