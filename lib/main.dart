import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'core/theme/glass_theme.dart';
import 'features/daily/unit_converter_screen.dart';
import 'features/daily/emi_calculator_screen.dart';
import 'features/daily/age_calculator_screen.dart';
import 'features/daily/notes_screen.dart';
import 'features/daily/qr_generator_screen.dart';
import 'features/daily/stopwatch_screen.dart';
import 'features/docs/docs_tab_screen.dart';


void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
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
              GlassTheme.bgTop,
              GlassTheme.bgMid,
              GlassTheme.bgBottom,
            ],
          ),
        ),
        child: Stack(
          children: [
            // Soft Ambient Glowing Orbs
            const _GlowOrb(
              top: -90,
              left: -70,
              size: 280,
              color: Color(0x3338BDF8),
            ),
            const _GlowOrb(
              bottom: 120,
              right: -80,
              size: 260,
              color: Color(0x33818CF8),
            ),
            const _GlowOrb(
              top: 280,
              right: -90,
              size: 200,
              color: Color(0x222DD4BF),
            ),
            // Animated Tab Content
            SafeArea(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 260),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (child, animation) {
                  return FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0.0, 0.03),
                        end: Offset.zero,
                      ).animate(animation),
                      child: child,
                    ),
                  );
                },
                child: KeyedSubtree(
                  key: ValueKey(_currentIndex),
                  child: _buildCurrentTab(),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(26),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: Container(
              height: 70,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.white.withOpacity(0.12),
                    Colors.white.withOpacity(0.05),
                  ],
                ),
                borderRadius: BorderRadius.circular(26),
                border: Border.all(
                  color: Colors.white.withOpacity(0.20),
                  width: 1.2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.30),
                    blurRadius: 24,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: List.generate(_tabs.length, (index) {
                  final item = _tabs[index];
                  final isSelected = _currentIndex == index;
                  return GestureDetector(
                    onTap: () {
                      if (_currentIndex != index) {
                        HapticFeedback.selectionClick();
                        setState(() => _currentIndex = index);
                      }
                    },
                    behavior: HitTestBehavior.opaque,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 240),
                      curve: Curves.easeOutCubic,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 13,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? GlassTheme.accentPrimary.withOpacity(0.20)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: isSelected
                              ? GlassTheme.accentPrimary.withOpacity(0.40)
                              : Colors.transparent,
                          width: 1,
                        ),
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
                          const SizedBox(height: 3),
                          Text(
                            item.label,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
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
          badge: 'Coming Soon',
        );
      case 2:
        return const PlaceholderModuleTab(
          title: 'Media Tools',
          subtitle: 'Image Compressor, Resizer & Format Converter',
          icon: Icons.image_rounded,
          badge: 'Coming Soon',
        );
      case 3:
        return const PlaceholderModuleTab(
          title: 'Audio Studio',
          subtitle: 'BPM/Key Finder, Trimmer & Local Player',
          icon: Icons.graphic_eq_rounded,
          badge: 'Coming Soon',
        );
      case 4:
        return const PlaceholderModuleTab(
          title: 'OCR Scanner',
          subtitle: 'Extract text from photos completely offline',
          icon: Icons.document_scanner_rounded,
          badge: 'Coming Soon',
        );
      default:
        return const DailyUtilitiesTab();
    }
  }
}

class _GlowOrb extends StatelessWidget {
  final double? top;
  final double? bottom;
  final double? left;
  final double? right;
  final double size;
  final Color color;

  const _GlowOrb({
    this.top,
    this.bottom,
    this.left,
    this.right,
    required this.size,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: top,
      bottom: bottom,
      left: left,
      right: right,
      child: ImageFiltered(
        imageFilter: ImageFilter.blur(sigmaX: 48, sigmaY: 48),
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color,
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  final String label;
  final IconData icon;
  const _NavItem(this.label, this.icon);
}

class DailyUtilitiesTab extends StatelessWidget {
  const DailyUtilitiesTab({super.key});

  void _openTool(BuildContext context, Widget screen) {
    Navigator.push(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 260),
        pageBuilder: (_, __, ___) => screen,
        transitionsBuilder: (_, animation, __, child) {
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0.05, 0),
                end: Offset.zero,
              ).animate(
                CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
              ),
              child: child,
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tools = const [
      _ToolData(
        'Unit Converter',
        'Length, Weight, Temp',
        Icons.swap_horiz_rounded,
        Color(0xFF38BDF8),
        UnitConverterScreen(),
      ),
      _ToolData(
        'EMI & Finance',
        'Loan, Interest & Total',
        Icons.calculate_rounded,
        Color(0xFF818CF8),
        EmiCalculatorScreen(),
      ),
      _ToolData(
        'Age Calculator',
        'Exact years, months, days',
        Icons.cake_rounded,
        Color(0xFFF472B6),
        AgeCalculatorScreen(),
      ),
      _ToolData(
        'Notes & Scratch',
        'Quick offline clipboard',
        Icons.edit_note_rounded,
        Color(0xFF2DD4BF),
        NotesScreen(),
      ),
      _ToolData(
        'QR Generator',
        'Instant offline QR codes',
        Icons.qr_code_2_rounded,
        Color(0xFFFBBF24),
        QrGeneratorScreen(),
      ),
      _ToolData(
        'Stopwatch & Timer',
        'Lap tracker & precision',
        Icons.timer_rounded,
        Color(0xFFA78BFA),
        StopwatchScreen(),
      ),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    'OmniTool',
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                      color: GlassTheme.textPrimary,
                      letterSpacing: 0.4,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Daily Utilities • 6 Tools Ready',
                    style: TextStyle(
                      fontSize: 13.5,
                      color: GlassTheme.textSecondary,
                    ),
                  ),
                ],
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: GlassTheme.accentTertiary.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: GlassTheme.accentTertiary.withOpacity(0.4),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Icon(
                      Icons.offline_bolt_rounded,
                      color: GlassTheme.accentTertiary,
                      size: 14,
                    ),
                    SizedBox(width: 4),
                    Text(
                      'Offline',
                      style: TextStyle(
                        color: GlassTheme.accentTertiary,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.only(bottom: 108),
              physics: const BouncingScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
                childAspectRatio: 1.02,
              ),
              itemCount: tools.length,
              itemBuilder: (context, index) {
                final tool = tools[index];
                return GlassCard(
                  glowColor: tool.accent,
                  onTap: () => _openTool(context, tool.screen),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(11),
                        decoration: BoxDecoration(
                          color: tool.accent.withOpacity(0.16),
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(
                            color: tool.accent.withOpacity(0.32),
                          ),
                        ),
                        child: Icon(
                          tool.icon,
                          color: tool.accent,
                          size: 25,
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tool.title,
                            style: const TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w700,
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
  final String badge;

  const PlaceholderModuleTab({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.badge,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: GlassCard(
          padding: const EdgeInsets.all(30),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: GlassTheme.accentPrimary.withOpacity(0.16),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: GlassTheme.accentPrimary.withOpacity(0.35),
                  ),
                ),
                child: Icon(icon, size: 46, color: GlassTheme.accentPrimary),
              ),
              const SizedBox(height: 18),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: GlassTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13.5,
                  color: GlassTheme.textSecondary,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 18),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white.withOpacity(0.15)),
                ),
                child: Text(
                  badge,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: GlassTheme.textSecondary,
                  ),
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
  final Color accent;
  final Widget screen;
  const _ToolData(
    this.title,
    this.subtitle,
    this.icon,
    this.accent,
    this.screen,
  );
}
