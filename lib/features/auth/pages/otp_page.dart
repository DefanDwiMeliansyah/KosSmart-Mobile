import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../widgets/auth_layout.dart';
import '../widgets/auth_input.dart';
import '../widgets/auth_button.dart';
import 'login_page.dart';

class OtpPage extends StatefulWidget {
  final String email;

  const OtpPage({super.key, required this.email});

  @override
  State<OtpPage> createState() => _OtpPageState();
}

class _OtpPageState extends State<OtpPage> {
  final otpController = TextEditingController();
  bool loading = false;

  Future<void> verifyOtp() async {
    if (otpController.text.isEmpty) {
      _showError('Kode OTP wajib diisi');
      return;
    }

    setState(() => loading = true);

    try {
      await AuthService().verifyOtp(
        email: widget.email,
        otp: otpController.text,
      );

      if (!mounted) return;

      _showSuccess('Email berhasil diverifikasi. Silakan login.');

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LoginPage()),
        (route) => false,
      );
    } catch (e) {
      _showError(e.toString());
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> resendOtp() async {
    try {
      await AuthService().resendOtp(email: widget.email);

      if (!mounted) return;

      _showSuccess('Kode OTP berhasil dikirim ulang');
    } catch (e) {
      _showError(e.toString());
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(backgroundColor: Colors.red, content: Text(message)),
    );
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(backgroundColor: Colors.green, content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Verifikasi OTP',
            style: TextStyle(fontSize: 22, color: Colors.white),
          ),
          const SizedBox(height: 4),
          const Text(
            'Masukkan kode OTP yang dikirim ke email Anda',
            style: TextStyle(color: Colors.white70),
          ),

          const SizedBox(height: 12),

          Text(
            widget.email,
            style: const TextStyle(
              color: Colors.orange,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 24),

          AuthInput(
            controller: otpController,
            label: 'Kode OTP',
            icon: Icons.lock_clock_outlined,
            keyboardType: TextInputType.number,
            maxLength: 6,
          ),

          const SizedBox(height: 16),

          AuthButton(
            text: 'Verifikasi',
            loading: loading,
            onPressed: verifyOtp,
          ),

          const SizedBox(height: 12),

          Center(
            child: TextButton(
              onPressed: resendOtp,
              child: const Text(
                'Kirim ulang OTP',
                style: TextStyle(color: Colors.orange),
              ),
            ),
          ),

          const SizedBox(height: 8),

          Center(
            child: TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text(
                'Kembali',
                style: TextStyle(color: Colors.white70),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
