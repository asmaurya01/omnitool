import 'dart:io';
import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import '../../core/theme/glass_theme.dart';

class FormatConverterScreen extends StatefulWidget {
  const FormatConverterScreen({super.key});

  @override
  State<FormatConverterScreen> createState() => _FormatConverterScreenState();
}

class _FormatConverterScreenState extends State<FormatConverterScreen> {
  File? _selectedImage;
  String _originalExt = '';
  String _targetFormat = 'PNG';
  bool _isProcessing = false;
  String? _savedPath;

  final List<String> _formats = const ['JPG', 'PNG', 'BMP'];

  Future<void> _pickImage() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.image);
    if (result != null && result.files.single.path != null) {
      final file = File(result.files.single.path!);
      final ext = file.path.split('.').last.toUpperCase();
      setState(() {
        _selectedImage = file;
        _originalExt = ext;
        _savedPath = null;
      });
    }
  }

  Future<void> _convertAndSave() async {
    if (_selectedImage == null) return;

    setState(() {
      _isProcessing = true;
      _savedPath = null;
    });

    try {
      final bytes = await _selectedImage!.readAsBytes();
      final decoded = img.decodeImage(bytes);
      if (decoded == null) {
        throw Exception('Could not decode the selected image.');
      }

      late Uint8List outBytes;
      late String extension;

      switch (_targetFormat) {
        case 'JPG':
          outBytes = Uint8List.fromList(img.encodeJpg(decoded, quality: 92));
          extension = 'jpg';
          break;
        case 'BMP':
          outBytes = Uint8List.fromList(img.encodeBmp(decoded));
          extension = 'bmp';
          break;
        case 'PNG':
        default:
          outBytes = Uint8List.fromList(img.encodePng(decoded));
          extension = 'png';
          break;
      }

      Directory? dir;
      if (Platform.isAndroid) {
        dir = await getExternalStorageDirectory();
      }
      dir ??= await getApplicationDocumentsDirectory();

      final filePath =
          '${dir.path}/OmniTool_Converted_${DateTime.now().millisecondsSinceEpoch}.$extension';
      final outputFile = File(filePath);
      await outputFile.writeAsBytes(outBytes, flush: true);

      setState(() => _savedPath = filePath);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Converted to $_targetFormat successfully!'),
            backgroundColor: const Color(0xFF0F766E),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Conversion failed: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Format Converter')),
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
                        ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: Image.file(
                            _selectedImage!,
                            height: 200,
                            width: double.infinity,
                            fit: BoxFit.contain,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Current Format: $_originalExt',
                          style: const TextStyle(
                            color: GlassTheme.accentTertiary,
                            fontSize: 13,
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
                        icon: const Icon(Icons.transform_rounded),
                        label: Text(
                          _selectedImage == null
                              ? 'Select Image'
                              : 'Change Image',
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
                          'Output Format',
                          style: TextStyle(
                            color: GlassTheme.textPrimary,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 10,
                          children: _formats.map((fmt) {
                            final selected = _targetFormat == fmt;
                            return ChoiceChip(
                              label: Text(fmt),
                              selected: selected,
                              onSelected: (_) {
                                setState(() {
                                  _targetFormat = fmt;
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
                  onPressed: (_selectedImage == null || _isProcessing)
                      ? null
                      : _convertAndSave,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: GlassTheme.accentSecondary,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: Colors.white12,
                    minimumSize: const Size(double.infinity, 52),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  icon: _isProcessing
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.save_alt_rounded),
                  label: Text(
                    _isProcessing
                        ? 'Converting...'
                        : 'Convert to $_targetFormat & Save',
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
