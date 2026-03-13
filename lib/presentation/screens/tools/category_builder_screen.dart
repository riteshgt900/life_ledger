import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'package:provider/provider.dart';
import '../../../../infrastructure/database/app_database.dart';
import '../../../../core/constants/category_constants.dart';
import '../../../../core/theme/color_tokens.dart';
import '../../../../core/components/glass_card.dart';
import '../../../../core/components/premium_button.dart';
import '../../../../core/utils/app_state.dart';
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
  List<Map<String, dynamic>> _allCustomCatsRaw = [];
  bool _isLoading = true;
  String? _selectedParentPath;

  final List<IconData> _availableIcons = [
    Icons.category_rounded, Icons.shopping_bag_rounded, Icons.fastfood_rounded,
    Icons.directions_car_rounded, Icons.flight_rounded, Icons.home_rounded,
    Icons.medical_services_rounded, Icons.sports_esports_rounded, Icons.pets_rounded,
    Icons.school_rounded, Icons.brush_rounded, Icons.fitness_center_rounded,
    Icons.stroller_rounded, Icons.weekend_rounded, Icons.headset_rounded,
    Icons.restaurant_rounded, Icons.local_hospital_rounded, Icons.fitness_center_rounded,
    Icons.spa_rounded, Icons.wallet_rounded, Icons.star_rounded,
    Icons.work_rounded, Icons.laptop_rounded, Icons.phone_rounded,
  ];

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    final data = await _db.getCustomCategories();
    await CategoryConstants.loadCustomCategories(data);
    if (!mounted) return;
    setState(() {
      _allCustomCatsRaw = data;
      _isLoading = false;
    });
  }

  List<CategoryDef> get _parentChoices {
    // All default root categories + custom root categories (no parent)
    final defaults = CategoryConstants.defaultCategories.where((c) => c.parentPath == null).toList();
    final customRoots = _allCustomCatsRaw
        .where((d) => d['parent_path'] == null)
        .map((d) {
          final colorHex = d['color_hex'] as String;
          final color = Color(int.parse(colorHex.replaceAll('#', '0xFF')));
          return CategoryDef(
            d['title'] as String, null,
            IconData(d['icon_code'] as int, fontFamily: 'MaterialIcons'), color,
          );
        })
        .toList();
    return [...defaults, ...customRoots];
  }

  void _saveCategory() async {
    if (_titleCtrl.text.trim().isEmpty) return;
    final colorInt = _selectedColor.toARGB32();
    final colorHex = '#${colorInt.toRadixString(16).padLeft(8, '0').substring(2)}';
    final newCat = {
      'id': const Uuid().v4(),
      'title': _titleCtrl.text.trim(),
      'icon_code': _selectedIcon.codePoint,
      'color_hex': colorHex,
      'created_at': DateTime.now().millisecondsSinceEpoch,
      'parent_path': _selectedParentPath,
    };
    await _db.insertCustomCategory(newCat);
    _titleCtrl.clear();
    setState(() => _selectedParentPath = null);
    FocusScope.of(context).unfocus();
    if (!mounted) return;
    await Provider.of<AppState>(context, listen: false).loadCustomCategories();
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
        content: SizedBox(
          width: double.maxFinite,
          child: GridView.builder(
            shrinkWrap: true,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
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
                    color: _selectedIcon == icon
                        ? AnalysisColors.accentPrimary.withValues(alpha: 0.2)
                        : AnalysisColors.layer1,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: _selectedIcon == icon
                          ? AnalysisColors.accentPrimary
                          : Colors.transparent,
                    ),
                  ),
                  child: Icon(icon,
                    color: _selectedIcon == icon
                        ? AnalysisColors.accentPrimary
                        : AnalysisColors.textSecondary),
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
    final parents = _parentChoices;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AnalysisColors.layer1,
        border: Border(bottom: BorderSide(color: AnalysisColors.layer3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: _pickIcon,
                child: Container(
                  height: 52, width: 52,
                  decoration: BoxDecoration(
                    color: AnalysisColors.layer2,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AnalysisColors.divider),
                  ),
                  child: Icon(_selectedIcon, color: _selectedColor),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _titleCtrl,
                  style: TextStyle(color: AnalysisColors.textPrimary),
                  decoration: InputDecoration(
                    hintText: 'Category Name',
                    hintStyle: TextStyle(color: AnalysisColors.textTertiary),
                    filled: true,
                    fillColor: AnalysisColors.layer2,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              GestureDetector(
                onTap: _pickColor,
                child: Container(
                  height: 52, width: 52,
                  decoration: BoxDecoration(
                    color: _selectedColor,
                    shape: BoxShape.circle,
                    border: Border.all(color: AnalysisColors.layer3, width: 2),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Parent Category Dropdown
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            decoration: BoxDecoration(
              color: AnalysisColors.layer2,
              borderRadius: BorderRadius.circular(12),
            ),
            child: DropdownButton<String?>(
              value: _selectedParentPath,
              dropdownColor: AnalysisColors.layer2,
              isExpanded: true,
              underline: const SizedBox(),
              hint: Text('Root Category (no parent)', style: TextStyle(color: AnalysisColors.textTertiary, fontSize: 13)),
              style: TextStyle(color: AnalysisColors.textPrimary, fontSize: 13),
              items: [
                DropdownMenuItem<String?>(
                  value: null,
                  child: Text('🏠 Root Category (no parent)', style: TextStyle(color: AnalysisColors.textSecondary)),
                ),
                ...parents.map((cat) => DropdownMenuItem<String?>(
                  value: cat.fullPath,
                  child: Row(children: [
                    Icon(cat.icon, size: 16, color: cat.color),
                    const SizedBox(width: 8),
                    Text(cat.fullPath, style: TextStyle(color: AnalysisColors.textPrimary)),
                  ]),
                )),
              ],
              onChanged: (val) => setState(() => _selectedParentPath = val),
            ),
          ),
          const SizedBox(height: 16),

          PremiumButton(
            onTap: _saveCategory,
            label: _selectedParentPath == null ? 'Create Root Category' : 'Create Subcategory',
            icon: Icons.add_circle_outline_rounded,
          ),
        ],
      ),
    );
  }

  Widget _buildList() {
    if (_allCustomCatsRaw.isEmpty) {
      return Center(
        child: Text('No custom categories yet.', style: TextStyle(color: AnalysisColors.textSecondary)),
      );
    }

    // Group: roots first, then subcategories under them
    final roots = _allCustomCatsRaw.where((d) => d['parent_path'] == null).toList();
    final subs = _allCustomCatsRaw.where((d) => d['parent_path'] != null).toList();

    final items = <Map<String, dynamic>>[];
    for (final r in roots) {
      items.add({...r, '_indent': 0});
      final children = subs.where((s) => s['parent_path'] == r['title']).toList();
      for (final c in children) {
        items.add({...c, '_indent': 1});
      }
    }
    // any subcategories whose parent isn't custom (parented to default cats)
    final orphaned = subs.where((s) => !roots.any((r) => r['title'] == s['parent_path'])).toList();
    for (final o in orphaned) {
      items.add({...o, '_indent': 1});
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        final indent = item['_indent'] as int;
        final colorHex = item['color_hex'] as String;
        final color = Color(int.parse(colorHex.replaceAll('#', '0xFF')));
        final icon = IconData(item['icon_code'] as int, fontFamily: 'MaterialIcons');
        final parentPath = item['parent_path'] as String?;

        return Padding(
          padding: EdgeInsets.only(bottom: 8, left: indent * 20.0),
          child: GlassCard(
            borderRadius: 12,
            gradient: LinearGradient(
              colors: [AnalysisColors.layer2, AnalysisColors.layer3],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            child: ListTile(
              leading: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              title: Text(item['title'] as String,
                  style: TextStyle(color: AnalysisColors.textPrimary, fontSize: 14)),
              subtitle: parentPath != null
                  ? Text('Sub of: $parentPath',
                      style: TextStyle(color: AnalysisColors.textTertiary, fontSize: 11))
                  : null,
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: parentPath == null
                          ? AnalysisColors.accentPrimary.withValues(alpha: 0.1)
                          : AnalysisColors.accentPurple.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      parentPath == null ? 'Root' : 'Sub',
                      style: TextStyle(
                        color: parentPath == null ? AnalysisColors.accentPrimary : AnalysisColors.accentPurple,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: Icon(Icons.delete_outline_rounded, color: AnalysisColors.expense, size: 18),
                    onPressed: () => _deleteCategory(item['id'] as String),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
