import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../../core/theme/glass_theme.dart';

class TextToPdfScreen extends StatefulWidget {
  const TextToPdfScreen({super.key});

  @override
  State<TextToPdfScreen> createState() => _TextToPdfScreenState();
}

class _TextToPdfScreenState extends State<TextToPdfScreen> {
  final TextEditingController _nameCtrl =
      TextEditingController(text: 'OmniTool_Note');
  final TextEditingController _textCtrl = TextEditingController();
  bool _isGenerating = false;
  String? _savedPath;

  Future<void> _generatePdf() async {
    final content = _textCtrl.text.trim();
    if (content.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pehle kuch text likho ya paste karo!')),
      );
      return;
    }

    setState(() {
      _isGenerating = true;
      _savedPath = null;
    });

    try {
      final pdf = pw.Document();

      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(28),
          build: (pw.Context context) => [
            pw.Paragraph(
              text: content,
              style: const pw.TextStyle(fontSize: 12, lineSpacing: 4),
            ),
          ],
        ),
      );

      final rawName = _nameCtrl.text.trim().isEmpty
          ? 'OmniTool_Note'
          : _nameCtrl.text.trim().replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');

      Directory? dir;
      if (Platform.isAndroid) {
        dir = await getExternalStorageDirectory();
      }
      dir ??= await getApplicationDocumentsDirectory();

      final filePath =
          '${dir.path}/${rawName}_${DateTime.now().millisecondsSinceEpoch}.pdf';
      final outputFile = File(filePath);
      await outputFile.writeAsBytes(await pdf.save());

      setState(() => _savedPath = filePath);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Text PDF saved offline!'),
            backgroundColor: Color(0xFF0F766E),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error creating PDF: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isGenerating = false);
      }
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _textCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Text to PDF')),
      extendBodyBehindAppBar: true,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [GlassTheme.bgTop, GlassTheme.bgMid, GlassTheme.bgBottom],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                GlassCard(
                  padding: const EdgeInsets.all(14),
                  child: TextField(
                    controller: _nameCtrl,
                    style: const TextStyle(color: GlassTheme.textPrimary),
                    decoration: InputDecoration(
                      labelText: 'File Name',
                      labelStyle:
                          const TextStyle(color: GlassTheme.textSecondary),
                      suffixText: '.pdf',
                      suffixStyle: const TextStyle(
                        color: GlassTheme.accentPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                      filled: true,
                      fillColor: Colors.white.withOpacity(0.06),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide:
                            BorderSide(color: Colors.white.withOpacity(0.15)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide:
                            BorderSide(color: Colors.white.withOpacity(0.15)),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Expanded(
                  child: GlassCard(
                    child: TextField(
                      controller: _textCtrl,
                      maxLines: null,
                      expands: true,
                      textAlignVertical: TextAlignVertical.top,
                      style: const TextStyle(
                        color: GlassTheme.textPrimary,
                        fontSize: 15,
                        height: 1.5,
                      ),
                      decoration: const InputDecoration(
                        hintText: 'Yahan apna text likho ya paste karo...',
                        hintStyle: TextStyle(color: GlassTheme.textSecondary),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                ),
                if (_savedPath != null) ...[
                  const SizedBox(height: 12),
                  GlassCard(
                    padding: const EdgeInsets.all(12),
                    child: Text(
                      'Saved at:\n$_savedPath',
                      style: const TextStyle(
                        color: GlassTheme.accentTertiary,
                        fontSize: 11.5,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                ElevatedButton.icon(
                  onPressed: _isGenerating ? null : _generatePdf,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: GlassTheme.accentPrimary,
                    foregroundColor: Colors.black,
                    minimumSize: const Size(double.infinity, 52),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  icon: _isGenerating
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.2,
                            color: Colors.black,
                          ),
                        )
                      : const Icon(Icons.picture_as_pdf_rounded),
                  label: Text(
                    _isGenerating ? 'Saving PDF...' : 'Save as PDF',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
