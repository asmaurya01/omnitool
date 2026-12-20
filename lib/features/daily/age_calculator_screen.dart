import 'package:flutter/material.dart';
import '../../core/theme/glass_theme.dart';

class AgeCalculatorScreen extends StatefulWidget {
  const AgeCalculatorScreen({super.key});

  @override
  State<AgeCalculatorScreen> createState() => _AgeCalculatorScreenState();
}

class _AgeCalculatorScreenState extends State<AgeCalculatorScreen> {
  DateTime _dob = DateTime(2002, 5, 15);
  int _years = 0;
  int _months = 0;
  int _days = 0;
  int _nextBirthdayDays = 0;

  @override
  void initState() {
    super.initState();
    _calculateAge();
  }

  void _calculateAge() {
    final now = DateTime.now();
    int y = now.year - _dob.year;
    int m = now.month - _dob.month;
    int d = now.day - _dob.day;

    if (d < 0) {
      m -= 1;
      final prevMonth = DateTime(now.year, now.month, 0);
      d += prevMonth.day;
    }
    if (m < 0) {
      y -= 1;
      m += 12;
    }

    DateTime nextBday = DateTime(now.year, _dob.month, _dob.day);
    if (nextBday.isBefore(DateTime(now.year, now.month, now.day))) {
      nextBday = DateTime(now.year + 1, _dob.month, _dob.day);
    }
    final diffDays =
        nextBday.difference(DateTime(now.year, now.month, now.day)).inDays;

    setState(() {
      _years = y;
      _months = m;
      _days = d;
      _nextBirthdayDays = diffDays;
    });
  }

  Future<void> _pickDob() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dob,
      firstDate: DateTime(1920),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => _dob = picked);
      _calculateAge();
    }
  }

  @override
  Widget build(BuildContext context) {
    final dobStr = '${_dob.day.toString().padLeft(2, '0')}/'
        '${_dob.month.toString().padLeft(2, '0')}/${_dob.year}';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Age Calculator'),
        backgroundColor: Colors.transparent,
        elevation: 0,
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
                GlassCard(
                  onTap: _pickDob,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Date of Birth',
                            style: TextStyle(color: GlassTheme.textSecondary),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            dobStr,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: GlassTheme.textPrimary,
                            ),
                          ),
                        ],
                      ),
                      const Icon(Icons.calendar_month_rounded,
                          color: GlassTheme.accentPrimary, size: 30),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                GlassCard(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _statBox('$_years', 'Years'),
                      _statBox('$_months', 'Months'),
                      _statBox('$_days', 'Days'),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                GlassCard(
                  child: Column(
                    children: [
                      const Text(
                        'Next Birthday In',
                        style: TextStyle(color: GlassTheme.textSecondary),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '$_nextBirthdayDays days',
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: GlassTheme.accentPrimary,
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

  Widget _statBox(String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: GlassTheme.accentPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: GlassTheme.textSecondary)),
      ],
    );
  }
}
