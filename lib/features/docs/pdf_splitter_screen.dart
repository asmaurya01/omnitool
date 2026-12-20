import 'dart:io';
import 'dart:ui';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import '../../core/theme/glass_theme.dart';

class PdfSplitterScreen extends StatefulWidget {
  const PdfSplitterScreen({super.key});

  @override
  State<PdfSplitterScreen> createState() => _PdfSplitterScreenState();
}

class _PdfSplitterScreenState extends State<PdfSplitterScreen> {
  File? _selectedPdf;
  int _totalPages = 0;
  final TextEditingController _startCtrl = TextEditingController(text: '1');
  final TextEditingController _endCtrl = TextEditingController(text: '1');
  final TextEditingController _nameCtrl =
      TextEditingController(text: 'Split_OmniTool');
  bool _isSplitting = false;
  String? _savedPath;

  Future<void> _pickPdf() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );

    if (result != null && result.files.single.path != null) {
      final file = File(result.files.single.path!);
      try {
        final bytes = await file.readAsBytes();
        final PdfDocument doc = PdfDocument(inputBytes: bytes);
        final int count = doc.pages.count;
        doc.dispose();

        setState(() {
          _selectedPdf = file;
          _totalPages = count;
          _startCtrl.text = '1';
          _endCtrl.text = count.toString();
          _savedPath = null;
        });
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('PDF read karne mein error: $e'),
              backgroundColor: Colors.redAccent,
            ),
          );
        }
      }
    }
  }

  Future<void> _splitPdf() async {
    if (_selectedPdf == null) return;

    final int? start = int.tryParse(_startCtrl.text.trim());
    final int? end = int.tryParse(_endCtrl.text.trim());

    if (start == null ||
        end == null ||
        start < 1 ||
        end > _totalPages ||
        start > end) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Sahi page range daalo (1 se $_totalPages ke beech)!'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    setState(() {
      _isSplitting = true;
      _savedPath = null;
    });

    try {
      final bytes = await _selectedPdf!.readAsBytes();
      final PdfDocument inputDoc = PdfDocument(inputBytes: bytes);
      final PdfDocument outputDoc = PdfDocument();
      PdfSection? section;

      for (int i = start - 1; i < end; i++) {
        final PdfPage page = inputDoc.pages[i];
        final Size pageSize = page.getClientSize();
        final PdfTemplate template = page.createTemplate();

        section = outputDoc.sections!.add();
        section.pageSettings.size = pageSize;
        section.pageSettings.margins.all = 0;
        final PdfPage newPage = section.pages.add();
        newPage.graphics.drawPdfTemplate(template, Offset.zero, pageSize);
      }

      inputDoc.dispose();

      final rawName = _nameCtrl.text.trim().isEmpty
          ? 'Split_OmniTool'
          : _nameCtrl.text.trim().replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');

      Directory? dir;
      if (Platform.isAndroid) {
        dir = await getExternalStorageDirectory();
      }
      dir ??= await getApplicationDocumentsDirectory();

      final filePath =
          '${dir.path}/${rawName}_${start}_to_${end}_${DateTime.now().millisecondsSinceEpoch}.pdf';
      final outputFile = File(filePath);
      final List<int> outBytes = await outputDoc.save();
      outputDoc.dispose();

      await outputFile.writeAsBytes(outBytes, flush: true);

      setState(() => _savedPath = filePath);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Selected pages saved as new PDF!'),
            backgroundColor: Color(0xFF0F766E),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error splitting PDF: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSplitting = false);
      }
    }
  }

  @override
  void dispose() {
    _startCtrl.dispose();
    _endCtrl.dispose();
    _nameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('PDF Splitter')),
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
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            physics: const BouncingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ElevatedButton.icon(
                        onPressed: _pickPdf,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: GlassTheme.accentPrimary,
                          foregroundColor: Colors.black,
                          minimumSize: const Size(double.infinity, 48),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        icon: const Icon(Icons.upload_file_rounded),
                        label: Text(
                          _selectedPdf == null
                              ? 'Select PDF File'
                              : 'Change PDF File',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      if (_selectedPdf != null) ...[
                        const SizedBox(height: 14),
                        Text(
                          _selectedPdf!.path.split('/').last,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: GlassTheme.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Total Pages: $_totalPages',
                          style: const TextStyle(
                            color: GlassTheme.accentTertiary,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (_selectedPdf != null) ...[
                  const SizedBox(height: 16),
                  GlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Extract Page Range',
                          style: TextStyle(
                            color: GlassTheme.textPrimary,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _startCtrl,
                                keyboardType: TextInputType.number,
                                style: const TextStyle(
                                    color: GlassTheme.textPrimary),
                                decoration: InputDecoration(
                                  labelText: 'From Page',
                                  labelStyle: const TextStyle(
                                      color: GlassTheme.textSecondary),
                                  filled: true,
                                  fillColor: Colors.white.withOpacity(0.06),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextField(
                                controller: _endCtrl,
                                keyboardType: TextInputType.number,
                                style: const TextStyle(
                                    color: GlassTheme.textPrimary),
                                decoration: InputDecoration(
                                  labelText: 'To Page',
                                  labelStyle: const TextStyle(
                                      color: GlassTheme.textSecondary),
                                  filled: true,
                                  fillColor: Colors.white.withOpacity(0.06),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        TextField(
                          controller: _nameCtrl,
                          style: const TextStyle(color: GlassTheme.textPrimary),
                          decoration: InputDecoration(
                            labelText: 'Output File Name',
                            labelStyle: const TextStyle(
                                color: GlassTheme.textSecondary),
                            suffixText: '.pdf',
                            suffixStyle: const TextStyle(
                              color: GlassTheme.accentPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                            filled: true,
                            fillColor: Colors.white.withOpacity(0.06),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                if (_savedPath != null) ...[
                  const SizedBox(height: 14),
                  GlassCard(
                    padding: const EdgeInsets.all(14),
                    child: Text(
                      'Saved at:\n$_savedPath',
                      style: const TextStyle(
                        color: GlassTheme.accentTertiary,
                        fontSize: 11.5,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: (_selectedPdf == null || _isSplitting)
                      ? null
                      : _splitPdf,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: GlassTheme.accentSecondary,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: Colors.white12,
                    minimumSize: const Size(double.infinity, 52),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  icon: _isSplitting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.content_cut_rounded),
                  label: Text(
                    _isSplitting ? 'Extracting Pages...' : 'Extract & Save PDF',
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
