import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class PawButton extends StatelessWidget {
  const PawButton({
    super.key,
    required this.onPressed,
    this.icon = Icons.pets_rounded,
  });

  final VoidCallback onPressed;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: 64,
        height: 64,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.primary,
        ),
        child: Icon(icon, color: Colors.white, size: 32),
      ),
    );
  }
}
