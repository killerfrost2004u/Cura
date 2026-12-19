import 'package:equatable/equatable.dart';
import '../../domain/entities/user_entity.dart';

enum AuthStatus {
  initial,
  loading,
  authenticated,
  unauthenticated,
  recovered,
  failure
}

class AuthState extends Equatable {
  const AuthState(
      {this.status = AuthStatus.initial,
      this.registered = false,
      this.user,
      this.errorMessage});
  final bool registered;
  final AuthStatus status;
  final UserEntity? user;
  final String? errorMessage;
  @override
  List<Object?> get props => [status, registered, user, errorMessage];
}
