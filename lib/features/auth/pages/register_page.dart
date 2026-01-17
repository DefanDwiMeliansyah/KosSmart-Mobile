import 'package:flutter/material.dart';
import '../exceptions/auth_exception.dart';
import '../services/auth_service.dart';
import '../widgets/app_toast.dart';
import '../widgets/auth_layout.dart';
import '../widgets/auth_input.dart';
import '../widgets/auth_button.dart';
import '../widgets/auth_snackbar.dart';
import 'otp_page.dart';
import 'login_page.dart';

enum PasswordStrength { weak, medium, strong }

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  bool loading = false;
  bool agreeTerms = false;

  bool showPasswordStrength = false;
  PasswordStrength passwordStrength = PasswordStrength.weak;

  // ================= PASSWORD CHECK =================
  PasswordStrength checkPasswordStrength(String password) {
    final hasUpper = password.contains(RegExp(r'[A-Z]'));
    final hasLower = password.contains(RegExp(r'[a-z]'));
    final hasDigit = password.contains(RegExp(r'[0-9]'));
    final hasSymbol = password.contains(RegExp(r'[!@#\$&*~]'));
    final lengthOK = password.length >= 8;

    if (lengthOK && hasUpper && hasLower && hasDigit && hasSymbol) {
      return PasswordStrength.strong;
    } else if (password.length >= 6) {
      return PasswordStrength.medium;
    }
    return PasswordStrength.weak;
  }

  Color get strengthColor {
    switch (passwordStrength) {
      case PasswordStrength.medium:
        return Colors.orange;
      case PasswordStrength.strong:
        return Colors.green;
      default:
        return Colors.red;
    }
  }

  String get strengthText {
    switch (passwordStrength) {
      case PasswordStrength.medium:
        return 'Sedang';
      case PasswordStrength.strong:
        return 'Kuat';
      default:
        return 'Lemah';
    }
  }

  // ================= REGISTER =================
  void handleRegister() async {
    if (nameController.text.trim().isEmpty ||
        emailController.text.trim().isEmpty ||
        passwordController.text.trim().isEmpty ||
        phoneController.text.trim().isEmpty ||
        confirmPasswordController.text.trim().isEmpty) {
      showAuthError(context, 'Formulir wajib diisi');
      return;
    }
    if (!agreeTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Anda harus menyetujui syarat & ketentuan'),
        ),
      );
      return;
    }

    setState(() => loading = true);

    try {
      final email = await AuthService().register(
        name: nameController.text,
        email: emailController.text,
        phone: phoneController.text,
        password: passwordController.text,
        passwordConfirmation: confirmPasswordController.text,
        terms: agreeTerms,
      );

      if (!mounted) return;

      AppToast.show(
        context,
        message: 'Akun Berhasil Dibuat',
        type: ToastType.success,
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => OtpPage(email: email)),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() => loading = false);

      AppToast.show(
        context,
        message: e is AuthException ? e.message : 'Terjadi kesalahan',
        type: ToastType.error,
      );
    }
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Buat Akun',
            style: TextStyle(fontSize: 22, color: Colors.white),
          ),
          const SizedBox(height: 4),
          const Text(
            'Lengkapi data untuk mendaftar',
            style: TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 24),

          AuthInput(
            controller: nameController,
            label: 'Nama Lengkap',
            icon: Icons.person_outline,
          ),

          AuthInput(
            controller: emailController,
            label: 'Alamat Email',
            icon: Icons.alternate_email,
          ),

          AuthInput(
            controller: phoneController,
            label: 'No. Telepon',
            icon: Icons.phone_outlined,
          ),

          AuthInput(
            controller: passwordController,
            label: 'Password',
            icon: Icons.lock_outline,
            obscure: true,
            onChanged: (value) {
              setState(() {
                showPasswordStrength = value.isNotEmpty;
                passwordStrength = checkPasswordStrength(value);
              });
            },
          ),

          // ===== PASSWORD STRENGTH (HIDE AWAL) =====
          if (showPasswordStrength) ...[
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Kekuatan Password:',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
                Text(
                  strengthText,
                  style: TextStyle(
                    color: strengthColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: List.generate(3, (index) {
                Color color = Colors.grey.shade700;

                if (passwordStrength == PasswordStrength.weak && index == 0) {
                  color = Colors.red;
                } else if (passwordStrength == PasswordStrength.medium &&
                    index <= 1) {
                  color = Colors.orange;
                } else if (passwordStrength == PasswordStrength.strong) {
                  color = Colors.green;
                }

                return Expanded(
                  child: Container(
                    height: 4,
                    margin: const EdgeInsets.only(right: 4),
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 6),
            const Text(
              'Gunakan huruf besar, kecil, angka, dan simbol',
              style: TextStyle(color: Colors.white60, fontSize: 11),
            ),
          ],

          AuthInput(
            controller: confirmPasswordController,
            label: 'Konfirmasi Password',
            icon: Icons.lock_reset_outlined,
            obscure: true,
          ),

          const SizedBox(height: 8),

          CheckboxListTile(
            value: agreeTerms,
            onChanged: (val) => setState(() => agreeTerms = val ?? false),
            activeColor: Colors.orange,
            controlAffinity: ListTileControlAffinity.leading,
            title: const Text(
              'Saya setuju dengan syarat & ketentuan',
              style: TextStyle(color: Colors.white),
            ),
          ),

          const SizedBox(height: 16),
          AuthButton(
            text: 'Daftar',
            loading: loading,
            onPressed: handleRegister,
          ),

          const SizedBox(height: 12),
          Center(
            child: GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginPage()),
                );
              },
              child: RichText(
                text: const TextSpan(
                  text: 'Sudah punya akun? ',
                  style: TextStyle(color: Colors.white),
                  children: [
                    TextSpan(
                      text: 'Masuk',
                      style: TextStyle(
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
