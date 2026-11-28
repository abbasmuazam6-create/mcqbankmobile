import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/user.dart';

class UserModel extends AppUser {
  const UserModel({
    required super.uid,
    required super.email,
    required super.name,
    required super.role,
    required super.active,
  });

  factory UserModel.fromMap({
    required String uid,
    required String fallbackEmail,
    required Map<String, dynamic> data,
  }) {
    final createdAt = data['createdAt'];
    final _ = createdAt is Timestamp ? createdAt.toDate() : null;

    return UserModel(
      uid: uid,
      email: (data['email'] ?? fallbackEmail).toString(),
      name: (data['name'] ?? 'Student').toString(),
      role: (data['role'] ?? 'student').toString(),
      active: data['active'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toCreateMap({required bool agreedToTerms}) {
    return {
      'name': name,
      'email': email,
      'role': role,
      'active': active,
      'createdAt': FieldValue.serverTimestamp(),
      'agreedToTerms': agreedToTerms,
    };
  }
}