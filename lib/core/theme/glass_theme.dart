import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AppColorPreset { ocean, purple, emerald, sunset }

class AppThemePalette {
  final String name;
  final Color accentPrimary;
  final Color accentSecondary;
  final Color accentTertiary;
  final Color orb1;
  final Color orb2;

  const AppThemePalette({
    required this.name,
    required this.accentPrimary,
    required this.accentSecondary,
    required this.accentTertiary,
    required this.orb1,
    required this.orb2,
  });
}

class ThemeController extends ChangeNotifier {
  static const String _darkKey = 'omnitool_is_dark_mode';
  static const String _presetKey = 'omnitool_color_preset';

  bool _isDark = true;
  AppColorPreset _preset = AppColorPreset.ocean;

  bool get isDark => _isDark;
  AppColorPreset get preset => _preset;

  AppThemePalette get palette {
    switch (_preset) {
      case AppColorPreset.purple:
        return const AppThemePalette(
          name: 'Neon Purple',
          accentPrimary: Color(0xFFC084FC),
          accentSecondary: Color(0xFFF472B6),
          accentTertiary: Color(0xFF38BDF8),
          orb1: Color(0x45A855F7),
          orb2: Color(0x40EC4899),
        );
      case AppColorPreset.emerald:
        return const AppThemePalette(
          name: 'Emerald Mint',
          accentPrimary: Color(0xFF34D399),
          accentSecondary: Color(0xFF2DD4BF),
          accentTertiary: Color(0xFFFBBF24),
          orb1: Color(0x4010B981),
          orb2: Color(0x3806B6D4),
        );
      case AppColorPreset.sunset:
        return const AppThemePalette(
          name: 'Sunset Amber',
          accentPrimary: Color(0xFFFB923C),
          accentSecondary: Color(0xFFF43F5E),
          accentTertiary: Color(0xFFFACC15),
          orb1: Color(0x45F97316),
          orb2: Color(0x3BE11D48),
        );
      case AppColorPreset.ocean:
      default:
        return const AppThemePalette(
          name: 'Ocean Blue',
          accentPrimary: Color(0xFF38BDF8),
          accentSecondary: Color(0xFF818CF8),
          accentTertiary: Color(0xFF2DD4BF),
          orb1: Color(0x4038BDF8),
          orb2: Color(0x40818CF8),
        );
    }
  }

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _isDark = prefs.getBool(_darkKey) ?? true;
    final idx = prefs.getInt(_presetKey) ?? 0;
    _preset = AppColorPreset.values[idx.clamp(0, AppColorPreset.values.length - 1)];
    GlassTheme.apply(_isDark, palette);
    notifyListeners();
  }

  Future<void> toggleDarkMode() async {
    _isDark = !_isDark;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_darkKey, _isDark);
    GlassTheme.apply(_isDark, palette);
    notifyListeners();
  }

  Future<void> setPreset(AppColorPreset newPreset) async {
    _preset = newPreset;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_presetKey, newPreset.index);
    GlassTheme.apply(_isDark, palette);
    notifyListeners();
  }
}

class GlassTheme {
  static bool isDark = true;

  static Color bgTop = const Color(0xFF0F172A);
  static Color bgMid = const Color(0xFF1E1B4B);
  static Color bgBottom = const Color(0xFF0B1120);

  static Color accentPrimary = const Color(0xFF38BDF8);
  static Color accentSecondary = const Color(0xFF818CF8);
  static Color accentTertiary = const Color(0xFF2DD4BF);

  static Color textPrimary = const Color(0xFFF8FAFC);
  static Color textSecondary = const Color(0xFF94A3B8);

  static Color orb1 = const Color(0x4038BDF8);
  static Color orb2 = const Color(0x40818CF8);

  static void apply(bool dark, AppThemePalette palette) {
    isDark = dark;
    accentPrimary = palette.accentPrimary;
    accentSecondary = palette.accentSecondary;
    accentTertiary = palette.accentTertiary;
    orb1 = palette.orb1;
    orb2 = palette.orb2;

    if (dark) {
      bgTop = const Color(0xFF0F172A);
      bgMid = const Color(0xFF1E1B4B);
      bgBottom = const Color(0xFF0B1120);
      textPrimary = const Color(0xFFF8FAFC);
      textSecondary = const Color(0xFF94A3B8);
    } else {
      bgTop = const Color(0xFFF1F5F9);
      bgMid = const Color(0xFFE2E8F0);
      bgBottom = const Color(0xFFF8FAFC);
      textPrimary = const Color(0xFF0F172A);
      textSecondary = const Color(0xFF475569);
    }
  }

  static ThemeData get currentTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: isDark ? Brightness.dark : Brightness.light,
      scaffoldBackgroundColor: bgBottom,
      colorScheme: (isDark ? const ColorScheme.dark() : const ColorScheme.light())
          .copyWith(
        primary: accentPrimary,
        secondary: accentSecondary,
        surface: bgTop,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
        iconTheme: IconThemeData(color: textPrimary),
      ),
    );
  }

  static ThemeData get darkGlassTheme => currentTheme;
}

class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? glowColor;

  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.onTap,
    this.glowColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = GlassTheme.isDark;
    final cardColorTop = isDark
        ? Colors.white.withOpacity(0.11)
        : Colors.white.withOpacity(0.75);
    final cardColorBottom = isDark
        ? Colors.white.withOpacity(0.05)
        : Colors.white.withOpacity(0.50);
    final borderColor = isDark
        ? Colors.white.withOpacity(0.16)
        : Colors.black.withOpacity(0.08);

    final content = Container(
      padding: padding,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [cardColorTop, cardColorBottom],
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: borderColor, width: 1.1),
        boxShadow: glowColor != null
            ? [
                BoxShadow(
                  color: glowColor!.withOpacity(isDark ? 0.14 : 0.10),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ]
            : null,
      ),
      child: child,
    );

    if (onTap == null) return content;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: content,
      ),
    );
  }
}
