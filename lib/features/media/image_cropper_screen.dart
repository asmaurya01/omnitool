import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:image_cropper/image_cropper.dart';
import 'package:path_provider/path_provider.dart';
import '../../core/theme/glass_theme.dart';

class ImageCropperScreen extends StatefulWidget {
  const ImageCropperScreen({super.key});

  @override
  State<ImageCropperScreen> createState() => _ImageCropperScreenState();
}

class _ImageCropperScreenState extends State<ImageCropperScreen> {
  File? _currentImage;
  bool _isProcessing = false;
  String? _savedPath;

  Future<void> _pickImage() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.image);
    if (result != null && result.files.single.path != null) {
      setState(() {
        _currentImage = File(result.files.single.path!);
        _savedPath = null;
      });
    }
  }

  Future<void> _cropImage() async {
    if (_currentImage == null) return;

    try {
      final croppedFile = await ImageCropper().cropImage(
        sourcePath: _currentImage!.path,
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: 'Crop Image',
            toolbarColor: GlassTheme.bgTop,
            toolbarWidgetColor: GlassTheme.textPrimary,
            activeControlsWidgetColor: GlassTheme.accentPrimary,
            initAspectRatio: CropAspectRatioPreset.original,
            lockAspectRatio: false,
          ),
        ],
      );

      if (croppedFile != null) {
        setState(() {
          _currentImage = File(croppedFile.path);
          _savedPath = null;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Crop failed: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  Future<void> _transformImage(String action) async {
    if (_currentImage == null) return;

    setState(() {
      _isProcessing = true;
      _savedPath = null;
    });

    try {
      final bytes = await _currentImage!.readAsBytes();
      final decoded = img.decodeImage(bytes);
      if (decoded == null) {
        throw Exception('Could not decode image.');
      }

      late img.Image transformed;
      switch (action) {
        case 'rotate':
          transformed = img.copyRotate(decoded, angle: 90);
          break;
        case 'flipH':
          transformed = img.flipHorizontal(decoded);
          break;
        case 'flipV':
        default:
          transformed = img.flipVertical(decoded);
          break;
      }

      final tempDir = await getTemporaryDirectory();
      final tempFile = File(
        '${tempDir.path}/OmniTool_Edit_${DateTime.now().millisecondsSinceEpoch}.jpg',
      );
      await tempFile.writeAsBytes(img.encodeJpg(transformed, quality: 94));

      setState(() => _currentImage = tempFile);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Edit failed: $e'),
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

  Future<void> _saveImage() async {
    if (_currentImage == null) return;

    setState(() => _isProcessing = true);

    try {
      Directory? dir;
      if (Platform.isAndroid) {
        dir = await getExternalStorageDirectory();
      }
      dir ??= await getApplicationDocumentsDirectory();

      final filePath =
          '${dir.path}/OmniTool_Cropped_${DateTime.now().millisecondsSinceEpoch}.jpg';
      await _currentImage!.copy(filePath);

      setState(() => _savedPath = filePath);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Edited image saved successfully!'),
            backgroundColor: Color(0xFF0F766E),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Save failed: $e'),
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
      appBar: AppBar(title: const Text('Crop & Rotate')),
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
                      if (_currentImage != null) ...[
                        ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: Image.file(
                            _currentImage!,
                            key: ValueKey(_currentImage!.path),
                            height: 260,
                            width: double.infinity,
                            fit: BoxFit.contain,
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                      ElevatedButton.icon(
                        onPressed: _isProcessing ? null : _pickImage,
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
                          _currentImage == null
                              ? 'Select Image'
                              : 'Change Image',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ),
                if (_currentImage != null) ...[
                  const SizedBox(height: 16),
                  GlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Quick Actions',
                          style: TextStyle(
                            color: GlassTheme.textPrimary,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            OutlinedButton.icon(
                              onPressed: _isProcessing ? null : _cropImage,
                              style: OutlinedButton.styleFrom(
                                foregroundColor: GlassTheme.accentPrimary,
                                side: const BorderSide(
                                  color: GlassTheme.accentPrimary,
                                ),
                              ),
                              icon: const Icon(Icons.crop_rounded, size: 18),
                              label: const Text('Crop'),
                            ),
                            OutlinedButton.icon(
                              onPressed: _isProcessing
                                  ? null
                                  : () => _transformImage('rotate'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: GlassTheme.textPrimary,
                                side: BorderSide(
                                  color: Colors.white.withOpacity(0.25),
                                ),
                              ),
                              icon: const Icon(
                                Icons.rotate_90_degrees_cw_rounded,
                                size: 18,
                              ),
                              label: const Text('Rotate 90°'),
                            ),
                            OutlinedButton.icon(
                              onPressed: _isProcessing
                                  ? null
                                  : () => _transformImage('flipH'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: GlassTheme.textPrimary,
                                side: BorderSide(
                                  color: Colors.white.withOpacity(0.25),
                                ),
                              ),
                              icon: const Icon(Icons.flip_rounded, size: 18),
                              label: const Text('Flip H'),
                            ),
                            OutlinedButton.icon(
                              onPressed: _isProcessing
                                  ? null
                                  : () => _transformImage('flipV'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: GlassTheme.textPrimary,
                                side: BorderSide(
                                  color: Colors.white.withOpacity(0.25),
                                ),
                              ),
                              icon: const Icon(
                                Icons.flip_camera_android_rounded,
                                size: 18,
                              ),
                              label: const Text('Flip V'),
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
                  onPressed: (_currentImage == null || _isProcessing)
                      ? null
                      : _saveImage,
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
                      : const Icon(Icons.save_rounded),
                  label: Text(
                    _isProcessing ? 'Processing...' : 'Save Image',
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
