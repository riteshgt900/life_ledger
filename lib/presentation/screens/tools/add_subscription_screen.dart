import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import '../../../../domain/entities/entities.dart';
import '../../../../infrastructure/database/app_database.dart';
import '../../../../core/theme/color_tokens.dart';
import '../../../../core/theme/text_tokens.dart';
import '../../../../core/components/glass_card.dart';
import '../../../../core/components/premium_button.dart';
import '../../../../core/constants/category_constants.dart';

class AddSubscriptionScreen extends StatefulWidget {
  @override
  _AddSubscriptionScreenState createState() => _AddSubscriptionScreenState();
}

class _AddSubscriptionScreenState extends State<AddSubscriptionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  
  String _category = CategoryConstants.categories.first['title'] as String;
  String _billingCycle = 'Monthly';
  DateTime _nextBillingDate = DateTime.now();

  final List<String> _billingCycles = ['Daily', 'Weekly', 'Monthly', 'Yearly'];

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _nextBillingDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(Duration(days: 3650)),
      builder: (context, child) {
         return Theme(
           data: ThemeData.dark().copyWith(
             colorScheme: ColorScheme.dark(
               primary: AnalysisColors.accentPrimary,
               surface: AnalysisColors.layer2,
             ),
           ),
           child: child!,
         );
      },
    );
    if (date != null) {
      setState(() => _nextBillingDate = date);
    }
  }

  void _save() async {
    if (!_formKey.currentState!.validate()) return;

    final sub = Subscription(
      id: Uuid().v4(),
      name: _nameCtrl.text.trim(),
      amount: double.tryParse(_amountCtrl.text.trim()) ?? 0,
      currency: 'INR',
      category: _category,
      billingCycle: _billingCycle,
      nextBillingDate: _nextBillingDate,
      isActive: true,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    await AppDatabase().upsertSubscription(sub);
    if (mounted) Navigator.pop(context);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _amountCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AnalysisColors.layer0,
      appBar: AppBar(
        title: Text('Add Subscription', style: TextStyle(color: AnalysisColors.textPrimary)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: AnalysisColors.textPrimary),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildTextField('Subscription Name', _nameCtrl, Icons.subscriptions_rounded, false),
                SizedBox(height: 24),
                _buildTextField('Amount', _amountCtrl, Icons.attach_money_rounded, true),
                SizedBox(height: 24),
                
                Text('Billing Cycle', style: TextStyle(color: AnalysisColors.textTertiary, fontSize: 12)),
                SizedBox(height: 8),
                _buildDropdown(_billingCycles, _billingCycle, (val) => setState(() => _billingCycle = val!)),
                SizedBox(height: 24),

                Text('Category', style: TextStyle(color: AnalysisColors.textTertiary, fontSize: 12)),
                SizedBox(height: 8),
                _buildCategoryDropdown(),
                SizedBox(height: 24),

                Text('Next Billing Date', style: TextStyle(color: AnalysisColors.textTertiary, fontSize: 12)),
                SizedBox(height: 8),
                InkWell(
                  onTap: _pickDate,
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                    decoration: BoxDecoration(
                      color: AnalysisColors.layer1,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AnalysisColors.divider),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(DateFormat('MMM dd, yyyy').format(_nextBillingDate), style: TextStyle(color: AnalysisColors.textPrimary, fontSize: 16)),
                        Icon(Icons.calendar_month_rounded, color: AnalysisColors.accentPrimary),
                      ],
                    ),
                  ),
                ),

                SizedBox(height: 32),
                PremiumButton(
                  onTap: _save,
                  label: 'Save Subscription',
                  icon: Icons.check_circle_rounded,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDropdown(List<String> items, String value, Function(String?) onChanged) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: AnalysisColors.layer1,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AnalysisColors.divider),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          dropdownColor: AnalysisColors.layer2,
          isExpanded: true,
          icon: Icon(Icons.keyboard_arrow_down_rounded, color: AnalysisColors.textTertiary),
          items: items.map((e) => DropdownMenuItem(
            value: e,
            child: Text(e, style: TextStyle(color: AnalysisColors.textPrimary)),
          )).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _buildCategoryDropdown() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: AnalysisColors.layer1,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AnalysisColors.divider),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _category,
          dropdownColor: AnalysisColors.layer2,
          isExpanded: true,
          icon: Icon(Icons.keyboard_arrow_down_rounded, color: AnalysisColors.textTertiary),
          items: CategoryConstants.categories.map((c) {
            final title = c['title'] as String;
            final icon = c['icon'] as IconData;
            return DropdownMenuItem(
              value: title,
              child: Row(
                children: [
                  Icon(icon, color: AnalysisColors.textSecondary, size: 20),
                  SizedBox(width: 8),
                  Text(title, style: TextStyle(color: AnalysisColors.textPrimary)),
                ],
              ),
            );
          }).toList(),
          onChanged: (v) => setState(() => _category = v!),
        ),
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller, IconData icon, bool isNumber) {
    return TextFormField(
      controller: controller,
      keyboardType: isNumber ? TextInputType.numberWithOptions(decimal: true) : TextInputType.text,
      style: TextStyle(color: AnalysisColors.textPrimary),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: AnalysisColors.textTertiary),
        prefixIcon: Icon(icon, color: AnalysisColors.textTertiary),
        filled: true,
        fillColor: AnalysisColors.layer1,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: AnalysisColors.divider)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: AnalysisColors.divider)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: AnalysisColors.accentPrimary)),
      ),
      validator: (val) => val == null || val.isEmpty ? 'Required field' : null,
    );
  }
}
