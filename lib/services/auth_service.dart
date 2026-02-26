import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../models/user.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
class AuthService {
  final fb.FirebaseAuth _auth = fb.FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<User?> login(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email.toLowerCase(),
        password: password,
      );

      final snap = await _firestore
          .collection('users')
          .where('email', isEqualTo: email)
          .limit(1)
          .get();

      if (snap.docs.isEmpty) return null;

      final doc = snap.docs.first;
      return User.fromJson({'id': doc.id, ...doc.data()});
    } catch (e) {
      print("Login error: $e");
      return null;
    }
  }

  Future<User?> loginWithGoogle() async {
    try {
      final googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) return null;

      final googleAuth = await googleUser.authentication;
      final credential = fb.GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCred = await _auth.signInWithCredential(credential);
      final fb.User fbUser = userCred.user!;

      final docRef = _firestore.collection('users').doc(fbUser.uid);
      final doc = await docRef.get();

      if (!doc.exists) {
        final newUser = User(
          id: fbUser.uid,
          user: fbUser.email!.split('@').first,
          name: fbUser.displayName ?? "Google User",
          age: 0,
          gender: '',
          dob: '',
          address: '',
          email: fbUser.email ?? '',
          role: 'patient',
          department: '',
          height: 0,
          weight: 0,
          cccd: '',
          experience: '',
          position: '',
          counter: '0',
        );

        await docRef.set(newUser.toJson());
        return newUser;
      }

      return User.fromJson({'id': doc.id, ...doc.data()!});
    } catch (e) {
      print("Google login error: $e");
      return null;
    }
  }

  Future<String> register(User user) async {
    try {
      final docRef = _firestore.collection('users').doc();
      await docRef.set(user.copyWith(id: docRef.id).toJson());
      return "SUCCESS";
    } catch (e) {
      print("Register error: $e");
      return "ERROR";
    }
  }

  Future<String> registerWithAuthEmailDocId({
    required String email,
    required String password,
    required User user,
  }) async {
    try {
      await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      await _firestore.collection('users').doc(email).set({
        ...user.toJson(),
        'createdAt': FieldValue.serverTimestamp(),
      });

      return "SUCCESS";
    } on fb.FirebaseAuthException catch (e) {
      if (e.code == 'email-already-in-use') return "EMAIL_EXISTS";
      return "ERROR";
    } catch (e) {
      print("Register error: $e");
      return "ERROR";
    }
  }

  Future<String> registerWithAuth({
    required String email,
    required String password,
    required User user,
  }) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final uid = cred.user!.uid;

      await _firestore.collection('users').doc(uid).set(
        user.copyWith(id: uid, email: email).toJson(),
      );

      return "SUCCESS";
    } catch (e) {
      print("RegisterWithAuth error: $e");
      return "ERROR";
    }
  }

  Future<User?> getCurrentUser() async {
    final fbUser = _auth.currentUser;
    if (fbUser == null) return null;

    final snap = await _firestore
        .collection('users')
        .where('email', isEqualTo: fbUser.email)
        .limit(1)
        .get();

    if (snap.docs.isEmpty) return null;

    final doc = snap.docs.first;
    return User.fromJson({'id': doc.id, ...doc.data()});
  }
  Future<bool> updatePasswordByEmail(
      String email, String newPassword) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
      return true;
    } catch (e) {
      print("Reset password error: $e");
      return false;
    }
  }

  Future<bool> updateUser(User user) async {
    try {
      await _firestore
          .collection('users')
          .doc(user.id)
          .update(user.toJson());
      return true;
    } catch (e) {
      print("Update user error: $e");
      return false;
    }
  }

  Future<bool> deleteUser(String userId) async {
    try {
      await _firestore.collection('users').doc(userId).delete();
      return true;
    } catch (e) {
      print("Delete user error: $e");
      return false;
    }
  }

  Future<List<User>> getDoctors() async {
    try {
      final snap = await _firestore
          .collection('users')
          .where('role', isEqualTo: 'doctor')
          .get();

      return snap.docs
          .map((doc) => User.fromJson({'id': doc.id, ...doc.data()}))
          .toList();
    } catch (e) {
      print("Get doctors error: $e");
      return [];
    }
  }

  Future<List<User>> getPatients() async {
    try {
      final snap = await _firestore
          .collection('users')
          .where('role', isEqualTo: 'patient')
          .get();

      return snap.docs
          .map((doc) => User.fromJson({'id': doc.id, ...doc.data()}))
          .toList();
    } catch (e) {
      print("Get patients error: $e");
      return [];
    }
  }

  Future<void> resetPassword(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }

  Future<void> logout() async {
    await _auth.signOut();
    await GoogleSignIn().signOut();
  }
}
