import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../../../../infrastructure/database/app_database.dart';
import '../../../../core/constants/category_constants.dart';
import '../../../../core/theme/color_tokens.dart';
import '../../../../core/components/glass_card.dart';
import '../../../../core/components/premium_button.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';

class CategoryBuilderScreen extends StatefulWidget {
  @override
  _CategoryBuilderScreenState createState() => _CategoryBuilderScreenState();
}

class _CategoryBuilderScreenState extends State<CategoryBuilderScreen> {
  final AppDatabase _db = AppDatabase();
  final _titleCtrl = TextEditingController();
  
  Color _selectedColor = AnalysisColors.accentPrimary;
  IconData _selectedIcon = Icons.category_rounded;
  List<CategoryDef> _customCats = [];
  bool _isLoading = true;

  final List<IconData> _availableIcons = [
    Icons.category_rounded, Icons.shopping_bag_rounded, Icons.fastfood_rounded,
    Icons.directions_car_rounded, Icons.flight_rounded, Icons.home_rounded,
    Icons.medical_services_rounded, Icons.sports_esports_rounded, Icons.pets_rounded,
    Icons.school_rounded, Icons.brush_rounded, Icons.fitness_center_rounded,
    Icons.stroller_rounded, Icons.weekend_rounded, Icons.headset_rounded,
  ];

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    final data = await _db.getCustomCategories();
    await CategoryConstants.loadCustomCategories(data);
    setState(() {
      _customCats = CategoryConstants.rootCategories
          .where((element) => !CategoryConstants.defaultCategories.contains(element))
          .toList();
      _isLoading = false;
    });
  }

  void _saveCategory() async {
    if (_titleCtrl.text.trim().isEmpty) return;

    final colorHex = '#${_selectedColor.value.toRadixString(16).padLeft(8, '0').substring(2)}';
    
    final newCat = {
      'id': Uuid().v4(),
      'title': _titleCtrl.text.trim(),
      'icon_code': _selectedIcon.codePoint,
      'color_hex': colorHex,
      'created_at': DateTime.now().millisecondsSinceEpoch,
    };

    await _db.insertCustomCategory(newCat);
    _titleCtrl.clear();
    FocusScope.of(context).unfocus();
    _loadCategories();
  }

  void _deleteCategory(String id) async {
    await _db.deleteCustomCategory(id);
    _loadCategories();
  }

  void _pickColor() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        alignment: Alignment.topCenter,
        backgroundColor: AnalysisColors.layer2,
        title: Text('Pick a color', style: TextStyle(color: AnalysisColors.textPrimary)),
        content: SingleChildScrollView(
          child: BlockPicker(
            pickerColor: _selectedColor,
            onColorChanged: (color) => setState(() => _selectedColor = color),
          ),
        ),
        actions: [
          TextButton(
            child: Text('Done', style: TextStyle(color: AnalysisColors.accentPrimary)),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }

  void _pickIcon() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        alignment: Alignment.topCenter,
        backgroundColor: AnalysisColors.layer2,
        title: Text('Pick an icon', style: TextStyle(color: AnalysisColors.textPrimary)),
        content: Container(
          width: double.maxFinite,
          child: GridView.builder(
            shrinkWrap: true,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 5,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
            ),
            itemCount: _availableIcons.length,
            itemBuilder: (context, index) {
              final icon = _availableIcons[index];
              return InkWell(
                onTap: () {
                  setState(() => _selectedIcon = icon);
                  Navigator.pop(context);
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: _selectedIcon == icon ? AnalysisColors.accentPrimary.withOpacity(0.2) : AnalysisColors.layer1,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: _selectedIcon == icon ? AnalysisColors.accentPrimary : Colors.transparent),
                  ),
                  child: Icon(icon, color: _selectedIcon == icon ? AnalysisColors.accentPrimary : AnalysisColors.textSecondary),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AnalysisColors.layer0,
      appBar: AppBar(
        title: Text('Custom Categories', style: TextStyle(color: AnalysisColors.textPrimary)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: AnalysisColors.textPrimary),
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator(color: AnalysisColors.accentPrimary))
          : Column(
              children: [
                _buildCreator(),
                Expanded(child: _buildList()),
              ],
            ),
    );
  }

  Widget _buildCreator() {
    return Container(
      padding: EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AnalysisColors.layer1,
        border: Border(bottom: BorderSide(color: AnalysisColors.layer3)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: _pickIcon,
                child: Container(
                  height: 56,
                  width: 56,
                  decoration: BoxDecoration(
                    color: AnalysisColors.layer2,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AnalysisColors.divider),
                  ),
                  child: Icon(_selectedIcon, color: _selectedColor),
                ),
              ),
              SizedBox(width: 16),
              Expanded(
                child: TextField(
                  controller: _titleCtrl,
                  style: TextStyle(color: AnalysisColors.textPrimary),
                  decoration: InputDecoration(
                    hintText: 'Category Name',
                    hintStyle: TextStyle(color: AnalysisColors.textTertiary),
                    filled: true,
                    fillColor: AnalysisColors.layer2,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                  ),
                ),
              ),
              SizedBox(width: 16),
              GestureDetector(
                onTap: _pickColor,
                child: Container(
                  height: 56,
                  width: 56,
                  decoration: BoxDecoration(
                    color: _selectedColor,
                    shape: BoxShape.circle,
                    border: Border.all(color: AnalysisColors.layer3, width: 2),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 24),
          PremiumButton(
            onTap: _saveCategory,
            label: 'Create Category',
            icon: Icons.add_circle_outline_rounded,
          ),
        ],
      ),
    );
  }

  Widget _buildList() {
    if (_customCats.isEmpty) {
      return Center(
        child: Text('No custom categories yet.', style: TextStyle(color: AnalysisColors.textSecondary)),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      itemCount: _customCats.length,
      itemBuilder: (context, index) {
        final cat = _customCats[index];
        // We'll need to fetch the ID for deletion. For now, since CategoryConstants doesn't store IDs,
        // we'll rebuild this mapping or just match by name (since they are custom).
        // A better approach would be mapping custom categories with IDs. 
        // For this UI, we'll temporarily hide delete if ID isn't easily accessible, or use a workaround.
        return Padding(
          padding: const EdgeInsets.only(bottom: 12.0),
          child: GlassCard(
            borderRadius: 12,
            gradient: LinearGradient(
              colors: [AnalysisColors.layer2, AnalysisColors.layer3],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            child: ListTile(
              leading: Icon(cat.icon, color: cat.color),
              title: Text(cat.name, style: TextStyle(color: AnalysisColors.textPrimary)),
              trailing: Text('Custom', style: TextStyle(color: AnalysisColors.textTertiary, fontSize: 12)),
            ),
          ),
        );
      },
    );
  }
}
