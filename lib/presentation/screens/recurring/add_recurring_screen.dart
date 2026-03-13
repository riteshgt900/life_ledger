import 'package:flutter/material.dart';
import '../../../../domain/entities/entities.dart';
import '../../../../infrastructure/database/app_database.dart';
import '../../../../core/theme/color_tokens.dart';
import '../../../../core/theme/text_tokens.dart';
import '../../../../core/components/glass_card.dart';
import '../../../../core/enums/app_enums.dart';
import '../../../../core/utils/haptic_system.dart';
import '../../../../core/components/premium_button.dart';
import 'package:flutter_animate/flutter_animate.dart';

class AddRecurringScreen extends StatefulWidget {
  @override
  _AddRecurringScreenState createState() => _AddRecurringScreenState();
}

class _AddRecurringScreenState extends State<AddRecurringScreen> {
  final AppDatabase _db = AppDatabase();
  final _formKey = GlobalKey<FormState>();

  String _title = '';
  double _amount = 0;
  String _category = 'Housing';
  Frequency _frequency = Frequency.monthly;
  DateTime _nextDate = DateTime.now();
  bool _isIncome = false; // true = salary/income, false = expense

  final List<String> _categories = [
    'Housing', 'Shopping', 'Subscriptions', 'Utilities', 'Food', 'Transport', 'Insurance', 'Income'
  ];

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _nextDate,
      firstDate: DateTime.now().subtract(const Duration(days: 30)),
      lastDate: DateTime.now().add(const Duration(days: 3650)),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: ColorScheme.dark(
              primary: AnalysisColors.accentPrimary,
              surface: AnalysisColors.layer1,
              onSurface: AnalysisColors.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _nextDate) {
      setState(() => _nextDate = picked);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    final tx = RecurringTransaction(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: _title,
      amount: _amount,
      category: _category,
      frequency: _frequency,
      nextDueDate: _nextDate,
      isIncome: _isIncome,
    );

    await _db.insertRecurringTransaction(tx);
    HapticSystem.success();
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AnalysisColors.layer0,
      appBar: AppBar(
        title: Text('Add Recurring', style: TextStyle(color: AnalysisColors.textPrimary)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: AnalysisColors.textPrimary),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Animate(
                child: GlassCard(
                  borderRadius: 16,
                  padding: const EdgeInsets.all(24),
                  child: Column(
                  children: [
                    TextFormField(
                      style: TextStyle(color: AnalysisColors.textPrimary, fontSize: 18),
                      decoration: InputDecoration(
                        labelText: 'Title',
                        labelStyle: TextStyle(color: AnalysisColors.textSecondary),
                        enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: AnalysisColors.layer2)),
                        focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: AnalysisColors.accentPrimary)),
                      ),
                      validator: (val) => val == null || val.isEmpty ? 'Required' : null,
                      onSaved: (val) => _title = val!.trim(),
                    ),
                    const SizedBox(height: 24),
                    TextFormField(
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      style: TextStyle(color: AnalysisColors.textPrimary, fontSize: 32, fontWeight: FontWeight.bold),
                      decoration: InputDecoration(
                        labelText: 'Amount (₹)',
                        labelStyle: TextStyle(color: AnalysisColors.textSecondary),
                        prefixText: '₹ ',
                        prefixStyle: TextStyle(color: AnalysisColors.textTertiary, fontSize: 32),
                        enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: AnalysisColors.layer2)),
                        focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: AnalysisColors.accentPrimary)),
                      ),
                      validator: (val) {
                        if (val == null || val.isEmpty) return 'Required';
                        if (double.tryParse(val) == null) return 'Invalid amount';
                        return null;
                      },
                      onSaved: (val) => _amount = double.parse(val!),
                    ),
                    const SizedBox(height: 24),
                    // Income vs Expense toggle
                    Row(
                      children: [
                        Text('Type: ', style: TextStyle(color: AnalysisColors.textSecondary, fontSize: 14)),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ToggleButtons(
                            isSelected: [!_isIncome, _isIncome],
                            onPressed: (i) {
                              HapticSystem.lightTap();
                              setState(() => _isIncome = i == 1);
                            },
                            borderRadius: BorderRadius.circular(10),
                            selectedColor: Colors.white,
                            fillColor: _isIncome ? AnalysisColors.income : AnalysisColors.expense,
                            color: AnalysisColors.textSecondary,
                            borderColor: AnalysisColors.layer2,
                            selectedBorderColor: _isIncome ? AnalysisColors.income : AnalysisColors.expense,
                            constraints: const BoxConstraints(minWidth: 80, minHeight: 36),
                            children: const [
                              Text('Expense'),
                              Text('Income'),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    DropdownButtonFormField<String>(
                      value: _category,
                      dropdownColor: AnalysisColors.layer2,
                      style: TextStyle(color: AnalysisColors.textPrimary, fontSize: 16),
                      decoration: InputDecoration(
                        labelText: 'Category',
                        labelStyle: TextStyle(color: AnalysisColors.textSecondary),
                        enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: AnalysisColors.layer2)),
                      ),
                      items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                      onChanged: (val) {
                        HapticSystem.lightTap();
                        setState(() => _category = val!);
                      },
                    ),
                    const SizedBox(height: 24),
                    DropdownButtonFormField<Frequency>(
                      value: _frequency,
                      dropdownColor: AnalysisColors.layer2,
                      style: TextStyle(color: AnalysisColors.textPrimary, fontSize: 16),
                      decoration: InputDecoration(
                        labelText: 'Frequency',
                        labelStyle: TextStyle(color: AnalysisColors.textSecondary),
                        enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: AnalysisColors.layer2)),
                      ),
                      items: Frequency.values.map((f) => DropdownMenuItem(value: f, child: Text(f.name.toUpperCase()))).toList(),
                      onChanged: (val) {
                        HapticSystem.lightTap();
                        setState(() => _frequency = val!);
                      },
                    ),
                    const SizedBox(height: 32),
                    InkWell(
                      onTap: () => _selectDate(context),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                        decoration: BoxDecoration(
                          color: AnalysisColors.layer1,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AnalysisColors.layer2),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Next Due Date',
                              style: TextStyle(color: AnalysisColors.textSecondary, fontSize: 16),
                            ),
                            Text(
                              "${_nextDate.toLocal()}".split(' ')[0],
                              style: TextStyle(color: AnalysisColors.textPrimary, fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              )).fadeIn(duration: 400.ms, delay: 100.ms).slideY(begin: 0.05, end: 0),
              const SizedBox(height: 48),
              Animate(
                child: PremiumButton(
                  onTap: _save,
                  label: 'Save Recurring Rule',
                  variant: ButtonVariant.primary,
                ),
              ).fadeIn(duration: 400.ms, delay: 400.ms),
            ],
          ),
        ),
      ),
    );
  }
}
