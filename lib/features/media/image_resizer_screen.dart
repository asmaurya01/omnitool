import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import '../../core/theme/glass_theme.dart';

class ImageResizerScreen extends StatefulWidget {
  const ImageResizerScreen({super.key});

  @override
  State<ImageResizerScreen> createState() => _ImageResizerScreenState();
}

class _ImageResizerScreenState extends State<ImageResizerScreen> {
  File? _selectedImage;
  int _origWidth = 0;
  int _origHeight = 0;
  double _aspectRatio = 1.0;
  bool _lockAspect = true;
  bool _isUpdating = false;
  bool _isProcessing = false;
  String? _savedPath;

  final TextEditingController _widthCtrl = TextEditingController();
  final TextEditingController _heightCtrl = TextEditingController();

  Future<void> _pickImage() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.image);
    if (result != null && result.files.single.path != null) {
      final file = File(result.files.single.path!);
      try {
        final bytes = await file.readAsBytes();
        final decoded = img.decodeImage(bytes);
        if (decoded == null) {
          throw Exception('Could not read image dimensions.');
        }

        setState(() {
          _selectedImage = file;
          _origWidth = decoded.width;
          _origHeight = decoded.height;
          _aspectRatio = decoded.width / decoded.height;
          _widthCtrl.text = decoded.width.toString();
          _heightCtrl.text = decoded.height.toString();
          _savedPath = null;
        });
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to load image: $e'),
              backgroundColor: Colors.redAccent,
            ),
          );
        }
      }
    }
  }

  void _onWidthChanged(String value) {
    if (!_lockAspect || _isUpdating) return;
    final w = int.tryParse(value);
    if (w != null && w > 0) {
      _isUpdating = true;
      _heightCtrl.text = (w / _aspectRatio).round().toString();
      _isUpdating = false;
    }
  }

  void _onHeightChanged(String value) {
    if (!_lockAspect || _isUpdating) return;
    final h = int.tryParse(value);
    if (h != null && h > 0) {
      _isUpdating = true;
      _widthCtrl.text = (h * _aspectRatio).round().toString();
      _isUpdating = false;
    }
  }

  Future<void> _resizeAndSave() async {
    if (_selectedImage == null) return;

    final targetW = int.tryParse(_widthCtrl.text.trim());
    final targetH = int.tryParse(_heightCtrl.text.trim());

    if (targetW == null || targetH == null || targetW <= 0 || targetH <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter valid width and height values.'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    setState(() {
      _isProcessing = true;
      _savedPath = null;
    });

    try {
      final bytes = await _selectedImage!.readAsBytes();
      final decoded = img.decodeImage(bytes);
      if (decoded == null) {
        throw Exception('Could not decode image.');
      }

      final resized = img.copyResize(
        decoded,
        width: targetW,
        height: targetH,
        interpolation: img.Interpolation.average,
      );

      final outBytes = img.encodeJpg(resized, quality: 92);

      Directory? dir;
      if (Platform.isAndroid) {
        dir = await getExternalStorageDirectory();
      }
      dir ??= await getApplicationDocumentsDirectory();

      final filePath =
          '${dir.path}/OmniTool_Resized_${targetW}x${targetH}_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final outputFile = File(filePath);
      await outputFile.writeAsBytes(outBytes, flush: true);

      setState(() => _savedPath = filePath);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Saved resized image (${targetW}x$targetH)!'),
            backgroundColor: const Color(0xFF0F766E),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Resize failed: $e'),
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
  void dispose() {
    _widthCtrl.dispose();
    _heightCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Image Resizer')),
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
                            height: 190,
                            width: double.infinity,
                            fit: BoxFit.contain,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Original: $_origWidth × $_origHeight px',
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
                        icon: const Icon(Icons.photo_size_select_large_rounded),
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
                              'New Dimensions (px)',
                              style: TextStyle(
                                color: GlassTheme.textPrimary,
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Row(
                              children: [
                                const Text(
                                  'Lock Ratio',
                                  style: TextStyle(
                                    color: GlassTheme.textSecondary,
                                    fontSize: 12.5,
                                  ),
                                ),
                                Switch(
                                  value: _lockAspect,
                                  activeColor: GlassTheme.accentPrimary,
                                  onChanged: (val) {
                                    setState(() => _lockAspect = val);
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _widthCtrl,
                                keyboardType: TextInputType.number,
                                onChanged: _onWidthChanged,
                                style: const TextStyle(
                                    color: GlassTheme.textPrimary),
                                decoration: InputDecoration(
                                  labelText: 'Width (px)',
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
                                controller: _heightCtrl,
                                keyboardType: TextInputType.number,
                                onChanged: _onHeightChanged,
                                style: const TextStyle(
                                    color: GlassTheme.textPrimary),
                                decoration: InputDecoration(
                                  labelText: 'Height (px)',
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
                      : _resizeAndSave,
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
                      : const Icon(Icons.aspect_ratio_rounded),
                  label: Text(
                    _isProcessing ? 'Resizing...' : 'Resize & Save',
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
