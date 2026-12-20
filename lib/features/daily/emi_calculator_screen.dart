import 'dart:math';
import 'package:flutter/material.dart';
import '../../core/theme/glass_theme.dart';

class EmiCalculatorScreen extends StatefulWidget {
  const EmiCalculatorScreen({super.key});

  @override
  State<EmiCalculatorScreen> createState() => _EmiCalculatorScreenState();
}

class _EmiCalculatorScreenState extends State<EmiCalculatorScreen> {
  final _amountCtrl = TextEditingController(text: '500000');
  final _rateCtrl = TextEditingController(text: '9.5');
  final _monthsCtrl = TextEditingController(text: '60');

  double _emi = 0;
  double _totalInterest = 0;
  double _totalPayment = 0;

  @override
  void initState() {
    super.initState();
    _calculate();
  }

  void _calculate() {
    final p = double.tryParse(_amountCtrl.text.trim()) ?? 0;
    final annualRate = double.tryParse(_rateCtrl.text.trim()) ?? 0;
    final n = double.tryParse(_monthsCtrl.text.trim()) ?? 0;

    if (p <= 0 || n <= 0) {
      setState(() {
        _emi = 0;
        _totalInterest = 0;
        _totalPayment = 0;
      });
      return;
    }

    if (annualRate <= 0) {
      setState(() {
        _emi = p / n;
        _totalPayment = p;
        _totalInterest = 0;
      });
      return;
    }

    final r = annualRate / 12 / 100;
    final factor = pow(1 + r, n);
    final emi = (p * r * factor) / (factor - 1);
    final total = emi * n;

    setState(() {
      _emi = emi;
      _totalPayment = total;
      _totalInterest = total - p;
    });
  }

  String _fmt(double v) => v.round().toString();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('EMI & Finance'),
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
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                GlassCard(
                  child: Column(
                    children: [
                      _buildInput('Loan Amount (₹)', _amountCtrl),
                      const SizedBox(height: 14),
                      _buildInput('Interest Rate (% per year)', _rateCtrl),
                      const SizedBox(height: 14),
                      _buildInput('Tenure (Months)', _monthsCtrl),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                GlassCard(
                  child: Column(
                    children: [
                      const Text(
                        'Monthly EMI',
                        style: TextStyle(
                          color: GlassTheme.textSecondary,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '₹ ${_fmt(_emi)}',
                        style: const TextStyle(
                          fontSize: 34,
                          fontWeight: FontWeight.bold,
                          color: GlassTheme.accentPrimary,
                        ),
                      ),
                      const Divider(color: Colors.white24, height: 28),
                      _buildRow('Principal Amount',
                          '₹ ${_fmt(double.tryParse(_amountCtrl.text) ?? 0)}'),
                      const SizedBox(height: 8),
                      _buildRow('Total Interest', '₹ ${_fmt(_totalInterest)}'),
                      const SizedBox(height: 8),
                      _buildRow('Total Payment', '₹ ${_fmt(_totalPayment)}'),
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

  Widget _buildInput(String label, TextEditingController ctrl) {
    return TextField(
      controller: ctrl,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      onChanged: (_) => _calculate(),
      style: const TextStyle(color: GlassTheme.textPrimary, fontSize: 18),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: GlassTheme.textSecondary),
        filled: true,
        fillColor: Colors.white.withOpacity(0.06),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.15)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.15)),
        ),
      ),
    );
  }

  Widget _buildRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: GlassTheme.textSecondary)),
        Text(
          value,
          style: const TextStyle(
            color: GlassTheme.textPrimary,
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
      ],
    );
  }
}
