import 'dart:ui';
import 'package:flutter/material.dart';
import 'core/theme/glass_theme.dart';
import 'features/daily/unit_converter_screen.dart';
import 'features/daily/emi_calculator_screen.dart';
import 'features/daily/age_calculator_screen.dart';

void main() {
  runApp(const OmniToolApp());
}

class OmniToolApp extends StatelessWidget {
  const OmniToolApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'OmniTool',
      debugShowCheckedModeBanner: false,
      theme: GlassTheme.darkGlassTheme,
      home: const HomeShell(),
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  // Default screen: Daily Utilities (index 0)
  int _currentIndex = 0;

  final List<_NavItem> _tabs = const [
    _NavItem('Daily', Icons.dashboard_rounded),
    _NavItem('Docs', Icons.picture_as_pdf_rounded),
    _NavItem('Media', Icons.image_rounded),
    _NavItem('Audio', Icons.graphic_eq_rounded),
    _NavItem('OCR', Icons.document_scanner_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF0F172A),
              Color(0xFF1E1B4B),
              Color(0xFF0F172A),
            ],
          ),
        ),
        child: Stack(
          children: [
            // Soft Ambient Glow Orbs
            Positioned(
              top: -80,
              left: -60,
              child: Container(
                width: 240,
                height: 240,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: GlassTheme.accentPrimary.withOpacity(0.18),
                ),
              ),
            ),
            Positioned(
              bottom: 100,
              right: -70,
              child: Container(
                width: 220,
                height: 220,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: GlassTheme.accentSecondary.withOpacity(0.20),
                ),
              ),
            ),
            // Main Screen Content
            SafeArea(
              child: _buildCurrentTab(),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
            child: Container(
              height: 68,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.10),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: Colors.white.withOpacity(0.20),
                  width: 1.2,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: List.generate(_tabs.length, (index) {
                  final item = _tabs[index];
                  final isSelected = _currentIndex == index;
                  return GestureDetector(
                    onTap: () => setState(() => _currentIndex = index),
                    behavior: HitTestBehavior.opaque,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? GlassTheme.accentPrimary.withOpacity(0.22)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            item.icon,
                            size: 22,
                            color: isSelected
                                ? GlassTheme.accentPrimary
                                : GlassTheme.textSecondary,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            item.label,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: isSelected
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                              color: isSelected
                                  ? GlassTheme.textPrimary
                                  : GlassTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCurrentTab() {
    switch (_currentIndex) {
      case 0:
        return const DailyUtilitiesTab();
      case 1:
        return const PlaceholderModuleTab(
          title: 'Docs & PDF Tools',
          subtitle: 'PDF Merger, Splitter & Image-to-PDF (Offline)',
          icon: Icons.picture_as_pdf_rounded,
        );
      case 2:
        return const PlaceholderModuleTab(
          title: 'Media Tools',
          subtitle: 'Image Compressor, Resizer & Format Converter',
          icon: Icons.image_rounded,
        );
      case 3:
        return const PlaceholderModuleTab(
          title: 'Audio Studio',
          subtitle: 'BPM/Key Finder, Trimmer & Local Player',
          icon: Icons.graphic_eq_rounded,
        );
      case 4:
        return const PlaceholderModuleTab(
          title: 'OCR Scanner',
          subtitle: 'Extract text from photos completely offline',
          icon: Icons.document_scanner_rounded,
        );
      default:
        return const DailyUtilitiesTab();
    }
  }
}

class _NavItem {
  final String label;
  final IconData icon;
  const _NavItem(this.label, this.icon);
}

class DailyUtilitiesTab extends StatelessWidget {
  const DailyUtilitiesTab({super.key});

  void _openTool(BuildContext context, String title) {
    Widget? screen;
    if (title == 'Unit Converter') {
      screen = const UnitConverterScreen();
    } else if (title == 'EMI & Finance') {
      screen = const EmiCalculatorScreen();
    } else if (title == 'Age Calculator') {
      screen = const AgeCalculatorScreen();
    }

    if (screen != null) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => screen!),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$title module coming next!'),
          behavior: SnackBarBehavior.floating,
          backgroundColor: const Color(0xFF1E293B),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final tools = const [
      _ToolData('Unit Converter', 'Length, Weight, Temp', Icons.swap_horiz_rounded),
      _ToolData('EMI & Finance', 'Loan, Interest & Discount', Icons.calculate_rounded),
      _ToolData('Age Calculator', 'Exact years, months, days', Icons.cake_rounded),
      _ToolData('Notes & Scratch', 'Quick offline clipboard', Icons.edit_note_rounded),
      _ToolData('QR Generator', 'Instant offline QR codes', Icons.qr_code_2_rounded),
      _ToolData('Stopwatch & Timer', 'Lap tracker & countdown', Icons.timer_rounded),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'OmniTool',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: GlassTheme.textPrimary,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Daily Utilities • Offline Ready',
            style: TextStyle(
              fontSize: 14,
              color: GlassTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.only(bottom: 100),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
                childAspectRatio: 1.05,
              ),
              itemCount: tools.length,
              itemBuilder: (context, index) {
                final tool = tools[index];
                return GlassCard(
                  onTap: () => _openTool(context, tool.title),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: GlassTheme.accentPrimary.withOpacity(0.18),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(
                          tool.icon,
                          color: GlassTheme.accentPrimary,
                          size: 24,
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tool.title,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: GlassTheme.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            tool.subtitle,
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: GlassTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class PlaceholderModuleTab extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;

  const PlaceholderModuleTab({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: GlassCard(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 52, color: GlassTheme.accentPrimary),
              const SizedBox(height: 16),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: GlassTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  color: GlassTheme.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ToolData {
  final String title;
  final String subtitle;
  final IconData icon;
  const _ToolData(this.title, this.subtitle, this.icon);
}
