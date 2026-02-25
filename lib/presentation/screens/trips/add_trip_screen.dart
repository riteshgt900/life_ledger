import 'package:life_ledger/core/theme/color_tokens.dart';
import 'package:flutter/material.dart';
import 'package:life_ledger/core/utils/app_toast.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_state.dart';

class AddTripScreen extends StatefulWidget {
  final Map<String, dynamic>? initialData; // If editing

  const AddTripScreen({super.key, this.initialData});

  @override
  State<AddTripScreen> createState() => _AddTripScreenState();
}

class _AddTripScreenState extends State<AddTripScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _destinationController;
  late TextEditingController _budgetController;
  late TextEditingController _notesController;
  DateTime? _startDate;
  DateTime? _endDate;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialData?['name']);
    _destinationController = TextEditingController(text: widget.initialData?['destination']);
    _budgetController = TextEditingController(text: widget.initialData?['budget']?.toString());
    _notesController = TextEditingController(text: widget.initialData?['notes']);
    
    if (widget.initialData != null) {
      if (widget.initialData!['start_date'] != null) {
        _startDate = DateTime.fromMillisecondsSinceEpoch(widget.initialData!['start_date']);
      }
      if (widget.initialData!['end_date'] != null) {
        _endDate = DateTime.fromMillisecondsSinceEpoch(widget.initialData!['end_date']);
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _destinationController.dispose();
    _budgetController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AnalysisColors.layer0,
      appBar: AppBar(
        title: Text(widget.initialData == null ? 'New Trip' : 'Edit Trip'),
        backgroundColor: AnalysisColors.layer0,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildTextField(
                controller: _nameController,
                label: 'Trip Name',
                hint: 'e.g., Paris 2024, Goa Vacation',
                icon: Icons.flight,
                validator: (v) => v == null || v.isEmpty ? 'Please enter a name' : null,
              ),
              SizedBox(height: 16),
              _buildTextField(
                controller: _destinationController,
                label: 'Destination',
                hint: 'City, Country',
                icon: Icons.location_on_outlined,
              ),
              SizedBox(height: 16),
              _buildTextField(
                controller: _budgetController,
                label: 'Budget (Optional)',
                hint: '0.00',
                icon: Icons.account_balance_wallet_outlined,
                keyboardType: TextInputType.number,
              ),
              SizedBox(height: 16),
              _buildDateRangePicker(),
              SizedBox(height: 16),
              _buildTextField(
                controller: _notesController,
                label: 'Notes',
                hint: 'Flight details, hotel info...',
                icon: Icons.notes,
                maxLines: 3,
              ),
              SizedBox(height: 32),
              ElevatedButton(
                onPressed: _isSaving ? null : _saveTrip,
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: AnalysisColors.accentPurple,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: _isSaving
                    ? CircularProgressIndicator(color: AnalysisColors.layer0)
                    : Text('Save Trip', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AnalysisColors.layer0)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType? keyboardType,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: AnalysisColors.textTertiary, fontSize: 13, fontWeight: FontWeight.w500)),
        SizedBox(height: 8),
        TextFormField(
          controller: controller,
          style: TextStyle(color: AnalysisColors.textPrimary),
          keyboardType: keyboardType,
          maxLines: maxLines,
          validator: validator,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: AnalysisColors.textTertiary.withOpacity(0.5)),
            prefixIcon: Icon(icon, color: AnalysisColors.accentPurple),
            filled: true,
            fillColor: AnalysisColors.layer2,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: borderSide(AnalysisColors.divider)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: AnalysisColors.accentPurple)),
          ),
        ),
      ],
    );
  }

  BorderSide borderSide(Color color) => BorderSide(color: color.withOpacity(0.5));

  Widget _buildDateRangePicker() {
    return InkWell(
      onTap: () async {
        final result = await showDateRangePicker(
          context: context,
          firstDate: DateTime(2020),
          lastDate: DateTime(2030),
          initialDateRange: _startDate != null && _endDate != null
              ? DateTimeRange(start: _startDate!, end: _endDate!)
              : null,
          builder: (context, child) {
            return Theme(
              data: Theme.of(context).copyWith(
                colorScheme: ColorScheme.dark(
                  primary: AnalysisColors.accentPurple,
                  onPrimary: AnalysisColors.layer0,
                  surface: AnalysisColors.layer2,
                  onSurface: AnalysisColors.textPrimary,
                ),
              ),
              child: child!,
            );
          },
        );
        if (result != null) {
          setState(() {
            _startDate = result.start;
            _endDate = result.end;
          });
        }
      },
      child: Container(
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AnalysisColors.layer2,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AnalysisColors.divider),
        ),
        child: Row(
          children: [
            Icon(Icons.calendar_today, color: AnalysisColors.accentPurple),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Date Range', style: TextStyle(color: AnalysisColors.textTertiary, fontSize: 12)),
                  SizedBox(height: 4),
                  Text(
                    _startDate == null 
                        ? 'Select Dates' 
                        : '${DateFormat.MMMd().format(_startDate!)} - ${DateFormat.MMMd().format(_endDate ?? _startDate!)}',
                    style: TextStyle(color: AnalysisColors.textPrimary, fontWeight: FontWeight.w600, fontSize: 15),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, color: AnalysisColors.textTertiary, size: 14),
          ],
        ),
      ),
    );
  }

  Future<void> _saveTrip() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _isSaving = true);
    
    try {
      final state = Provider.of<AppState>(context, listen: false);
      await state.saveTrip(
        id: widget.initialData?['id'],
        name: _nameController.text.trim(),
        destination: _destinationController.text.trim(),
        startDate: _startDate,
        endDate: _endDate,
        budget: double.tryParse(_budgetController.text),
        notes: _notesController.text.trim(),
        status: _startDate != null && _startDate!.isAfter(DateTime.now()) ? 'planned' : 'active',
      );
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) AppToast.show(context, 'Error: $e');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }
}
