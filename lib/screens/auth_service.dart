// lib/auth_service.dart
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  // 1️ Sign Up Email/Password
  static Future<void> signUp(String email, String password) async {
    try {
      UserCredential userCred = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(email: email, password: password);

      String uid = userCred.user!.uid;

      // دخلو info تاع المستخدم للـ Firestore
      await FirebaseFirestore.instance.collection("users").doc(uid).set({
        "email": email,
        "role": "stagiaire", // default
        "createdAt": Timestamp.now(),
      });

      print("User created and saved to Firestore!");
    } catch (e) {
      print("SignUp Error: $e");
    }
  }

  //  Login Email/Password
  static Future<void> login(String email, String password) async {
    try {
      UserCredential userCred = await FirebaseAuth.instance
          .signInWithEmailAndPassword(email: email, password: password);

      String uid = userCred.user!.uid;

      DocumentSnapshot userDoc = await FirebaseFirestore.instance
          .collection("users")
          .doc(uid)
          .get();

      print("Logged in! User role: ${userDoc['role']}");
    } catch (e) {
      print("Login Error: $e");
    }
  }

  // Google Sign-In
  static Future<void> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) return; // المستخدم الغى العملية

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      UserCredential userCred = await FirebaseAuth.instance
          .signInWithCredential(credential);

      String uid = userCred.user!.uid;

      // تحقق إذا المستعمل جديد، دخلو Firestore
      DocumentSnapshot doc = await FirebaseFirestore.instance
          .collection("users")
          .doc(uid)
          .get();

      if (!doc.exists) {
        await FirebaseFirestore.instance.collection("users").doc(uid).set({
          "email": userCred.user!.email,
          "role": "stagiaire", // default
          "createdAt": Timestamp.now(),
        });
      }

      print("Google login successful!");
    } catch (e) {
      print("Google Sign-In Error: $e");
    }
  }

  // Forget Password
  static Future<void> resetPassword(String email) async {
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      print("Password reset email sent!");
    } catch (e) {
      print("Reset Password Error: $e");
    }
  }
}
