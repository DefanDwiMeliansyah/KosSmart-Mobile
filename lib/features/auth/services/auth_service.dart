import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../exceptions/auth_exception.dart';
import '../exceptions/invalid_credential_exception.dart';
import '../../../core/constants/api.dart';
import '../exceptions/network_exception.dart';
import '../models/user_model.dart';
import '../exceptions/email_not_verified_exception.dart';
import '../../../core/storage/token_storage.dart';

class AuthService {
  Future<User> login(
    String email,
    String password, {
    bool rememberMe = false,
  }) async {
    try{
    final response = await http.post(
      Uri.parse(Api.login),
      headers: {'Accept': 'application/json'},
      body: {'email': email, 'password': password},
    );

    final json = jsonDecode(response.body);

    if (response.statusCode == 200 && json['success'] == true) {
      final token = json['data']['token'];
        await TokenStorage.save(token);
        await TokenStorage.saveRememberMe(rememberMe);
      return User.fromJson(json['data']);
    }

    // EMAIL BELUM VERIFIED
    else if (response.statusCode == 403 && json['code'] == 'EMAIL_NOT_VERIFIED') {
      throw EmailNotVerifiedException(email);
    }

    // SALAH EMAIL / PASSWORD
    else if (response.statusCode == 401) {
      throw InvalidCredentialException();
    }

    throw AuthException(json['message'] ?? 'Login gagal');
  } on TimeoutException {
    throw NetworkException();
  } catch (e) {
    if (e is AuthException) rethrow;
    throw AuthException('Terjadi kesalahan. Silakan coba lagi.');
  }
}

  Future<User> me() async {
    final token = await TokenStorage.get();

    if (token == null) {
      throw Exception('Token tidak ditemukan');
    }

    final response = await http.get(
      Uri.parse(Api.me),
      headers: {'Accept': 'application/json', 'Authorization': 'Bearer $token'},
    );

    final json = jsonDecode(response.body);

    print('TOKEN DI ME: $token');
    print('STATUS ME: ${response.statusCode}');
    print('BODY ME: ${response.body}');

    if (response.statusCode == 200 && json['success'] == true) {
      return User.fromJson(json['data']);
    } else {
      throw Exception('Token tidak valid');
    }
  }

  Future<void> logout() async {
    final token = await TokenStorage.get();

    if (token == null) return;

    await http.post(
      Uri.parse(Api.logout),
      headers: {'Accept': 'application/json', 'Authorization': 'Bearer $token'},
    );
  }

  Future<String> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String passwordConfirmation,
    required bool terms,
  }) async {
    final response = await http.post(
      Uri.parse(Api.register),
      headers: {'Accept': 'application/json'},
      body: {
        'name': name,
        'email': email,
        'phone': phone,
        'password': password,
        'password_confirmation': passwordConfirmation,
        'terms': terms.toString(),
      },
    );

    final json = jsonDecode(response.body);

    if (response.statusCode == 201 && json['success'] == true) {
      return json['data']['email'];
    } else {
      throw Exception(json['message'] ?? 'Register gagal');
    }
  }

  Future<void> verifyOtp({required String email, required String otp}) async {
    final response = await http.post(
      Uri.parse(Api.otpVerify),
      headers: {'Accept': 'application/json'},
      body: {'email': email, 'otp': otp},
    );

    final json = jsonDecode(response.body);

    if (!(response.statusCode == 200 && json['success'] == true)) {
      throw Exception(json['message'] ?? 'OTP gagal');
    }
  }

  Future<void> resendOtp({required String email}) async {
    final response = await http.post(
      Uri.parse(Api.otpResend),
      headers: {'Accept': 'application/json'},
      body: {'email': email},
    );

    final json = jsonDecode(response.body);

    if (response.statusCode == 200 && json['success'] == true) {
      return;
    } else {
      throw Exception(json['message'] ?? 'Gagal kirim ulang OTP');
    }
  }

  Future<void> forgotPassword(String email) async {
    final response = await http.post(
      Uri.parse(Api.forgotPassword),
      headers: {'Accept': 'application/json'},
      body: {'email': email},
    );

    final json = jsonDecode(response.body);

    if (response.statusCode == 200 && json['success'] == true) {
      return;
    }

    throw Exception(
      json['errors']?['email']?.first ??
          json['message'] ??
          'Gagal mengirim reset password',
    );
  }

  Future<void> resetPassword({
    required String email,
    required String token,
    required String password,
    required String passwordConfirmation,
  }) async {
    final response = await http.post(
      Uri.parse(Api.resetPassword),
      headers: {'Accept': 'application/json'},
      body: {
        'email': email,
        'token': token,
        'password': password,
        'password_confirmation': passwordConfirmation,
      },
    );

    final json = jsonDecode(response.body);

    if (response.statusCode == 200 && json['success'] == true) {
      return;
    }

    throw Exception(
      json['errors']?['token']?.first ??
          json['message'] ??
          'Reset password gagal',
    );
  }
}
