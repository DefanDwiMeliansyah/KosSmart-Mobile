import 'package:flutter/material.dart';
import '../exceptions/auth_exception.dart';
import '../services/auth_service.dart';
import '../../pages/home_page.dart';
import '../widgets/app_toast.dart';
import '../widgets/auth_button.dart';
import '../widgets/auth_input.dart';
import '../widgets/auth_layout.dart';
import '../widgets/auth_snackbar.dart';
import 'register_page.dart';
import 'otp_page.dart';
import 'forgot_password_page.dart';
import '../exceptions/email_not_verified_exception.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool loading = false;
  bool rememberMe = false;

  // ================= LOGIN =================
  void handleLogin() async {
    if (emailController.text.trim().isEmpty ||
        passwordController.text.trim().isEmpty) {
      showAuthError(context, 'Email dan password wajib diisi');
      return;
    }

    setState(() => loading = true);

    try {
      await AuthService().login(
        emailController.text.trim(),
        passwordController.text.trim(),
        rememberMe: rememberMe,
      );

      if (!mounted) return;

      AppToast.show(
        context,
        message: 'Login Berhasil',
        type: ToastType.success,
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomePage()),
      );
    }
    // ===== EMAIL BELUM VERIF =====
    on EmailNotVerifiedException catch (e) {
      if (!mounted) return;
      setState(() => loading = false);

      final bool? goToOtp = await showDialog<bool>(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Email Belum Terverifikasi'),
          content: const Text(
            'Kami telah mengirimkan kode OTP ke email Anda. '
            'Silakan verifikasi untuk melanjutkan.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Verifikasi'),
            ),
          ],
        ),
      );

      if (goToOtp != true || !mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => OtpPage(email: e.email)),
      );
    }
    // ===== ERROR LAIN =====
    catch (e) {
      if (!mounted) return;

      setState(() => loading = false);

      AppToast.show(
        context,
        message: e is AuthException ? e.message : 'Terjadi kesalahan',
        type: ToastType.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Selamat Datang',
            style: TextStyle(fontSize: 22, color: Colors.white),
          ),
          const SizedBox(height: 4),
          const Text(
            'Silakan masuk ke akun Anda',
            style: TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 24),

          AuthInput(
            controller: emailController,
            label: 'Alamat Email',
            icon: Icons.alternate_email,
          ),

          AuthInput(
            controller: passwordController,
            label: 'Password',
            icon: Icons.lock_outline,
            obscure: true,
          ),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Checkbox(
                    value: rememberMe,
                    onChanged: (val) {
                      setState(() => rememberMe = val ?? false);
                    },
                    activeColor: Colors.orange,
                  ),
                  const Text(
                    'Ingat saya',
                    style: TextStyle(color: Colors.white),
                  ),
                ],
              ),
              TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ForgotPasswordPage(),
                    ),
                  );
                },
                child: const Text(
                  'Lupa Password?',
                  style: TextStyle(color: Colors.orange),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),
          AuthButton(text: 'Masuk', loading: loading, onPressed: handleLogin),

          const SizedBox(height: 12),
          Center(
            child: GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const RegisterPage()),
                );
              },
              child: RichText(
                text: TextSpan(
                  text: 'Belum punya akun? ',
                  style: const TextStyle(color: Colors.white),
                  children: [
                    TextSpan(
                      text: 'Daftar',
                      style: const TextStyle(
                        color: Colors.orange,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
