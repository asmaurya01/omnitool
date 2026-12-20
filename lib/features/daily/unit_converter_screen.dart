import 'package:flutter/material.dart';
import '../../core/theme/glass_theme.dart';

class UnitConverterScreen extends StatefulWidget {
  const UnitConverterScreen({super.key});

  @override
  State<UnitConverterScreen> createState() => _UnitConverterScreenState();
}

class _UnitConverterScreenState extends State<UnitConverterScreen> {
  String _category = 'Length';
  String _fromUnit = 'Meter';
  String _toUnit = 'Kilometer';
  final TextEditingController _controller = TextEditingController(text: '100');
  double _result = 0.1;

  final Map<String, Map<String, double>> _units = {
    'Length': {
      'Meter': 1.0,
      'Kilometer': 1000.0,
      'Centimeter': 0.01,
      'Millimeter': 0.001,
      'Foot': 0.3048,
      'Inch': 0.0254,
      'Mile': 1609.344,
    },
    'Weight': {
      'Kilogram': 1.0,
      'Gram': 0.001,
      'Milligram': 0.000001,
      'Pound': 0.45359237,
      'Ounce': 0.0283495,
      'Ton': 1000.0,
    },
    'Temperature': {
      'Celsius': 1.0,
      'Fahrenheit': 1.0,
      'Kelvin': 1.0,
    },
  };

  @override
  void initState() {
    super.initState();
    _convert();
  }

  void _convert() {
    final input = double.tryParse(_controller.text.trim()) ?? 0.0;
    double out = 0.0;

    if (_category == 'Temperature') {
      double celsius = input;
      if (_fromUnit == 'Fahrenheit') celsius = (input - 32) * 5 / 9;
      if (_fromUnit == 'Kelvin') celsius = input - 273.15;

      if (_toUnit == 'Celsius') out = celsius;
      if (_toUnit == 'Fahrenheit') out = (celsius * 9 / 5) + 32;
      if (_toUnit == 'Kelvin') out = celsius + 273.15;
    } else {
      final map = _units[_category]!;
      final base = input * map[_fromUnit]!;
      out = base / map[_toUnit]!;
    }

    setState(() => _result = out);
  }

  void _changeCategory(String cat) {
    final keys = _units[cat]!.keys.toList();
    setState(() {
      _category = cat;
      _fromUnit = keys[0];
      _toUnit = keys[1];
    });
    _convert();
  }

  String _formatResult(double val) {
    if (val == val.roundToDouble()) return val.toInt().toString();
    return val.toStringAsFixed(4).replaceFirst(RegExp(r'\.?0+$'), '');
  }

  @override
  Widget build(BuildContext context) {
    final unitList = _units[_category]!.keys.toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Unit Converter'),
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
                Row(
                  children: _units.keys.map((cat) {
                    final active = _category == cat;
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: GestureDetector(
                          onTap: () => _changeCategory(cat),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: active
                                  ? GlassTheme.accentPrimary.withOpacity(0.25)
                                  : Colors.white.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: active
                                    ? GlassTheme.accentPrimary
                                    : Colors.white.withOpacity(0.15),
                              ),
                            ),
                            child: Text(
                              cat,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: active
                                    ? GlassTheme.textPrimary
                                    : GlassTheme.textSecondary,
                                fontWeight:
                                    active ? FontWeight.w600 : FontWeight.w400,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),
                GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'From',
                        style: TextStyle(color: GlassTheme.textSecondary),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _controller,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                decimal: true,
                                signed: true,
                              ),
                              onChanged: (_) => _convert(),
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: GlassTheme.textPrimary,
                              ),
                              decoration: const InputDecoration(
                                border: InputBorder.none,
                                hintText: '0',
                              ),
                            ),
                          ),
                          DropdownButton<String>(
                            value: _fromUnit,
                            dropdownColor: const Color(0xFF1E293B),
                            underline: const SizedBox(),
                            items: unitList
                                .map((u) =>
                                    DropdownMenuItem(value: u, child: Text(u)))
                                .toList(),
                            onChanged: (v) {
                              if (v == null) return;
                              setState(() => _fromUnit = v);
                              _convert();
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Center(
                  child: IconButton(
                    onPressed: () {
                      setState(() {
                        final temp = _fromUnit;
                        _fromUnit = _toUnit;
                        _toUnit = temp;
                      });
                      _convert();
                    },
                    icon: const Icon(Icons.swap_vert_rounded,
                        color: GlassTheme.accentPrimary, size: 32),
                  ),
                ),
                const SizedBox(height: 12),
                GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'To',
                        style: TextStyle(color: GlassTheme.textSecondary),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              _formatResult(_result),
                              style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: GlassTheme.accentPrimary,
                              ),
                            ),
                          ),
                          DropdownButton<String>(
                            value: _toUnit,
                            dropdownColor: const Color(0xFF1E293B),
                            underline: const SizedBox(),
                            items: unitList
                                .map((u) =>
                                    DropdownMenuItem(value: u, child: Text(u)))
                                .toList(),
                            onChanged: (v) {
                              if (v == null) return;
                              setState(() => _toUnit = v);
                              _convert();
                            },
                          ),
                        ],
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
