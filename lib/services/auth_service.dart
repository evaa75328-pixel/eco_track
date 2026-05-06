import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  User? get currentUser => _auth.currentUser;
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<UserModel?> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(), password: password,
      );
      final user = UserModel(
        uid: cred.user!.uid, name: name.trim(),
        email: email.trim(), createdAt: DateTime.now(),
      );
      await _firestore.collection('users').doc(cred.user!.uid).set(user.toMap());
      return user;
    } on FirebaseAuthException catch (e) {
      throw _handleError(e.code);
    } catch (e) {
      throw 'Registration failed. Please try again.';
    }
  }

  Future<UserModel?> login({
    required String email,
    required String password,
  }) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email.trim(), password: password,
      );
      final uid = cred.user!.uid;
      final doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists && doc.data() != null) return UserModel.fromMap(doc.data()!);
      final newUser = UserModel(uid: uid, name: email.split('@').first, email: email.trim(), createdAt: DateTime.now());
      await _firestore.collection('users').doc(uid).set(newUser.toMap());
      return newUser;
    } on FirebaseAuthException catch (e) {
      throw _handleError(e.code);
    } catch (e) {
      final user = _auth.currentUser;
      if (user != null) {
        try {
          final doc = await _firestore.collection('users').doc(user.uid).get();
          if (doc.exists && doc.data() != null) return UserModel.fromMap(doc.data()!);
          final newUser = UserModel(uid: user.uid, name: email.split('@').first, email: email.trim(), createdAt: DateTime.now());
          await _firestore.collection('users').doc(user.uid).set(newUser.toMap());
          return newUser;
        } catch (_) {
          return UserModel(uid: user.uid, name: email.split('@').first, email: email.trim(), createdAt: DateTime.now());
        }
      }
      throw 'Login failed. Please check your email and password.';
    }
  }

  Future<void> logout() async => await _auth.signOut();

  Future<UserModel?> getCurrentUserModel() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return null;
      final doc = await _firestore.collection('users').doc(user.uid).get();
      if (doc.exists && doc.data() != null) return UserModel.fromMap(doc.data()!);
      final newUser = UserModel(uid: user.uid, name: user.email?.split('@').first ?? 'User', email: user.email ?? '', createdAt: DateTime.now());
      await _firestore.collection('users').doc(user.uid).set(newUser.toMap());
      return newUser;
    } catch (_) { return null; }
  }

  Future<void> updateProfile(UserModel updatedUser) async {
    await _firestore.collection('users').doc(updatedUser.uid).set(updatedUser.toMap(), SetOptions(merge: true));
  }

String _handleError(String code) 
{
  switch (code) 
  {
    case 'user-not-found': return 'No account found with this email';
    case 'wrong-password':
    case 'invalid-credential': return 'Email or password is incorrect';
    case 'email-already-in-use': return 'This email is already registered';
    case 'weak-password': return 'Password is too weak';
    case 'invalid-email': return 'Invalid email format';
    case 'too-many-requests': return 'Please try again later';
    case 'network-request-failed': return 'No internet connection';
    default: return 'Something went wrong, please try again';
  }
 }
}
