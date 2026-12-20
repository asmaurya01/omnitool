import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../../core/theme/glass_theme.dart';

class PassportPhotoScreen extends StatefulWidget {
  const PassportPhotoScreen({super.key});

  @override
  State<PassportPhotoScreen> createState() => _PassportPhotoScreenState();
}

class _PassportPhotoScreenState extends State<PassportPhotoScreen> {
  File? _selectedImage;
  int _copyCount = 8;
  Color _borderColor = Colors.black;
  bool _isGenerating = false;
  String? _savedPath;

  final List<int> _copyOptions = const [6, 8, 12, 16, 24];
  final List<_ColorPreset> _bgOptions = const [
    _ColorPreset('Black Border', Colors.black),
    _ColorPreset('Blue Border', Color(0xFF1D4ED8)),
    _ColorPreset('Grey Border', Color(0xFF64748B)),
  ];

  Future<void> _pickImage() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.image);
    if (result != null && result.files.single.path != null) {
      setState(() {
        _selectedImage = File(result.files.single.path!);
        _savedPath = null;
      });
    }
  }

  Future<void> _generateSheet() async {
    if (_selectedImage == null) return;

    setState(() {
      _isGenerating = true;
      _savedPath = null;
    });

    try {
      final imageBytes = await _selectedImage!.readAsBytes();
      final pdfImage = pw.MemoryImage(imageBytes);
      final pdf = pw.Document();

      // Standard Indian passport size: 35mm x 45mm
      const double photoWidth = 35 * PdfPageFormat.mm;
      const double photoHeight = 45 * PdfPageFormat.mm;
      const double spacing = 4 * PdfPageFormat.mm;

      final pdfBorderColor = PdfColor.fromInt(_borderColor.value);

      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(12 * PdfPageFormat.mm),
          build: (pw.Context context) {
            return pw.Wrap(
              spacing: spacing,
              runSpacing: spacing,
              children: List.generate(_copyCount, (_) {
                return pw.Container(
                  width: photoWidth,
                  height: photoHeight,
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: pdfBorderColor, width: 0.8),
                  ),
                  child: pw.Image(pdfImage, fit: pw.BoxFit.cover),
                );
              }),
            );
          },
        ),
      );

      Directory? dir;
      if (Platform.isAndroid) {
        dir = await getExternalStorageDirectory();
      }
      dir ??= await getApplicationDocumentsDirectory();

      final filePath =
          '${dir.path}/OmniTool_Passport_${_copyCount}x_${DateTime.now().millisecondsSinceEpoch}.pdf';
      final outputFile = File(filePath);
      await outputFile.writeAsBytes(await pdf.save(), flush: true);

      setState(() => _savedPath = filePath);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('A4 sheet with $_copyCount photos saved!'),
            backgroundColor: const Color(0xFF0F766E),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to generate sheet: $e'),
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
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Passport Photo Maker')),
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
                    children: [
                      if (_selectedImage != null) ...[
                        Container(
                          decoration: BoxDecoration(
                            border: Border.all(color: _borderColor, width: 2),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.file(
                              _selectedImage!,
                              height: 180,
                              width: 140,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Standard Size: 35 × 45 mm (A4 Print Ready)',
                          style: TextStyle(
                            color: GlassTheme.accentTertiary,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                      ElevatedButton.icon(
                        onPressed: _pickImage,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: GlassTheme.accentPrimary,
                          foregroundColor: Colors.black,
                          minimumSize: const Size(double.infinity, 48),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        icon: const Icon(Icons.badge_rounded),
                        label: Text(
                          _selectedImage == null
                              ? 'Select Passport Photo'
                              : 'Change Photo',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ),
                if (_selectedImage != null) ...[
                  const SizedBox(height: 16),
                  GlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Number of Copies on A4',
                          style: TextStyle(
                            color: GlassTheme.textPrimary,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 10,
                          children: _copyOptions.map((count) {
                            final selected = _copyCount == count;
                            return ChoiceChip(
                              label: Text('$count Photos'),
                              selected: selected,
                              onSelected: (_) {
                                setState(() {
                                  _copyCount = count;
                                  _savedPath = null;
                                });
                              },
                              selectedColor:
                                  GlassTheme.accentPrimary.withOpacity(0.28),
                              backgroundColor: Colors.white.withOpacity(0.08),
                              labelStyle: TextStyle(
                                color: selected
                                    ? Colors.white
                                    : GlassTheme.textSecondary,
                                fontWeight: selected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Cut Border Style',
                          style: TextStyle(
                            color: GlassTheme.textPrimary,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 10,
                          children: _bgOptions.map((preset) {
                            final selected = _borderColor == preset.color;
                            return ChoiceChip(
                              label: Text(preset.label),
                              selected: selected,
                              onSelected: (_) {
                                setState(() {
                                  _borderColor = preset.color;
                                  _savedPath = null;
                                });
                              },
                              selectedColor:
                                  GlassTheme.accentSecondary.withOpacity(0.28),
                              backgroundColor: Colors.white.withOpacity(0.08),
                              labelStyle: TextStyle(
                                color: selected
                                    ? Colors.white
                                    : GlassTheme.textSecondary,
                                fontWeight: selected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                            );
                          }).toList(),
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
                  onPressed: (_selectedImage == null || _isGenerating)
                      ? null
                      : _generateSheet,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: GlassTheme.accentSecondary,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: Colors.white12,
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
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.picture_as_pdf_rounded),
                  label: Text(
                    _isGenerating
                        ? 'Generating A4 Sheet...'
                        : 'Generate A4 PDF ($_copyCount Copies)',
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

class _ColorPreset {
  final String label;
  final Color color;
  const _ColorPreset(this.label, this.color);
}
