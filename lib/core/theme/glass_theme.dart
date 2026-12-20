import 'dart:ui';
import 'package:flutter/material.dart';

class GlassTheme {
  // Soft Glassmorphism Color Palette
  static const Color bgTop = Color(0xFF0F172A);
  static const Color bgBottom = Color(0xFF1E293B);
  static const Color accentPrimary = Color(0xFF38BDF8);
  static const Color accentSecondary = Color(0xFF818CF8);
  static const Color glassFill = Color(0x26FFFFFF);
  static const Color glassBorder = Color(0x40FFFFFF);
  static const Color textPrimary = Color(0xFFF8FAFC);
  static const Color textSecondary = Color(0xFF94A3B8);

  static ThemeData get darkGlassTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: bgTop,
      colorScheme: const ColorScheme.dark(
        primary: accentPrimary,
        secondary: accentSecondary,
        surface: bgBottom,
      ),
      fontFamily: 'Roboto',
      useMaterial3: true,
    );
  }
}

class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final VoidCallback? onTap;

  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.borderRadius = 20,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final card = ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: GlassTheme.glassFill,
            borderRadius: BorderRadius.circular(borderRadius),
            border: Border.all(color: GlassTheme.glassBorder, width: 1.2),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0x33FFFFFF),
                Color(0x14FFFFFF),
              ],
            ),
          ),
          child: child,
        ),
      ),
    );

    if (onTap != null) {
      return InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(borderRadius),
        child: card,
      );
    }
    return card;
  }
}
