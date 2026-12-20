import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import '../../core/theme/glass_theme.dart';

class ImageCompressorScreen extends StatefulWidget {
  const ImageCompressorScreen({super.key});

  @override
  State<ImageCompressorScreen> createState() => _ImageCompressorScreenState();
}

class _ImageCompressorScreenState extends State<ImageCompressorScreen> {
  File? _selectedImage;
  int _originalSize = 0;
  int _compressedSize = 0;
  double _quality = 75;
  bool _isProcessing = false;
  String? _savedPath;

  String _formatBytes(int bytes) {
    if (bytes <= 0) return '0 KB';
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    }
    return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }

  Future<void> _pickImage() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.image);
    if (result != null && result.files.single.path != null) {
      final file = File(result.files.single.path!);
      final size = await file.length();
      setState(() {
        _selectedImage = file;
        _originalSize = size;
        _compressedSize = 0;
        _savedPath = null;
      });
    }
  }

  Future<void> _compressAndSave() async {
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

      final compressedBytes =
          img.encodeJpg(decoded, quality: _quality.round());

      Directory? dir;
      if (Platform.isAndroid) {
        dir = await getExternalStorageDirectory();
      }
      dir ??= await getApplicationDocumentsDirectory();

      final filePath =
          '${dir.path}/OmniTool_Compressed_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final outputFile = File(filePath);
      await outputFile.writeAsBytes(compressedBytes, flush: true);

      setState(() {
        _compressedSize = compressedBytes.length;
        _savedPath = filePath;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Compressed image saved successfully!'),
            backgroundColor: Color(0xFF0F766E),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Compression failed: $e'),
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
    final reduction = (_originalSize > 0 && _compressedSize > 0)
        ? (((_originalSize - _compressedSize) / _originalSize) * 100)
            .clamp(0, 99)
        : 0;

    return Scaffold(
      appBar: AppBar(title: const Text('Image Compressor')),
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
                        icon: const Icon(Icons.photo_library_rounded),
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
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Compression Quality',
                              style: TextStyle(
                                color: GlassTheme.textPrimary,
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                              ),
                            ),
                            Text(
                              '${_quality.round()}%',
                              style: const TextStyle(
                                color: GlassTheme.accentPrimary,
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                              ),
                            ),
                          ],
                        ),
                        Slider(
                          value: _quality,
                          min: 10,
                          max: 95,
                          divisions: 17,
                          activeColor: GlassTheme.accentPrimary,
                          inactiveColor: Colors.white24,
                          onChanged: (val) {
                            setState(() {
                              _quality = val;
                              _compressedSize = 0;
                              _savedPath = null;
                            });
                          },
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Original: ${_formatBytes(_originalSize)}',
                              style: const TextStyle(
                                color: GlassTheme.textSecondary,
                                fontSize: 13,
                              ),
                            ),
                            if (_compressedSize > 0)
                              Text(
                                'New: ${_formatBytes(_compressedSize)} (-${reduction.toStringAsFixed(0)}%)',
                                style: const TextStyle(
                                  color: GlassTheme.accentTertiary,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                ),
                              ),
                          ],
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
                      : _compressAndSave,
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
                      : const Icon(Icons.compress_rounded),
                  label: Text(
                    _isProcessing ? 'Compressing...' : 'Compress & Save',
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
