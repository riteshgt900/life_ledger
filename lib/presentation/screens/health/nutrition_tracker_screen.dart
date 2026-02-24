import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import '../../../core/utils/app_state.dart';
import '../../../core/theme/color_tokens.dart';
import '../../../core/theme/text_tokens.dart';
import '../../../core/theme/spacing.dart';
import '../../../core/components/glass_card.dart';
import '../../../domain/entities/entities.dart';

class NutritionTrackerScreen extends StatefulWidget {
  const NutritionTrackerScreen({super.key});

  @override
  State<NutritionTrackerScreen> createState() => _NutritionTrackerScreenState();
}

class _NutritionTrackerScreenState extends State<NutritionTrackerScreen> {
  void _showAddMealSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => const _AddMealSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AnalysisColors.layer0,
      appBar: AppBar(
        title: Text('Nutrition Logs', style: TextTokens.textTheme.headlineSmall),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AnalysisColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Consumer<AppState>(
        builder: (context, state, child) {
          final logs = state.todayNutritionLogs;
          if (logs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.restaurant_menu_rounded, size: 64, color: AnalysisColors.textSecondary),
                  const SizedBox(height: SpacingTokens.p4),
                  Text('No meals logged today.', style: TextTokens.textTheme.bodyMedium?.copyWith(color: AnalysisColors.textSecondary)),
                ],
              ),
            );
          }

          final totalCals = logs.fold<int>(0, (sum, log) => sum + log.calories);
          final totalProtein = logs.fold<double>(0, (sum, log) => sum + (log.protein ?? 0));
          final totalCarbs = logs.fold<double>(0, (sum, log) => sum + (log.carbs ?? 0));
          final totalFat = logs.fold<double>(0, (sum, log) => sum + (log.fat ?? 0));

          return CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.all(SpacingTokens.p4),
                sliver: SliverToBoxAdapter(
                  child: GlassCard(
                    padding: const EdgeInsets.all(SpacingTokens.p4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Today\'s Macros', style: TextTokens.textTheme.titleMedium),
                        const SizedBox(height: SpacingTokens.p3),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _macroInfo('Calories', '${totalCals}kcal', AnalysisColors.income),
                            _macroInfo('Protein', '${totalProtein.toStringAsFixed(1)}g', AnalysisColors.accentPrimary),
                            _macroInfo('Carbs', '${totalCarbs.toStringAsFixed(1)}g', AnalysisColors.accentTertiary),
                            _macroInfo('Fat', '${totalFat.toStringAsFixed(1)}g', AnalysisColors.expense),
                          ],
                        )
                      ],
                    ),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: SpacingTokens.p4),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final log = logs[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: SpacingTokens.p3),
                        child: GlassCard(
                          padding: const EdgeInsets.all(SpacingTokens.p4),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: AnalysisColors.accentPrimary.withOpacity(0.1),
                                  shape: BoxShape.circle,
                                ),
                                child: Text(log.mealType.substring(0, 1), style: TextTokens.textTheme.titleMedium?.copyWith(color: AnalysisColors.accentPrimary)),
                              ),
                              const SizedBox(width: SpacingTokens.p4),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(log.foodName, style: TextTokens.textTheme.titleMedium),
                                    const SizedBox(height: 2),
                                    Text('${log.calories} kcal • ${log.mealType}', style: TextTokens.textTheme.bodyMedium),
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: Icon(Icons.delete_outline_rounded, color: AnalysisColors.expenseDim),
                                onPressed: () => state.deleteNutritionLog(log.id),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                    childCount: logs.length,
                  ),
                ),
              ),
              const SliverPadding(padding: EdgeInsets.only(bottom: 100)),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddMealSheet(context),
        backgroundColor: AnalysisColors.accentPrimary,
        icon: Icon(Icons.add, color: AnalysisColors.textInverse),
        label: Text('Log Meal', style: TextTokens.textTheme.labelMedium?.copyWith(color: AnalysisColors.textInverse)),
      ),
    );
  }

  Widget _macroInfo(String label, String value, Color color) {
    return Column(
      children: [
        Text(value, style: TextTokens.textTheme.titleMedium?.copyWith(color: color)),
        const SizedBox(height: 2),
        Text(label, style: TextTokens.textTheme.labelSmall?.copyWith(color: AnalysisColors.textSecondary)),
      ],
    );
  }
}

class _AddMealSheet extends StatefulWidget {
  const _AddMealSheet();

  @override
  State<_AddMealSheet> createState() => _AddMealSheetState();
}

class _AddMealSheetState extends State<_AddMealSheet> {
  String _mealType = 'Lunch';
  final _foodController = TextEditingController();
  final _caloriesController = TextEditingController();
  final _proteinController = TextEditingController();
  final _carbsController = TextEditingController();
  final _fatController = TextEditingController();
  String? _scannedBarcode;
  bool _isLoadingScan = false;

  void _save() {
    final food = _foodController.text.trim();
    final calories = int.tryParse(_caloriesController.text);
    if (food.isEmpty || calories == null) return;

    final log = NutritionLog(
      id: const Uuid().v4(),
      date: DateTime.now(),
      mealType: _mealType,
      foodName: food,
      calories: calories,
      protein: double.tryParse(_proteinController.text),
      carbs: double.tryParse(_carbsController.text),
      fat: double.tryParse(_fatController.text),
      barcode: _scannedBarcode,
    );

    Provider.of<AppState>(context, listen: false).saveNutritionLog(log);
    Navigator.pop(context);
  }

