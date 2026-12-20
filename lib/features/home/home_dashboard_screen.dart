import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:local_auth/local_auth.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/theme/glass_theme.dart';

class HomeDashboardScreen extends StatefulWidget {
  final ValueChanged<int> onNavigateTab;

  const HomeDashboardScreen({
    super.key,
    required this.onNavigateTab,
  });

  @override
  State<HomeDashboardScreen> createState() => _HomeDashboardScreenState();
}

class _HomeDashboardScreenState extends State<HomeDashboardScreen>
    with SingleTickerProviderStateMixin {
  static const String _nameKey = 'omnitool_user_name';
  static const String _lockKey = 'omnitool_fingerprint_lock';

  final LocalAuthentication _auth = LocalAuthentication();
  late Timer _clockTimer;
  late AnimationController _sunGlowController;

  DateTime _now = DateTime.now();
  String _userName = '';
  bool _lockEnabled = false;
  bool _isLocked = false;
  bool _isLoadingWeather = true;

  double? _temperature;
  String _weatherLabel = 'Loading...';
  IconData _weatherIcon = Icons.cloud_queue_rounded;
  DateTime? _sunrise;
  DateTime? _sunset;

  @override
  void initState() {
    super.initState();
    _sunGlowController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() => _now = DateTime.now());
      }
    });

    _initPreferences();
    _fetchWeather();
  }

  Future<void> _initPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    final savedName = prefs.getString(_nameKey) ?? '';
    final lockOn = prefs.getBool(_lockKey) ?? false;

    if (!mounted) return;

    setState(() {
      _userName = savedName;
      _lockEnabled = lockOn;
      _isLocked = lockOn;
    });

    if (lockOn) {
      await _authenticate();
    }

    if (savedName.isEmpty && mounted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showNameDialog(isFirstTime: true);
      });
    }
  }

  Future<void> _authenticate() async {
    try {
      final canCheck = await _auth.canCheckBiometrics;
      final isSupported = await _auth.isDeviceSupported();
      if (!canCheck && !isSupported) {
        if (mounted) setState(() => _isLocked = false);
        return;
      }

      final didAuth = await _auth.authenticate(
        localizedReason: 'Unlock OmniTool using your fingerprint',
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: false,
        ),
      );

      if (mounted && didAuth) {
        setState(() => _isLocked = false);
      }
    } catch (_) {}
  }

  Future<void> _toggleFingerprintLock() async {
    final prefs = await SharedPreferences.getInstance();
    final nextValue = !_lockEnabled;

    if (nextValue) {
      try {
        final isSupported = await _auth.isDeviceSupported();
        if (!isSupported) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Biometric lock is not supported on this device.'),
                backgroundColor: Colors.redAccent,
              ),
            );
          }
          return;
        }
        final didAuth = await _auth.authenticate(
          localizedReason: 'Verify fingerprint to enable app lock',
          options: const AuthenticationOptions(biometricOnly: false),
        );
        if (!didAuth) return;
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Could not enable lock: $e'),
              backgroundColor: Colors.redAccent,
            ),
          );
        }
        return;
      }
    }

    await prefs.setBool(_lockKey, nextValue);
    if (mounted) {
      setState(() {
        _lockEnabled = nextValue;
        _isLocked = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            nextValue ? 'Fingerprint lock enabled.' : 'Fingerprint lock disabled.',
          ),
          backgroundColor: const Color(0xFF0F766E),
        ),
      );
    }
  }

  void _showColorThemeSheet(ThemeController themeCtrl) {
    showModalBottomSheet(
      context: context,
      backgroundColor: GlassTheme.isDark ? const Color(0xFF1E293B) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Select UI Color Theme',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: GlassTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  _themeChip(ctx, themeCtrl, AppColorPreset.ocean, 'Ocean Blue', const Color(0xFF38BDF8)),
                  _themeChip(ctx, themeCtrl, AppColorPreset.purple, 'Neon Purple', const Color(0xFFC084FC)),
                  _themeChip(ctx, themeCtrl, AppColorPreset.emerald, 'Emerald Mint', const Color(0xFF34D399)),
                  _themeChip(ctx, themeCtrl, AppColorPreset.sunset, 'Sunset Amber', const Color(0xFFFB923C)),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _themeChip(
    BuildContext ctx,
    ThemeController themeCtrl,
    AppColorPreset preset,
    String label,
    Color color,
  ) {
    final selected = themeCtrl.preset == preset;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      avatar: CircleAvatar(backgroundColor: color, radius: 8),
      selectedColor: color.withOpacity(0.25),
      backgroundColor: GlassTheme.isDark ? Colors.white10 : Colors.black12,
      labelStyle: TextStyle(
        color: GlassTheme.textPrimary,
        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
      ),
      onSelected: (_) {
        themeCtrl.setPreset(preset);
        Navigator.pop(ctx);
      },
    );
  }

  Future<void> _showNameDialog({bool isFirstTime = false}) async {
    final ctrl = TextEditingController(text: _userName);
    await showDialog<void>(
      context: context,
      barrierDismissible: !isFirstTime,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: GlassTheme.isDark ? const Color(0xFF1E293B) : Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text(
            isFirstTime ? 'Welcome to OmniTool' : 'Edit Your Name',
            style: TextStyle(color: GlassTheme.textPrimary),
          ),
          content: TextField(
            controller: ctrl,
            autofocus: true,
            style: TextStyle(color: GlassTheme.textPrimary),
            decoration: InputDecoration(
              hintText: 'Enter your name',
              hintStyle: TextStyle(color: GlassTheme.textSecondary),
              filled: true,
              fillColor: GlassTheme.isDark ? Colors.white.withOpacity(0.06) : Colors.black.withOpacity(0.05),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
          actions: [
            if (!isFirstTime)
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel'),
              ),
            ElevatedButton(
              onPressed: () async {
                final name = ctrl.text.trim();
                final finalName = name.isEmpty ? 'User' : name;
                final prefs = await SharedPreferences.getInstance();
                await prefs.setString(_nameKey, finalName);
                if (mounted) {
                  setState(() => _userName = finalName);
                }
                if (ctx.mounted) Navigator.pop(ctx);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: GlassTheme.accentPrimary,
                foregroundColor: Colors.black,
              ),
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
    ctrl.dispose();
  }

  Future<void> _fetchWeather() async {
    try {
      final uri = Uri.parse(
        'https://api.open-meteo.com/v1/forecast?latitude=26.2183&longitude=78.1828&current=temperature_2m,weather_code&daily=sunrise,sunset&timezone=auto',
      );
      final response = await http.get(uri).timeout(const Duration(seconds: 8));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final current = data['current'] as Map<String, dynamic>;
        final daily = data['daily'] as Map<String, dynamic>;

        final temp = (current['temperature_2m'] as num).toDouble();
        final code = (current['weather_code'] as num).toInt();
        final sunriseList = daily['sunrise'] as List<dynamic>;
        final sunsetList = daily['sunset'] as List<dynamic>;

        final sunriseDt = DateTime.tryParse(sunriseList.first.toString());
        final sunsetDt = DateTime.tryParse(sunsetList.first.toString());
        final mapped = _mapWeatherCode(code);

        if (mounted) {
          setState(() {
            _temperature = temp;
            _weatherLabel = mapped.$1;
            _weatherIcon = mapped.$2;
            _sunrise = sunriseDt;
            _sunset = sunsetDt;
            _isLoadingWeather = false;
          });
        }
        return;
      }
    } catch (_) {}

    if (mounted) {
      setState(() {
        _isLoadingWeather = false;
        _weatherLabel = 'Offline';
        _weatherIcon = Icons.cloud_off_rounded;
      });
    }
  }

  (String, IconData) _mapWeatherCode(int code) {
    if (code == 0) return ('Clear Sky', Icons.wb_sunny_rounded);
    if (code <= 3) return ('Partly Cloudy', Icons.wb_cloudy_rounded);
    if (code <= 48) return ('Foggy', Icons.foggy);
    if (code <= 67) return ('Rainy', Icons.water_drop_rounded);
    if (code <= 77) return ('Snow', Icons.ac_unit_rounded);
    return ('Thunderstorm', Icons.thunderstorm_rounded);
  }

  String _greeting() {
    final h = _now.hour;
    if (h < 12) return 'Good Morning';
    if (h < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  String _formatClock(DateTime dt) {
    final hour12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final mm = dt.minute.toString().padLeft(2, '0');
    final ss = dt.second.toString().padLeft(2, '0');
    final ampm = dt.hour >= 12 ? 'PM' : 'AM';
    return '$hour12:$mm:$ss$ampm';
  }

  String _formatShortTime(DateTime? dt) {
    if (dt == null) return '--:--';
    final hour12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final mm = dt.minute.toString().padLeft(2, '0');
    final ampm = dt.hour >= 12 ? 'PM' : 'AM';
    return '$hour12:$mm$ampm';
  }

  String _formatDate(DateTime dt) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${days[dt.weekday - 1]},${dt.day} ${months[dt.month - 1]}${dt.year}';
  }

  double _sunProgress() {
    if (_sunrise == null || _sunset == null) return 0.5;
    final total = _sunset!.difference(_sunrise!).inMinutes;
    if (total <= 0) return 0.5;
    final elapsed = _now.difference(_sunrise!).inMinutes;
    return (elapsed / total).clamp(0.0, 1.0);
  }

  @override
  void dispose() {
    _clockTimer.cancel();
    _sunGlowController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeCtrl = context.watch<ThemeController>();

    if (_isLocked) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: GlassCard(
            padding: const EdgeInsets.all(30),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.fingerprint_rounded, size: 64, color: GlassTheme.accentPrimary),
                const SizedBox(height: 16),
                Text(
                  'OmniTool Locked',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: GlassTheme.textPrimary),
                ),
                const SizedBox(height: 8),
                Text(
                  'Authenticate with your fingerprint to continue.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: GlassTheme.textSecondary),
                ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: _authenticate,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: GlassTheme.accentPrimary,
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  icon: const Icon(Icons.lock_open_rounded),
                  label: const Text('Unlock', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final categories = [
      _CategoryItem('Daily Utilities', '6 Tools Ready', Icons.dashboard_rounded, GlassTheme.accentPrimary, 1),
      _CategoryItem('Docs & PDF', '5 Tools Ready', Icons.picture_as_pdf_rounded, GlassTheme.accentSecondary, 2),
      _CategoryItem('Media Studio', '6 Tools Ready', Icons.image_rounded, GlassTheme.accentTertiary, 3),
      _CategoryItem('Audio & OCR', 'Coming Soon', Icons.graphic_eq_rounded, const Color(0xFFFBBF24), 4),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 110),
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => _showNameDialog(isFirstTime: false),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${_greeting()},',
                        style: TextStyle(fontSize: 14, color: GlassTheme.textSecondary),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _userName.isEmpty ? 'OmniTool User' : _userName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: GlassTheme.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              IconButton(
                onPressed: () => themeCtrl.toggleDarkMode(),
                tooltip: 'Toggle Day/Night Mode',
                icon: Icon(
                  themeCtrl.isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                  color: GlassTheme.accentPrimary,
                ),
              ),
              IconButton(
                onPressed: () => _showColorThemeSheet(themeCtrl),
                tooltip: 'Change Color Theme',
                icon: Icon(Icons.palette_rounded, color: GlassTheme.accentSecondary),
              ),
              IconButton(
                onPressed: _toggleFingerprintLock,
                tooltip: _lockEnabled ? 'Disable Fingerprint Lock' : 'Enable Fingerprint Lock',
                icon: Icon(
                  _lockEnabled ? Icons.fingerprint_rounded : Icons.lock_open_rounded,
                  color: _lockEnabled ? GlassTheme.accentTertiary : GlassTheme.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          GlassCard(
            glowColor: GlassTheme.accentPrimary,
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _formatClock(_now),
                          style: TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.w800,
                            color: GlassTheme.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _formatDate(_now),
                          style: TextStyle(fontSize: 13, color: GlassTheme.textSecondary),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(_weatherIcon, color: const Color(0xFFFBBF24), size: 24),
                            const SizedBox(width: 6),
                            Text(
                              _temperature != null ? '${_temperature!.toStringAsFixed(0)}°C' : '--°',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                color: GlassTheme.textPrimary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _isLoadingWeather ? 'Updating...' : _weatherLabel,
                          style: TextStyle(fontSize: 12, color: GlassTheme.textSecondary),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                AnimatedBuilder(
                  animation: _sunGlowController,
                  builder: (context, _) {
                    return CustomPaint(
                      size: const Size(double.infinity, 74),
                      painter: _SunArcPainter(
                        progress: _sunProgress(),
                        glowFactor: _sunGlowController.value,
                        isDark: GlassTheme.isDark,
                      ),
                    );
                  },
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.wb_twilight_rounded, size: 16, color: Color(0xFFFBBF24)),
                        const SizedBox(width: 5),
                        Text(
                          'Sunrise ${_formatShortTime(_sunrise)}',
                          style: TextStyle(fontSize: 12, color: GlassTheme.textSecondary),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Text(
                          'Sunset ${_formatShortTime(_sunset)}',
                          style: TextStyle(fontSize: 12, color: GlassTheme.textSecondary),
                        ),
                        const SizedBox(width: 5),
                        Icon(Icons.nights_stay_rounded, size: 15, color: GlassTheme.accentSecondary),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          Text(
            'Tool Categories',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: GlassTheme.textPrimary),
          ),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 14,
              mainAxisSpacing: 14,
              childAspectRatio: 1.12,
            ),
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final item = categories[index];
              return GlassCard(
                glowColor: item.accent,
                onTap: () => widget.onNavigateTab(item.tabIndex),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(11),
                      decoration: BoxDecoration(
                        color: item.accent.withOpacity(0.16),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: item.accent.withOpacity(0.32)),
                      ),
                      child: Icon(item.icon, color: item.accent, size: 24),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.title,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: GlassTheme.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          item.subtitle,
                          style: TextStyle(fontSize: 11.5, color: GlassTheme.textSecondary),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _SunArcPainter extends CustomPainter {
  final double progress;
  final double glowFactor;
  final bool isDark;

  _SunArcPainter({
    required this.progress,
    required this.glowFactor,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height - 6);
    final radius = math.min(size.width * 0.42, size.height - 16);

    final trackPaint = Paint()
      ..color = (isDark ? Colors.white : Colors.black).withOpacity(0.14)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;

    final rect = Rect.fromCircle(center: center, radius: radius);
    canvas.drawArc(rect, math.pi, math.pi, false, trackPaint);

    final activePaint = Paint()
      ..shader = LinearGradient(
        colors: [const Color(0xFFFBBF24), GlassTheme.accentSecondary],
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round;

    final sweep = math.pi * progress.clamp(0.0, 1.0);
    canvas.drawArc(rect, math.pi, sweep, false, activePaint);

    final angle = math.pi + sweep;
    final sunPos = Offset(
      center.dx + radius * math.cos(angle),
      center.dy + radius * math.sin(angle),
    );

    final glowPaint = Paint()
      ..color = const Color(0xFFFBBF24).withOpacity(0.28 + (0.22 * glowFactor))
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    canvas.drawCircle(sunPos, 11 + (3 * glowFactor), glowPaint);

    final sunCore = Paint()..color = const Color(0xFFFDE047);
    canvas.drawCircle(sunPos, 6, sunCore);
  }

  @override
  bool shouldRepaint(covariant _SunArcPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.glowFactor != glowFactor ||
        oldDelegate.isDark != isDark;
  }
}

class _CategoryItem {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color accent;
  final int tabIndex;

  const _CategoryItem(this.title, this.subtitle, this.icon, this.accent, this.tabIndex);
}
