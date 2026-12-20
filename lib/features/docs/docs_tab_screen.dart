import 'package:flutter/material.dart';
import '../../core/theme/glass_theme.dart';
import 'image_to_pdf_screen.dart';
import 'text_to_pdf_screen.dart';
import 'pdf_merger_screen.dart';
import 'pdf_splitter_screen.dart';
import 'pdf_viewer_screen.dart';

class DocsTabScreen extends StatelessWidget {
  const DocsTabScreen({super.key});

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
      _DocToolData(
        'Image to PDF',
        'Convert gallery photos into a single PDF',
        Icons.picture_as_pdf_rounded,
        const Color(0xFF38BDF8),
        () => ImageToPdfScreen(key: UniqueKey()),
      ),
      _DocToolData(
        'Text to PDF',
        'Create a clean PDF from typed or pasted text',
        Icons.text_snippet_rounded,
        const Color(0xFF2DD4BF),
        () => TextToPdfScreen(key: UniqueKey()),
      ),
      _DocToolData(
        'PDF Merger',
        'Combine multiple PDF files into one',
        Icons.merge_type_rounded,
        const Color(0xFF818CF8),
        () => PdfMergerScreen(key: UniqueKey()),
      ),
      _DocToolData(
        'PDF Splitter',
        'Extract a specific page range from a PDF',
        Icons.content_cut_rounded,
        const Color(0xFFF472B6),
        () => PdfSplitterScreen(key: UniqueKey()),
      ),
      _DocToolData(
        'PDF Viewer',
        'Open and read local PDF files offline',
        Icons.menu_book_rounded,
        const Color(0xFFFBBF24),
        () => PdfViewerScreen(key: UniqueKey()),
      ),
    ];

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
            'Offline Document Tools • 5 Tools Ready',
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

class _DocToolData {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color accent;
  final Widget Function() builder;

  const _DocToolData(
    this.title,
    this.subtitle,
    this.icon,
    this.accent,
    this.builder,
  );
}
