import 'dart:io';
import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/theme/glass_theme.dart';

class BackgroundEraserScreen extends StatefulWidget {
  const BackgroundEraserScreen({super.key});

  @override
  State<BackgroundEraserScreen> createState() => _BackgroundEraserScreenState();
}

class _BackgroundEraserScreenState extends State<BackgroundEraserScreen> {
  static const String _apiKeyPref = 'removebg_api_key';

  final TextEditingController _apiKeyCtrl = TextEditingController();
  File? _selectedImage;
  Uint8List? _cutoutBytes;
  Color? _bgColor; // null means transparent PNG
  bool _isProcessing = false;
  bool _isSaving = false;
  String? _savedPath;

  final List<_BgPreset> _presets = const [
    _BgPreset('Transparent', null),
    _BgPreset('White', Colors.white),
    _BgPreset('Passport Blue', Color(0xFF1D4ED8)),
    _BgPreset('Sky Blue', Color(0xFF38BDF8)),
    _BgPreset('Red', Color(0xFFDC2626)),
    _BgPreset('Dark Slate', Color(0xFF0F172A)),
    _BgPreset('Black', Colors.black),
  ];

  @override
  void initState() {
    super.initState();
    _loadApiKey();
  }

  Future<void> _loadApiKey() async {
    final prefs = await SharedPreferences.getInstance();
    final savedKey = prefs.getString(_apiKeyPref) ?? '';
    if (mounted) {
      setState(() => _apiKeyCtrl.text = savedKey);
    }
  }

