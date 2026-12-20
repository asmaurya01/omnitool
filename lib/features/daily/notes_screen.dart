import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/theme/glass_theme.dart';

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  final TextEditingController _noteCtrl = TextEditingController();
  int _charCount = 0;
  int _wordCount = 0;

  void _updateCounts(String text) {
    final trimmed = text.trim();
    setState(() {
      _charCount = text.length;
      _wordCount = trimmed.isEmpty ? 0 : trimmed.split(RegExp(r'\s+')).length;
    });
  }

  void _copyText() {
    if (_noteCtrl.text.isEmpty) return;
    Clipboard.setData(ClipboardData(text: _noteCtrl.text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Copied to clipboard!'),
        behavior: SnackBarBehavior.floating,
        backgroundColor: Color(0xFF1E293B),
      ),
    );
  }

  void _clearText() {
    _noteCtrl.clear();
    _updateCounts('');
  }

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notes & Scratch'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: _copyText,
            icon: const Icon(Icons.copy_rounded),
            tooltip: 'Copy',
          ),
          IconButton(
            onPressed: _clearText,
            icon: const Icon(Icons.delete_outline_rounded),
            tooltip: 'Clear',
          ),
        ],
      ),
      extendBodyBehindAppBar: true,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0F172A), Color(0xFF1E1B4B), Color(0xFF0F172A)],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: GlassCard(
                    child: TextField(
                      controller: _noteCtrl,
                      onChanged: _updateCounts,
                      maxLines: null,
                      expands: true,
                      textAlignVertical: TextAlignVertical.top,
                      style: const TextStyle(
                        color: GlassTheme.textPrimary,
                        fontSize: 16,
                        height: 1.5,
                      ),
                      decoration: const InputDecoration(
                        hintText: 'Yahan apne quick notes ya clipboard text likho...',
                        hintStyle: TextStyle(color: GlassTheme.textSecondary),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                GlassCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 12,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Words: $_wordCount',
                        style: const TextStyle(
                          color: GlassTheme.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        'Characters: $_charCount',
                        style: const TextStyle(
                          color: GlassTheme.accentPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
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
