import 'package:flutter/material.dart';
import 'dart:math';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Loan Eligibility',
      theme: ThemeData(
        // This is the theme of your application.
        //
        // TRY THIS: Try running your application with "flutter run". You'll see
        // the application has a blue toolbar. Then, without quitting the app,
        // try changing the seedColor in the colorScheme below to Colors.green
        // and then invoke "hot reload" (save your changes or press the "hot
        // reload" button in a Flutter-supported IDE, or press "r" if you used
        // the command line to start the app).
        //
        // Notice that the counter didn't reset back to zero; the application
        // state is not lost during the reload. To reset the state, use hot
        // restart instead.
        //
        // This works for code too, not just values: Most code changes can be
        // tested with just a hot reload.
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const MyHomePage(title: 'Loan Eligibility Checker'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  // This widget is the home page of your application. It is stateful, meaning
  // that it has a State object (defined below) that contains fields that affect
  // how it looks.

  // This class is the configuration for the state. It holds the values (in this
  // case the title) provided by the parent (in this case the App widget) and
  // used by the build method of the State. Fields in a Widget subclass are
  // always marked "final".

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _ageController = TextEditingController();
  final TextEditingController _salaryController = TextEditingController();
  final TextEditingController _existingEmiController = TextEditingController();
  final TextEditingController _loanAmountController = TextEditingController();

  String? _resultMessage;
  Color? _resultColor;

  // Assumptions for estimating the new EMI from the requested loan amount
  // 12% annual interest, 5 years tenure (60 months)
  static const double _annualInterestRate = 0.12;
  static const int _tenureMonths = 60;

  double _calculateEstimatedEmi(double principal) {
    final double monthlyRate = _annualInterestRate / 12;
    final double power = pow(1 + monthlyRate, _tenureMonths).toDouble();
    final double denominator = power - 1;
    if (denominator == 0) return 0;
    final double emi = principal * monthlyRate * power / denominator;
    return emi.isFinite ? emi : 0;
  }

  void _checkEligibility() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) {
      setState(() {
        _resultMessage = null;
      });
      return;
    }

    final String name = _nameController.text.trim();
    final int age = int.parse(_ageController.text.trim());
    final double salary = double.parse(_salaryController.text.trim());
    final double existingEmi = double.parse(_existingEmiController.text.trim());
    final double requestedAmount = double.parse(_loanAmountController.text.trim());

    // Rule: requested loan amount should not exceed 10 * monthly salary
    if (requestedAmount > 10 * salary) {
      setState(() {
        _resultMessage = '$name is NOT eligible. Requested amount exceeds 10x monthly salary.';
        _resultColor = Colors.red;
      });
      return;
    }

    // Estimate new EMI from requested amount
    final double newEmi = _calculateEstimatedEmi(requestedAmount);
    final double dti = ((existingEmi + newEmi) / salary) * 100;

    final bool isAgeEligible = age >= 21 && age <= 60;
    final bool isDtiEligible = dti <= 60;

    if (isAgeEligible && isDtiEligible) {
      setState(() {
        _resultMessage = '$name is ELIGIBLE for the loan.\nDTI: ${dti.toStringAsFixed(1)}%';
        _resultColor = Colors.green;
      });
    } else {
      setState(() {
        final List<String> reasons = [];
        if (!isAgeEligible) reasons.add('Age not between 21 and 60');
        if (!isDtiEligible) reasons.add('DTI exceeds 60% (DTI: ${dti.toStringAsFixed(1)}%)');
        _resultMessage = '$name is NOT eligible. ${reasons.join('; ')}';
        _resultColor = Colors.red;
      });
    }
  }

  String? _validateRequired(String? value, {String fieldName = 'This field'}) {
    if (value == null || value.trim().isEmpty) return '$fieldName is required';
    return null;
  }

  String? _validateAge(String? value) {
    final String? base = _validateRequired(value, fieldName: 'Age');
    if (base != null) return base;
    final int? age = int.tryParse(value!.trim());
    if (age == null) return 'Enter a valid whole number for age';
    if (age < 21 || age > 60) return 'Age must be between 21 and 60';
    return null;
  }

  String? _validatePositiveNumber(String? value, {required String fieldName, bool allowZero = false}) {
    final String? base = _validateRequired(value, fieldName: fieldName);
    if (base != null) return base;
    final double? number = double.tryParse(value!.trim());
    if (number == null) return 'Enter a valid number for $fieldName';
    if (!allowZero && number <= 0) return '$fieldName must be greater than 0';
    if (allowZero && number < 0) return '$fieldName cannot be negative';
    return null;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _salaryController.dispose();
    _existingEmiController.dispose();
    _loanAmountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _nameController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Name',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => _validateRequired(v, fieldName: 'Name'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _ageController,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Age',
                  border: OutlineInputBorder(),
                ),
                validator: _validateAge,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _salaryController,
                keyboardType: TextInputType.numberWithOptions(decimal: true),
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Monthly Salary',
                  prefixText: '₹ ',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => _validatePositiveNumber(v, fieldName: 'Monthly salary'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _existingEmiController,
                keyboardType: TextInputType.numberWithOptions(decimal: true),
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Existing EMI/Debts (monthly)',
                  prefixText: '₹ ',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => _validatePositiveNumber(v, fieldName: 'Existing EMI/Debts', allowZero: true),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _loanAmountController,
                keyboardType: TextInputType.numberWithOptions(decimal: true),
                textInputAction: TextInputAction.done,
                decoration: const InputDecoration(
                  labelText: 'Loan Amount Requested',
                  prefixText: '₹ ',
                  border: OutlineInputBorder(),
                  helperText: 'Should not exceed 10 × monthly salary',
                ),
                validator: (v) => _validatePositiveNumber(v, fieldName: 'Loan amount requested'),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _checkEligibility,
                icon: const Icon(Icons.check_circle_outline),
                label: const Text('Check Eligibility'),
              ),
              if (_resultMessage != null) ...[
                const SizedBox(height: 16),
                Card(
                  color: (_resultColor ?? Colors.blue).withOpacity(0.08),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      _resultMessage!,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: _resultColor ?? Colors.black,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  '',
                  style: TextStyle(fontSize: 12, color: Colors.black54),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