  Future<void> _saveApiKey() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_apiKeyPref, _apiKeyCtrl.text.trim());
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('API key saved locally.'),
          backgroundColor: Color(0xFF0F766E),
        ),
      );
    }
  }

  Future<void> _pickImage() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.image);
    if (result != null && result.files.single.path != null) {
      setState(() {
        _selectedImage = File(result.files.single.path!);
        _cutoutBytes = null;
        _savedPath = null;
      });
    }
  }

  Future<void> _removeBackground() async {
    final apiKey = _apiKeyCtrl.text.trim();
    if (apiKey.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter your remove.bg API key first.'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }
    if (_selectedImage == null) return;

    setState(() {
      _isProcessing = true;
      _savedPath = null;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_apiKeyPref, apiKey);

      final request = http.MultipartRequest(
        'POST',
        Uri.parse('https://api.remove.bg/v1.0/removebg'),
      );
      request.headers['X-Api-Key'] = apiKey;
      request.fields['size'] = 'auto';
      request.fields['format'] = 'png';
      request.files.add(
        await http.MultipartFile.fromPath('image_file', _selectedImage!.path),
      );

      final streamedResponse = await request.send();
      final responseBytes = await streamedResponse.stream.toBytes();

      if (streamedResponse.statusCode == 200) {
        setState(() {
          _cutoutBytes = responseBytes;
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Background removed in full resolution!'),
              backgroundColor: Color(0xFF0F766E),
            ),
          );
        }
      } else {
        final errorBody = String.fromCharCodes(responseBytes);
        throw Exception(
          'API Error (${streamedResponse.statusCode}): $errorBody',
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to erase background: $e'),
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

  Future<void> _saveResult() async {
    if (_cutoutBytes == null) return;

    setState(() {
      _isSaving = true;
      _savedPath = null;
    });

    try {
      Uint8List outputBytes;

      if (_bgColor == null) {
        // Save pure transparent PNG in original full resolution
        outputBytes = _cutoutBytes!;
      } else {
        // Composite transparent cutout over selected solid color
        final fg = img.decodePng(_cutoutBytes!);
        if (fg == null) {
          throw Exception('Could not process cutout image.');
        }

        final canvas = img.Image(width: fg.width, height: fg.height);
        img.fill(
          canvas,
          color: img.ColorRgb8(_bgColor!.red, _bgColor!.green, _bgColor!.blue),
        );
        img.compositeImage(canvas, fg);
        outputBytes = Uint8List.fromList(img.encodePng(canvas));
      }

      Directory? dir;
      if (Platform.isAndroid) {
        dir = await getExternalStorageDirectory();
      }
      dir ??= await getApplicationDocumentsDirectory();

      final suffix = _bgColor == null ? 'Transparent' : 'Colored';
      final filePath =
          '${dir.path}/OmniTool_BG_${suffix}_${DateTime.now().millisecondsSinceEpoch}.png';
      final outFile = File(filePath);
      await outFile.writeAsBytes(outputBytes, flush: true);

      setState(() => _savedPath = filePath);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Full HD PNG saved successfully!'),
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
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  void dispose() {
    _apiKeyCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('AI Background Eraser')),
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
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'remove.bg API Key (Online HD)',
                        style: TextStyle(
                          color: GlassTheme.textSecondary,
                          fontSize: 12.5,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _apiKeyCtrl,
                              obscureText: true,
                              style: const TextStyle(
                                color: GlassTheme.textPrimary,
                                fontSize: 13.5,
                              ),
                              decoration: InputDecoration(
                                hintText: 'Paste API key here',
                                hintStyle: const TextStyle(
                                  color: GlassTheme.textSecondary,
                                ),
                                filled: true,
                                fillColor: Colors.white.withOpacity(0.06),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 10,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(
                                    color: Colors.white.withOpacity(0.15),
                                  ),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(
                                    color: Colors.white.withOpacity(0.15),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton.filled(
                            onPressed: _saveApiKey,
                            style: IconButton.styleFrom(
                              backgroundColor: GlassTheme.accentTertiary,
                              foregroundColor: Colors.black,
                            ),
                            icon: const Icon(Icons.save_rounded),
                            tooltip: 'Save Key',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                GlassCard(
                  child: Column(
                    children: [
                      if (_cutoutBytes != null) ...[
                        Container(
                          height: 240,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: _bgColor ?? Colors.white.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.20),
                            ),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(14),
                            child: Image.memory(
                              _cutoutBytes!,
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                      ] else if (_selectedImage != null) ...[
                        ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: Image.file(
                            _selectedImage!,
                            height: 220,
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
                        icon: const Icon(Icons.add_photo_alternate_rounded),
                        label: Text(
                          _selectedImage == null
                              ? 'Select Photo'
                              : 'Change Photo',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ),
                if (_selectedImage != null && _cutoutBytes == null) ...[
                  const SizedBox(height: 14),
                  ElevatedButton.icon(
                    onPressed: _isProcessing ? null : _removeBackground,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: GlassTheme.accentSecondary,
                      foregroundColor: Colors.white,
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
                        : const Icon(Icons.auto_fix_high_rounded),
                    label: Text(
                      _isProcessing
                          ? 'Erasing Background...'
                          : 'Erase Background (HD)',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
                if (_cutoutBytes != null) ...[
                  const SizedBox(height: 16),
                  GlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Background Color',
                          style: TextStyle(
                            color: GlassTheme.textPrimary,
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: _presets.map((preset) {
                            final selected = _bgColor == preset.color;
                            return ChoiceChip(
                              label: Text(preset.label),
                              selected: selected,
                              onSelected: (_) {
                                setState(() {
                                  _bgColor = preset.color;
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
                              avatar: preset.color == null
                                  ? const Icon(
                                      Icons.grid_on_rounded,
                                      size: 16,
                                      color: Colors.white70,
                                    )
                                  : CircleAvatar(
                                      backgroundColor: preset.color,
                                      radius: 8,
                                    ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  ElevatedButton.icon(
                    onPressed: _isSaving ? null : _saveResult,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: GlassTheme.accentTertiary,
                      foregroundColor: Colors.black,
                      minimumSize: const Size(double.infinity, 52),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    icon: _isSaving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              color: Colors.black,
                            ),
                          )
                        : const Icon(Icons.download_rounded),
                    label: Text(
                      _isSaving
                          ? 'Saving PNG...'
                          : (_bgColor == null
                              ? 'Download Transparent PNG'
                              : 'Download With New Background'),
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BgPreset {
  final String label;
  final Color? color;
  const _BgPreset(this.label, this.color);
}
