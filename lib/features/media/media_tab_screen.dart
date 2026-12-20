import 'package:flutter/material.dart';
import '../../core/theme/glass_theme.dart';
import 'image_compressor_screen.dart';
import 'background_eraser_screen.dart';
import 'image_resizer_screen.dart';
import 'format_converter_screen.dart';
import 'image_cropper_screen.dart';
import 'passport_photo_screen.dart';

class MediaTabScreen extends StatelessWidget {
  const MediaTabScreen({super.key});

  void _openTool(BuildContext context, Widget Function() builder) {
    Navigator.push(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 220),
        pageBuilder: (_, __, ___) => builder(),
        transitionsBuilder: (_, animation, __, child) {
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0.04, 0),
                end: Offset.zero,
              ).animate(
                CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
              ),
              child: child,
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tools = [
      _MediaToolData(
        'Image Compressor',
        'Reduce photo size in KB/MB quickly',
        Icons.compress_rounded,
        const Color(0xFF38BDF8),
        () => ImageCompressorScreen(key: UniqueKey()),
      ),
      _MediaToolData(
        'AI Background Eraser',
        'HD cutout, transparent or solid color BG',
        Icons.auto_fix_high_rounded,
        const Color(0xFFF472B6),
        () => BackgroundEraserScreen(key: UniqueKey()),
      ),
      _MediaToolData(
        'Image Resizer',
        'Change width & height with ratio lock',
        Icons.aspect_ratio_rounded,
        const Color(0xFF818CF8),
        () => ImageResizerScreen(key: UniqueKey()),
      ),
      _MediaToolData(
        'Format Converter',
        'Convert between JPG, PNG, and BMP',
        Icons.transform_rounded,
        const Color(0xFF2DD4BF),
        () => FormatConverterScreen(key: UniqueKey()),
      ),
      _MediaToolData(
        'Crop & Rotate',
        'Crop, rotate 90°, and flip images',
        Icons.crop_rotate_rounded,
        const Color(0xFFFBBF24),
        () => ImageCropperScreen(key: UniqueKey()),
      ),
      _MediaToolData(
        'Passport Photo Maker',
        'Print-ready A4 sheet with custom copies',
        Icons.badge_rounded,
        const Color(0xFFA78BFA),
        () => PassportPhotoScreen(key: UniqueKey()),
      ),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Media Studio',
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w800,
              color: GlassTheme.textPrimary,
              letterSpacing: 0.4,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Photo & Image Tools • 6 Tools Ready',
            style: TextStyle(
              fontSize: 13.5,
              color: GlassTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.only(bottom: 108),
              physics: const BouncingScrollPhysics(),
              itemCount: tools.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final tool = tools[index];
                return GlassCard(
                  glowColor: tool.accent,
                  onTap: () => _openTool(context, tool.builder),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(13),
                        decoration: BoxDecoration(
                          color: tool.accent.withOpacity(0.16),
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(
                            color: tool.accent.withOpacity(0.32),
                          ),
                        ),
                        child: Icon(
                          tool.icon,
                          color: tool.accent,
                          size: 26,
                        ),
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              tool.title,
                              style: const TextStyle(
                                fontSize: 16.5,
                                fontWeight: FontWeight.w700,
                                color: GlassTheme.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              tool.subtitle,
                              style: const TextStyle(
                                fontSize: 12.2,
                                color: GlassTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.arrow_forward_ios_rounded,
                        color: GlassTheme.textSecondary,
                        size: 15,
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _MediaToolData {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color accent;
  final Widget Function() builder;

  const _MediaToolData(
    this.title,
    this.subtitle,
    this.icon,
    this.accent,
    this.builder,
  );
}
