import 'package:flutter/material.dart';
import '../../core/theme/color_tokens.dart';

class PersonInputDialog extends StatefulWidget {
  final Function(String name, String? phone) onAdd;

  const PersonInputDialog({super.key, required this.onAdd});

  @override
  State<PersonInputDialog> createState() => _PersonInputDialogState();
}

class _PersonInputDialogState extends State<PersonInputDialog> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      alignment: Alignment.topCenter,
      backgroundColor: AnalysisColors.layer2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: Text(
        'Add New Person',
        style: TextStyle(
          color: AnalysisColors.textPrimary,
          fontWeight: FontWeight.w700,
          fontSize: 20,
        ),
      ),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Enter the details of the person you want to add to your debt manager.',
              style: TextStyle(color: AnalysisColors.textSecondary, fontSize: 13),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _nameController,
              autofocus: true,
              style: TextStyle(color: AnalysisColors.textPrimary),
              decoration: InputDecoration(
                labelText: 'FullName',
                labelStyle: TextStyle(color: AnalysisColors.textTertiary),
                prefixIcon: Icon(Icons.person_outline_rounded, color: AnalysisColors.accentPurple),
                filled: true,
                fillColor: AnalysisColors.layer1,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
              validator: (value) => value == null || value.isEmpty ? 'Please enter a name' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _phoneController,
              style: TextStyle(color: AnalysisColors.textPrimary),
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: 'Phone Number (Optional)',
                labelStyle: TextStyle(color: AnalysisColors.textTertiary),
                prefixIcon: Icon(Icons.phone_outlined, color: AnalysisColors.accentPrimary),
                filled: true,
                fillColor: AnalysisColors.layer1,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(
            'Cancel',
            style: TextStyle(color: AnalysisColors.textSecondary, fontWeight: FontWeight.w500),
          ),
        ),
        ElevatedButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              widget.onAdd(_nameController.text.trim(), _phoneController.text.trim());
              Navigator.pop(context);
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AnalysisColors.accentPurple,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            elevation: 0,
          ),
          child: const Text('Add Person', style: TextStyle(fontWeight: FontWeight.w700)),
        ),
      ],
      actionsPadding: const EdgeInsets.only(right: 16, bottom: 16),
    );
  }
}
