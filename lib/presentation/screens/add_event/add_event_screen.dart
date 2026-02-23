import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import '../../../core/theme/app_theme.dart'; // This now uses V3 tokens
import '../../../core/theme/color_tokens.dart'; // Direct token access
import '../../../core/theme/text_tokens.dart';
import '../../../core/theme/spacing.dart';
import '../../../core/utils/app_state.dart';
import '../../../core/constants/category_constants.dart';
import '../../../core/components/premium_button.dart';
import '../../../core/components/custom_numpad.dart';
import '../../../core/components/glass_card.dart';

class AddEventScreen extends StatefulWidget {
  final DateTime? initialDate;
  final String? initialTripId;

  const AddEventScreen({
    super.key,
    this.initialDate,
    this.initialTripId,
  });

  @override
  State<AddEventScreen> createState() => _AddEventScreenState();
}

class _AddEventScreenState extends State<AddEventScreen> with SingleTickerProviderStateMixin {
  // State
  bool _isExpense = true; // Toggle state
  String _amountStr = '0';
  String _selectedCategory = ''; // Empty initially to show grid
  DateTime _selectedDate = DateTime.now();
  String? _selectedTripId;
  String _note = '';
  String? _receiptPath;
  bool _isSaving = false;

  // Animation
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    if (widget.initialDate != null) _selectedDate = widget.initialDate!;
    _selectedTripId = widget.initialTripId;
    
    // Animation setup related to transition entry
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _fadeAnimation = CurvedAnimation(parent: _animationController, curve: Curves.easeOut);
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  // Logic Helpers
  void _onNumpadKey(String value) {
    if (_amountStr.length > 9) return; // Prevent overflow
    if (value == '.' && _amountStr.contains('.')) return;
    
    setState(() {
      if (_amountStr == '0' && value != '.') {
        _amountStr = value;
      } else {
        _amountStr += value;
      }
    });
  }

  void _onBackspace() {
    setState(() {
      if (_amountStr.length > 1) {
        _amountStr = _amountStr.substring(0, _amountStr.length - 1);
      } else {
        _amountStr = '0';
      }
    });
  }
  
  void _onClear() {
    setState(() => _amountStr = '0');
  }

  Color get _activeColor => _isExpense ? AnalysisColors.expense : AnalysisColors.income;

  @override
  Widget build(BuildContext context) {
    // V3.0 "Add Entry" Layout
    return Scaffold(
      backgroundColor: AnalysisColors.layer0,
      body: SafeArea(
        child: Column(
          children: [
            // 1. Header (Drag Handle + Title/Close)
            _buildHeader(),

            // 2. Toggle (Income / Expense)
            _buildToggle(),
            
            const SizedBox(height: SpacingTokens.p4),

            // 3. Amount Display
            _buildAmountDisplay(),
            
            const SizedBox(height: SpacingTokens.p2),

            // 4. Smart Chips (Suggestions)
            _buildSmartChips(),
            
            const Spacer(),

            // 5. Quick Details Row
            _buildQuickDetails(),

            const SizedBox(height: SpacingTokens.p4),
            
            // 6. Numpad or Category Grid? 
            // The prompt says "Category Grid (visible if category not yet selected)" and "Custom Numpad"
            // We need the Numpad to enter amount. Let's put Numpad as primary, and category picker as a sub-sheet or above it.
            // Actually prompt says: "4. CUSTOM NUMPAD ... 6. CATEGORY GRID (visible if category not yet selected)"
            // This implies dynamic visibility. 
            // Let's show Numpad always, and Category Grid takes over or overlay?
            // "5. QUICK DETAILS ROW... [Category] pill"
            // Let's stick to: Numpad is always there. Category is selected via the Pill or Smart Chips.
            // Wait, "visible if category not yet selected" -> implies a state where grid is shown instead of something else.
            // Let's implement the Quick Details Row pills opening sub-sheets as per prompt.
            
            // 7. Numpad & Submit
            Expanded(
              flex: 5,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: SpacingTokens.p4),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    CustomNumpad(
                      onKeyPressed: _onNumpadKey,
                      onBackspace: _onBackspace,
                      onClear: _onClear,
                    ),
                    const SizedBox(height: SpacingTokens.p4),
                    PremiumButton(
                      label: _isExpense ? 'Save Expense' : 'Save Income',
                      variant: ButtonVariant.primary, // We'll override color
                      onTap: _validateAndSave,
                      isLoading: _isSaving,
                    ),
                    const SizedBox(height: SpacingTokens.p2),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(SpacingTokens.p4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.close, color: AnalysisColors.textSecondary),
            onPressed: () => Navigator.pop(context),
          ),
          Container(
            width: 40, 
            height: 4, 
            decoration: BoxDecoration(
              color: AnalysisColors.layer4, 
              borderRadius: BorderRadius.circular(2)
            ),
          ),
          const SizedBox(width: 48), // Balance spacing
        ],
      ),
    );
  }

