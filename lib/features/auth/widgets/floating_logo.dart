import 'dart:math';
import 'package:flutter/material.dart';

class FloatingLogo extends StatefulWidget {
  const FloatingLogo({super.key});

  @override
  State<FloatingLogo> createState() => _FloatingLogoState();
}

class _FloatingLogoState extends State<FloatingLogo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (_, child) {
        final offset = sin(_controller.value * pi * 2) * 8;
        return Transform.translate(
          offset: Offset(0, offset),
          child: child,
        );
      },
      child: Column(
        children: const [
          Icon(Icons.home_rounded, size: 64, color: Colors.orange),
          SizedBox(height: 12),
          Text(
            'KosSmart',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          SizedBox(height: 4),
          Text(
            'Sistem Manajemen Kos Modern',
            style: TextStyle(color: Colors.white70),
          ),
        ],
      ),
    );
  }
}
