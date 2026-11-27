import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_local_ds.dart';
import '../datasources/auth_remote_ds.dart';
import '../models/user_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required AuthRemoteDataSource remote,
    required AuthLocalDataSource local,
  })  : _remote = remote,
        _local = local;

  final AuthRemoteDataSource _remote;
  final AuthLocalDataSource _local;

  @override
  Stream<AppUser?> authStateChanges() {
    return _remote.authStateChanges().asyncMap((fbUser) async {
      if (fbUser == null) {
        await _local.clearCachedUser();
        return null;
      }
      try {
        final profile = await _remote.fetchOrBuildProfile(fbUser);
        await _local.cacheUser(profile);
        return profile;
      } catch (_) {
        return _local.readCachedUser();
      }
    });
  }

  @override
  AppUser? get currentUser {
    final fbUser = _remote.currentFirebaseUser;
    if (fbUser == null) return null;
    final cached = _local.readCachedUser();
    if (cached != null && cached.uid == fbUser.uid) return cached;
    return UserModel(
      uid: fbUser.uid,
      email: fbUser.email ?? '',
      name: fbUser.displayName ?? 'Student',
      role: 'student',
      active: true,
    );
  }

  @override
  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {
    final user = await _remote.signInWithEmail(email: email, password: password);
    await _local.cacheUser(user);
    return user;
  }

  @override
  Future<AppUser> signUp({
    required String name,
    required String email,
    required String password,
    required bool agreedToTerms,
  }) async {
    final user = await _remote.signUpStudent(
      name: name,
      email: email,
      password: password,
      agreedToTerms: agreedToTerms,
    );
    await _local.cacheUser(user);
    return user;
  }

  @override
  Future<void> signOut() async {
    await _remote.signOut();
    await _local.clearCachedUser();
  }
}