  Widget _buildToggle() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: SpacingTokens.p6),
      height: 44,
      decoration: BoxDecoration(
        color: AnalysisColors.layer3,
        borderRadius: BorderRadius.circular(SpacingTokens.r4),
      ),
      child: Stack(
        children: [
          AnimatedAlign(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            alignment: _isExpense ? Alignment.centerRight : Alignment.centerLeft,
            child: Container(
              width: MediaQuery.of(context).size.width * 0.5 - SpacingTokens.p6,
              margin: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: _activeColor.withOpacity(0.15),
                borderRadius: BorderRadius.circular(SpacingTokens.r3),
                border: Border.all(color: _activeColor.withOpacity(0.5)),
              ),
            ),
          ),
          Row(
            children: [
              Expanded(child: _buildToggleItem('Income', !_isExpense)),
              Expanded(child: _buildToggleItem('Expense', _isExpense)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildToggleItem(String label, bool isActive) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        setState(() => _isExpense = label == 'Expense');
      },
      behavior: HitTestBehavior.opaque,
      child: Center(
        child: Text(
          label.toUpperCase(),
          style: TextTokens.textTheme.labelLarge?.copyWith(
            color: isActive ? _activeColor : AnalysisColors.textSecondary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  Widget _buildAmountDisplay() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 8, right: 4),
              child: Text(
                '₹',
                style: TextTokens.textTheme.displaySmall?.copyWith(
                  color: AnalysisColors.textSecondary,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 200),
              style: TextTokens.amountXL.copyWith(
                color: _activeColor,
                fontSize: 56,
              ),
              child: Text(_amountStr),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSmartChips() {
    final suggestions = [
      {'icon': '☕', 'label': 'Coffee', 'amount': '150', 'cat': 'Food > Coffee'},
      {'icon': '🚗', 'label': 'Uber', 'amount': '300', 'cat': 'Transport > Taxi'},
      {'icon': '🥗', 'label': 'Lunch', 'amount': '250', 'cat': 'Food > Lunch'},
    ];

    return SizedBox(
      height: 36,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: SpacingTokens.p6),
        scrollDirection: Axis.horizontal,
        itemCount: suggestions.length + 1,
        separatorBuilder: (_, __) => const SizedBox(width: SpacingTokens.p2),
        itemBuilder: (context, index) {
          if (index == 0) {
            return Center(
              child: Text(
                'SUGGESTIONS',
                style: TextTokens.textTheme.labelSmall,
              ),
            );
          }
          final item = suggestions[index - 1];
          return GestureDetector(
            onTap: () {
              setState(() {
                _amountStr = item['amount']!;
                _selectedCategory = item['cat']!;
                _isExpense = true;
              });
              HapticFeedback.lightImpact();
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                border: Border.all(color: AnalysisColors.borderDefault),
                borderRadius: BorderRadius.circular(SpacingTokens.rFull),
              ),
              alignment: Alignment.center,
              child: Row(
                children: [
                  Text(item['icon']!),
                  const SizedBox(width: 4),
                  Text(item['label']!, style: TextTokens.textTheme.bodyMedium),
                  const SizedBox(width: 4),
                  Text('₹${item['amount']}', style: TextTokens.amountS.copyWith(color: AnalysisColors.textSecondary)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildQuickDetails() {
    return SizedBox(
      height: 40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: SpacingTokens.p6),
        children: [
          // Category Pill
          _buildDetailPill(
            icon: Icons.category_rounded,
            label: _selectedCategory.isEmpty ? 'Category' : _selectedCategory.split('>').last.trim(),
            isActive: _selectedCategory.isNotEmpty,
            onTap: _showCategorySheet,
          ),
          const SizedBox(width: SpacingTokens.p2),
          
          // Date Pill
          _buildDetailPill(
            icon: Icons.calendar_today_rounded,
            label: DateFormat('d MMM').format(_selectedDate),
            isActive: true,
            onTap: _showDateSheet,
          ),
          const SizedBox(width: SpacingTokens.p2),

          // Note Pill
          _buildDetailPill(
            icon: Icons.edit_note_rounded,
            label: _note.isEmpty ? 'Note' : 'Note Added',
            isActive: _note.isNotEmpty,
            onTap: _showNoteSheet,
          ),
          const SizedBox(width: SpacingTokens.p2),

          // Trip Pill
          _buildDetailPill(
            icon: Icons.flight_takeoff_rounded,
            label: _selectedTripId == null ? 'Trip' : 'On Trip',
            isActive: _selectedTripId != null,
            onTap: _showTripSheet,
          ),
        ],
      ),
    );
  }

  Widget _buildDetailPill({
    required IconData icon,
    required String label,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? _activeColor.withOpacity(0.15) : AnalysisColors.layer3,
          borderRadius: BorderRadius.circular(SpacingTokens.rFull),
          border: isActive ? Border.all(color: _activeColor.withOpacity(0.3)) : null,
        ),
        child: Row(
          children: [
            Icon(icon, size: 16, color: isActive ? _activeColor : AnalysisColors.textSecondary),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextTokens.textTheme.labelLarge?.copyWith(
                color: isActive ? _activeColor : AnalysisColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ===========================================================================
  // SHEETS
  // ===========================================================================

  void _showCategorySheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AnalysisColors.layer2,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(SpacingTokens.r8)),
      ),
      isScrollControlled: true, // Allow full height if needed
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.7,
          minChildSize: 0.5,
          maxChildSize: 0.9,
          expand: false,
          builder: (context, scrollController) {
            return Column(
              children: [
                const SizedBox(height: SpacingTokens.p4),
                Text('Select Category', style: TextTokens.textTheme.headlineMedium),
                const SizedBox(height: SpacingTokens.p4),
                Expanded(
                  child: ListView.builder(
                    controller: scrollController,
                    itemCount: CategoryConstants.rootCategories.length,
                    itemBuilder: (context, index) {
                      final root = CategoryConstants.rootCategories[index];
                      final subs = CategoryConstants.getChildren(root.name);
                      
                      return ExpansionTile(
                        title: Text(root.name, style: TextTokens.textTheme.titleLarge),
                        leading: Icon(
                          root.icon,
                          color: root.color,
                        ),
                        children: subs.map((sub) {
                          return ListTile(
                            title: Text(sub.name),
                            leading: Icon(sub.icon, size: 18, color: sub.color),
                            contentPadding: const EdgeInsets.only(left: 60),
                            onTap: () {
                              setState(() => _selectedCategory = sub.fullPath);
                              Navigator.pop(context);
                            },
                          );
                        }).toList(),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showDateSheet() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: AppTheme.darkTheme.copyWith(
            colorScheme: ColorScheme.dark(
              primary: _activeColor,
              surface: AnalysisColors.layer3,
              onSurface: AnalysisColors.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  void _showNoteSheet() {
    final controller = TextEditingController(text: _note);
    showModalBottomSheet(
      context: context,
      backgroundColor: AnalysisColors.layer2,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          left: 20,
          right: 20,
          top: 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Add Note', style: TextTokens.textTheme.headlineMedium),
            const SizedBox(height: 20),
            TextField(
              controller: controller,
              autofocus: true,
              maxLines: 3,
              decoration: const InputDecoration(hintText: 'Enter details...'),
            ),
            const SizedBox(height: 20),
            PremiumButton(
              label: 'Done',
              onTap: () {
                setState(() => _note = controller.text);
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showTripSheet() {
    final state = Provider.of<AppState>(context, listen: false);
    final activeTrips = state.trips.where((t) => t.status != 'completed').toList();
    
    if (activeTrips.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No active trips found. Create one in the Trips tab!')),
      );
      return;
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: AnalysisColors.layer2,
      builder: (context) {
        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
             Text('Select Trip', style: TextTokens.textTheme.headlineMedium),
             const SizedBox(height: 10),
             ListTile(
               title: const Text('None'),
               onTap: () {
                 setState(() => _selectedTripId = null);
                 Navigator.pop(context);
               },
             ),
             ...activeTrips.map((trip) => ListTile(
               title: Text(trip.name),
               subtitle: Text('${trip.startDate != null ? DateFormat('MMM d').format(trip.startDate!) : "?"} - ${trip.endDate != null ? DateFormat('MMM d').format(trip.endDate!) : "?"}'),
               onTap: () {
                 setState(() => _selectedTripId = trip.id);
                 Navigator.pop(context);
               },
             )),
          ],
        );
      },
    );
  }

  // ===========================================================================
  // SAVE LOGIC
  // ===========================================================================

  void _validateAndSave() async {
    if (_amountStr == '0' || _amountStr == '0.') return;
    if (_selectedCategory.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a category')),
      );
      _showCategorySheet();
      return;
    }

    setState(() => _isSaving = true);
    
    final amount = double.tryParse(_amountStr) ?? 0.0;
    
    try {
      final state = Provider.of<AppState>(context, listen: false);
      
      // Combine date with current time
      final now = DateTime.now();
      final eventDate = DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
        now.hour,
        now.minute,
      );

      if (_isExpense) {
        await state.addExpense(
          title: _note.isNotEmpty ? _note.split('\n').first : 'Expense',
          amount: amount,
          category: _selectedCategory,
          date: eventDate,
          notes: _note.isNotEmpty ? _note : null,
          tripId: _selectedTripId,
          receiptPath: _receiptPath,
        );
      } else {
        await state.addIncome(
          title: _note.isNotEmpty ? _note.split('\n').first : 'Income',
          amount: amount,
          category: _selectedCategory,
          date: eventDate,
          notes: _note.isNotEmpty ? _note : null,
          receiptPath: _receiptPath,
        );
      }

      if (mounted) {
        Navigator.pop(context);
         ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Transaction saved'),
            backgroundColor: AnalysisColors.accentSecondary,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: AnalysisColors.expense),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  // Helpers copied from original file for icon mapping
  IconData _findCategoryIcon(String catName) {
    if (catName.contains('Food')) return Icons.restaurant;
    if (catName.contains('Transport')) return Icons.directions_car;
    if (catName.contains('Shopping')) return Icons.shopping_bag;
    if (catName.contains('Entertainment')) return Icons.movie;
    if (catName.contains('Health')) return Icons.local_hospital;
    return Icons.category;
  }

  Color _findCategoryColor(String catName) {
    if (catName.contains('Food')) return AnalysisColors.catFood;
    if (catName.contains('Transport')) return AnalysisColors.catTransport;
    return AnalysisColors.accentPrimary;
  }
}

