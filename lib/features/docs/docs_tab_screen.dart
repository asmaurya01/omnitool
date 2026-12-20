import 'package:flutter/material.dart';
import '../../core/theme/glass_theme.dart';
import 'image_to_pdf_screen.dart';

class DocsTabScreen extends StatelessWidget {
  const DocsTabScreen({super.key});

  void _openTool(BuildContext context, Widget screen) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => screen),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Docs & PDF',
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w800,
              color: GlassTheme.textPrimary,
              letterSpacing: 0.4,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Offline Document Tools',
            style: TextStyle(
              fontSize: 13.5,
              color: GlassTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 22),
          GlassCard(
            glowColor: GlassTheme.accentPrimary,
            onTap: () => _openTool(context, const ImageToPdfScreen()),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: GlassTheme.accentPrimary.withOpacity(0.16),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: GlassTheme.accentPrimary.withOpacity(0.32),
                    ),
                  ),
                  child: const Icon(
                    Icons.picture_as_pdf_rounded,
                    color: GlassTheme.accentPrimary,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        'Image to PDF',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: GlassTheme.textPrimary,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Gallery photos ko ek PDF file mein convert karo',
                        style: TextStyle(
                          fontSize: 12.5,
                          color: GlassTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: GlassTheme.textSecondary,
                  size: 16,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          GlassCard(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.06),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(
                    Icons.merge_type_rounded,
                    color: GlassTheme.textSecondary,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        'PDF Merger & Splitter',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: GlassTheme.textSecondary,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Agle update mein aayega',
                        style: TextStyle(
                          fontSize: 12,
                          color: GlassTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
