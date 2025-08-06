import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:instagram/models/user_model.dart';
import 'package:instagram/resources/Cloudinary_Storage_Methods.dart';

class AuthMethods {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firebase = FirebaseFirestore.instance;

  // get user data

  Future<UserModel> getUserData() async {
    User currentUser = _auth.currentUser!;

    DocumentSnapshot snap =
        await _firebase.collection('users').doc(currentUser.uid).get();

    return UserModel.fromSnap(snap);
  }

  // SIGN UP METHOD
  Future<String> signUp({
    required String username,
    required String email,
    required String password,
    required String bio,
    required Uint8List file,
  }) async {
    String res = 'Some error occurred';

    try {
      // Check if fields are valid
      if (username.trim().isEmpty ||
          email.trim().isEmpty ||
          password.trim().isEmpty ||
          bio.trim().isEmpty ||
          file.isEmpty) {
        return 'Please fill in all fields.';
      }

      // Create user
      UserCredential cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      // Upload profile picture
      String photoUrl = await CloudinaryStorageMethods().uplodImageToStorage(
        'PostsAndProfileImages',
        file,
        false
      );

      UserModel _user = UserModel(
        email: email,
        uid: cred.user!.uid,
        photoUrl: photoUrl,
        username: username,
        bio: bio,
        followers: [],
        following: [],
      );

      // Store user data in Firestore (NO password stored)
      await _firebase
          .collection('users')
          .doc(cred.user!.uid)
          .set(_user.toJson());

      res = 'success';
    } on FirebaseAuthException catch (err) {
      if (err.code == 'invalid-email') {
        res = 'The email address is not valid.';
      } else if (err.code == 'email-already-in-use') {
        res = 'This email is already registered.';
      } else if (err.code == 'weak-password') {
        res = 'The password is too weak. Please use at least 6 characters.';
      } else {
        res = 'Something went wrong: ${err.message}';
      }
    } catch (e) {
      res = 'Unexpected error: $e';
    }

    return res;
  }

  // LOGIN METHOD
  Future<String> login({
    required String email,
    required String password,
  }) async {
    String res = 'Some error occurred';

    try {
      if (email.trim().isEmpty || password.trim().isEmpty) {
        return 'Please enter both email and password.';
      }

      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      res = 'success';
    } on FirebaseAuthException catch (err) {
      if (err.code == 'invalid-email') {
        res = 'Invalid email address.';
      } else if (err.code == 'user-not-found') {
        res = 'No user found with this email.';
      } else if (err.code == 'wrong-password') {
        res = 'Incorrect password.';
      } else if (err.code == 'user-disabled') {
        res = 'This account has been disabled.';
      } else if (err.code == 'too-many-requests') {
        res = 'Too many attempts. Try again later.';
      } else {
        res = 'Login failed: ${err.message}';
      }
    } catch (e) {
      res = 'Unexpected error: $e';
    }

    return res;
  }

  // LOGOUT METHOD
  Future<void> signOut() async {
    await _auth.signOut();
  }

  // GET CURRENT USER
  User? getCurrentUser() {
    return _auth.currentUser;
  }
}
