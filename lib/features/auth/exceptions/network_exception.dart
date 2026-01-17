import 'auth_exception.dart';

class NetworkException extends AuthException {
  NetworkException()
      : super('Koneksi bermasalah. Coba lagi.');
}