  Future<void> _scanBarcode() async {
    final barcode = await Navigator.push<String?>(
      context,
      MaterialPageRoute(builder: (context) => const _BarcodeScannerScreen()),
    );
    if (barcode != null && barcode.isNotEmpty) {
      setState(() {
        _scannedBarcode = barcode;
        _isLoadingScan = true;
      });
      // Query OpenFoodFacts
      try {
        final url = Uri.parse('https://world.openfoodfacts.org/api/v0/product/$barcode.json');
        final response = await http.get(url);
        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          if (data['status'] == 1) {
            final product = data['product'];
            final name = product['product_name'] ?? product['generic_name'] ?? 'Unknown Item';
            final nutriments = product['nutriments'] ?? {};
            
            setState(() {
              _foodController.text = name;
              _caloriesController.text = (nutriments['energy-kcal_100g']?.toString() ?? '');
              _proteinController.text = (nutriments['proteins_100g']?.toString() ?? '');
              _carbsController.text = (nutriments['carbohydrates_100g']?.toString() ?? '');
              _fatController.text = (nutriments['fat_100g']?.toString() ?? '');
            });
          } else {
             _showError('Product not found in database.');
          }
        } else {
           _showError('Failed to fetch data.');
        }
      } catch (e) {
         _showError('Error scanning product.');
      } finally {
        setState(() {
          _isLoadingScan = false;
        });
      }
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: AnalysisColors.expense, behavior: SnackBarBehavior.floating));
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        height: MediaQuery.of(context).size.height * 0.8,
        padding: const EdgeInsets.all(SpacingTokens.p4),
        decoration: BoxDecoration(
          color: AnalysisColors.layer1,
          borderRadius: const BorderRadius.only(topLeft: Radius.circular(24), topRight: Radius.circular(24)),
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AnalysisColors.borderDefault, borderRadius: BorderRadius.circular(2)))),
              const SizedBox(height: SpacingTokens.p4),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Log Meal', style: TextTokens.textTheme.titleLarge),
                  IconButton(
                    icon: _isLoadingScan ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) : Icon(Icons.qr_code_scanner_rounded, color: AnalysisColors.accentPrimary),
                    onPressed: _isLoadingScan ? null : _scanBarcode,
                    tooltip: 'Scan Barcode',
                  ),
                ],
              ),
              const SizedBox(height: SpacingTokens.p3),
              DropdownButtonFormField<String>(
                value: _mealType,
                dropdownColor: AnalysisColors.layer2,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: AnalysisColors.layer2,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                ),
                style: TextTokens.textTheme.bodyMedium,
                items: ['Breakfast', 'Lunch', 'Dinner', 'Snack'].map((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(value),
                  );
                }).toList(),
                onChanged: (val) => setState(() => _mealType = val!),
              ),
              const SizedBox(height: SpacingTokens.p3),
              _buildField('Food Name', _foodController),
              const SizedBox(height: SpacingTokens.p3),
              _buildField('Calories (kcal)', _caloriesController, isNumber: true),
              const SizedBox(height: SpacingTokens.p3),
              Row(
                children: [
                  Expanded(child: _buildField('Protein (g)', _proteinController, isNumber: true)),
                  const SizedBox(width: SpacingTokens.p2),
                  Expanded(child: _buildField('Carbs (g)', _carbsController, isNumber: true)),
                  const SizedBox(width: SpacingTokens.p2),
                  Expanded(child: _buildField('Fat (g)', _fatController, isNumber: true)),
                ],
              ),
              const SizedBox(height: SpacingTokens.p6),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AnalysisColors.accentPrimary,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: _save,
                  child: Text('Save Meal', style: TextTokens.textTheme.labelMedium?.copyWith(color: AnalysisColors.textInverse)),
                ),
              ),
              const SizedBox(height: SpacingTokens.p4),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildField(String hint, TextEditingController controller, {bool isNumber = false}) {
    return TextField(
      controller: controller,
      keyboardType: isNumber ? const TextInputType.numberWithOptions(decimal: true) : TextInputType.text,
      style: TextTokens.textTheme.bodyMedium,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextTokens.textTheme.bodyMedium?.copyWith(color: AnalysisColors.textSecondary),
        filled: true,
        fillColor: AnalysisColors.layer2,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      ),
    );
  }
}

class _BarcodeScannerScreen extends StatefulWidget {
  const _BarcodeScannerScreen();
  @override
  State<_BarcodeScannerScreen> createState() => _BarcodeScannerScreenState();
}

class _BarcodeScannerScreenState extends State<_BarcodeScannerScreen> {
  bool _detected = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Scan Product Barcode'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: MobileScanner(
        onDetect: (capture) {
          if (_detected) return;
          final List<Barcode> barcodes = capture.barcodes;
          for (final barcode in barcodes) {
            if (barcode.rawValue != null) {
              _detected = true;
              Navigator.pop(context, barcode.rawValue);
              break;
            }
          }
        },
      ),
    );
  }
}
