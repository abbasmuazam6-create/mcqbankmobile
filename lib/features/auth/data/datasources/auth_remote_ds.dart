import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';

class AuthRemoteDataSource {
  AuthRemoteDataSource({
    required FirebaseAuth auth,
    required FirebaseFirestore firestore,
  })  : _auth = auth,
        _firestore = firestore;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  Stream<User?> authStateChanges() => _auth.authStateChanges();

  User? get currentFirebaseUser => _auth.currentUser;

  Future<UserModel> fetchOrBuildProfile(User firebaseUser) async {
    final snap = await _firestore.collection('users').doc(firebaseUser.uid).get();
    final data = snap.data() ?? const <String, dynamic>{};
    return UserModel.fromMap(
      uid: firebaseUser.uid,
      fallbackEmail: firebaseUser.email ?? '',
      data: data,
    );
  }

  Future<UserModel> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final cred = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    return fetchOrBuildProfile(cred.user!);
  }

  Future<UserModel> signUpStudent({
    required String name,
    required String email,
    required String password,
    required bool agreedToTerms,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final uid = cred.user!.uid;
    final cleanEmail = email.trim();
    final cleanName = name.trim();

    final model = UserModel(
      uid: uid,
      email: cleanEmail,
      name: cleanName,
      role: 'student',
      active: true,
    );

    await _firestore
        .collection('users')
        .doc(uid)
        .set(model.toCreateMap(agreedToTerms: agreedToTerms));

    return model;
  }

  Future<void> signOut() => _auth.signOut();
}