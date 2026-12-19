import '../entities/user_entity.dart';

abstract interface class AuthRepository {
  Future<UserEntity> login({required String email, required String password});
  Future<UserEntity> register(
      {required String name, required String email, required String password});
  Future<UserEntity?> getCurrentUser();
  Future<UserEntity> updateDisplayName(UserEntity user, String name);
  Future<void> recover(String email);
  Future<void> logout();
}
