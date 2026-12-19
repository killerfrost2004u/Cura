abstract class Failure {
  const Failure(this.message, {this.code});

  final String message;
  final int? code;

  @override
  String toString() => message;
}

class ServerFailure extends Failure {
  const ServerFailure([
    super.message = 'A server error occurred.',
    int? code,
  ]) : super(code: code);
}

class NetworkFailure extends Failure {
  const NetworkFailure([
    super.message = 'Check your internet connection.',
    int? code,
  ]) : super(code: code);
}

class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure([
    super.message = 'Your session has expired.',
    int? code = 401,
  ]) : super(code: code);
}

class ValidationFailure extends Failure {
  const ValidationFailure(super.message, {super.code});
}

class CacheFailure extends Failure {
  const CacheFailure([
    super.message = 'Unable to read saved data.',
    int? code,
  ]) : super(code: code);
}

class UnknownFailure extends Failure {
  const UnknownFailure([
    super.message = 'Something went wrong.',
    int? code,
  ]) : super(code: code);
}
