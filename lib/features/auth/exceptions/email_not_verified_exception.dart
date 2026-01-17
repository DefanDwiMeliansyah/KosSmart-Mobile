import 'auth_exception.dart';

class EmailNotVerifiedException extends AuthException {
  final String email;

  EmailNotVerifiedException(this.email)
      : super('Email belum diverifikasi');
}
