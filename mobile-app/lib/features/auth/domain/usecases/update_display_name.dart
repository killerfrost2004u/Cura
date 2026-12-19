import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

class UpdateDisplayName {
  const UpdateDisplayName(this._repository);
  final AuthRepository _repository;

  Future<UserEntity> call(UserEntity user, String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) throw ArgumentError('Display name is required.');
    return _repository.updateDisplayName(user, trimmed);
  }
}
