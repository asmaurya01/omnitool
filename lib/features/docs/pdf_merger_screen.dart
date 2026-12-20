import 'dart:io';
import 'dart:ui';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import '../../core/theme/glass_theme.dart';

class PdfMergerScreen extends StatefulWidget {
  const PdfMergerScreen({super.key});

  @override
  State<PdfMergerScreen> createState() => _PdfMergerScreenState();
}

class _PdfMergerScreenState extends State<PdfMergerScreen> {
  final List<File> _selectedPdfs = [];
  final TextEditingController _nameCtrl =
      TextEditingController(text: 'Merged_OmniTool');
  bool _isMerging = false;
  String? _savedPath;

  Future<void> _pickPdfs() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
      allowMultiple: true,
    );

    if (result != null) {
      final files = result.paths
          .whereType<String>()
          .map((path) => File(path))
          .toList();
      setState(() {
        _selectedPdfs.addAll(files);
        _savedPath = null;
      });
    }
  }

  void _removePdf(int index) {
    setState(() {
      _selectedPdfs.removeAt(index);
      _savedPath = null;
    });
  }

  Future<void> _mergePdfs() async {
    if (_selectedPdfs.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kam se kam 2 PDF files select karo!')),
      );
      return;
    }

    setState(() {
      _isMerging = true;
      _savedPath = null;
    });

    try {
      final PdfDocument mergedDoc = PdfDocument();
      PdfSection? section;

      for (final file in _selectedPdfs) {
        final bytes = await file.readAsBytes();
        final PdfDocument inputDoc = PdfDocument(inputBytes: bytes);

        for (int i = 0; i < inputDoc.pages.count; i++) {
          final PdfPage page = inputDoc.pages[i];
          final Size pageSize = page.getClientSize();
          final PdfTemplate template = page.createTemplate();

          section = mergedDoc.sections!.add();
          section.pageSettings.size = pageSize;
          section.pageSettings.margins.all = 0;
          final PdfPage newPage = section.pages.add();
          newPage.graphics.drawPdfTemplate(template, Offset.zero, pageSize);
        }

        inputDoc.dispose();
      }

      final rawName = _nameCtrl.text.trim().isEmpty
          ? 'Merged_OmniTool'
          : _nameCtrl.text.trim().replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');

      Directory? dir;
      if (Platform.isAndroid) {
        dir = await getExternalStorageDirectory();
      }
      dir ??= await getApplicationDocumentsDirectory();

      final filePath =
          '${dir.path}/${rawName}_${DateTime.now().millisecondsSinceEpoch}.pdf';
      final outputFile = File(filePath);
      final List<int> bytes = await mergedDoc.save();
      mergedDoc.dispose();

      await outputFile.writeAsBytes(bytes, flush: true);

      setState(() => _savedPath = filePath);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('PDFs successfully merged offline!'),
            backgroundColor: Color(0xFF0F766E),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error merging PDFs: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isMerging = false);
      }
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('PDF Merger')),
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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextField(
                        controller: _nameCtrl,
                        style: const TextStyle(color: GlassTheme.textPrimary),
                        decoration: InputDecoration(
                          labelText: 'Merged File Name',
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
                            borderSide: BorderSide(
                              color: Colors.white.withOpacity(0.15),
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide(
                              color: Colors.white.withOpacity(0.15),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      ElevatedButton.icon(
                        onPressed: _pickPdfs,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: GlassTheme.accentPrimary,
                          foregroundColor: Colors.black,
                          minimumSize: const Size(double.infinity, 48),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        icon: const Icon(Icons.add_rounded),
                        label: const Text(
                          'Add PDF Files',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: _selectedPdfs.isEmpty
                      ? GlassCard(
                          child: Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: const [
                                Icon(
                                  Icons.merge_type_rounded,
                                  size: 46,
                                  color: GlassTheme.textSecondary,
                                ),
                                SizedBox(height: 10),
                                Text(
                                  'Kam se kam 2 PDF files select karo',
                                  style: TextStyle(
                                    color: GlassTheme.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      : ListView.separated(
                          physics: const BouncingScrollPhysics(),
                          itemCount: _selectedPdfs.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final file = _selectedPdfs[index];
                            final fileName = file.path.split('/').last;
                            return GlassCard(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.picture_as_pdf_rounded,
                                    color: GlassTheme.accentSecondary,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      '${index + 1}. $fileName',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: GlassTheme.textPrimary,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: () => _removePdf(index),
                                    icon: const Icon(
                                      Icons.close_rounded,
                                      color: Colors.redAccent,
                                      size: 20,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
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
                  onPressed: (_selectedPdfs.length < 2 || _isMerging)
                      ? null
                      : _mergePdfs,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: GlassTheme.accentSecondary,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: Colors.white12,
                    minimumSize: const Size(double.infinity, 52),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  icon: _isMerging
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.merge_type_rounded),
                  label: Text(
                    _isMerging
                        ? 'Merging PDFs...'
                        : 'Merge PDFs (${_selectedPdfs.length})',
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
