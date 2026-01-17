class Api {
  static const String baseUrl = 'http://10.0.2.2:8000/api/v1';

  // auth
  static const String login = '$baseUrl/auth/login';
  static const String me = '$baseUrl/auth/me';
  static const String logout = '$baseUrl/auth/logout';
  static const String register = '$baseUrl/auth/register';

  // otp
  static const String otpVerify = '$baseUrl/verification/otp/verify';
  static const String otpResend = '$baseUrl/verification/otp/resend';

  // password
    // password
  static const String forgotPassword = '$baseUrl/password/forgot';
  static const String resetPassword = '$baseUrl/password/reset';
}
