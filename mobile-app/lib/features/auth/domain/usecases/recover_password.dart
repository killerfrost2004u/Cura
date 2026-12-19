import '../repositories/auth_repository.dart';

class RecoverPassword {
  const RecoverPassword(this._repository);
  final AuthRepository _repository;
  Future<void> call(String email) => _repository.recover(email);
}
