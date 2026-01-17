import 'auth_exception.dart';

class InvalidCredentialException extends AuthException {
  InvalidCredentialException()
      : super('Email atau password salah');
}
