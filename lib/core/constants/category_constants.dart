import 'package:life_ledger/core/theme/color_tokens.dart';
import 'package:flutter/material.dart';
import '../theme/color_tokens.dart';

/// Default category definitions with hierarchical structure
class CategoryConstants {
  static List<CategoryDef> _customCategories = [];

  static Future<void> loadCustomCategories(List<Map<String, dynamic>> data) async {
    _customCategories = data.map((e) {
      final colorHex = e['color_hex'] as String;
      final color = Color(int.parse(colorHex.replaceAll('#', '0xFF')));
      return CategoryDef(
        e['title'] as String,
        null, // Custom categories are root level by default in this implementation
        IconData(e['icon_code'] as int, fontFamily: 'MaterialIcons'),
        color,
      );
    }).toList();
  }

  static List<CategoryDef> get defaultCategories => [
    // Finance
    CategoryDef('Finance', null, Icons.account_balance, AnalysisColors.catFinance),
    CategoryDef('Income', 'Finance', Icons.trending_up, AnalysisColors.income),
    CategoryDef('Salary', 'Finance > Income', Icons.payments, AnalysisColors.income),
    CategoryDef('Family', 'Finance > Income', Icons.family_restroom, AnalysisColors.income),
    CategoryDef('Freelance', 'Finance > Income', Icons.work, AnalysisColors.income),
    CategoryDef('Loan', 'Finance', Icons.account_balance_wallet, AnalysisColors.accentTertiary),
    CategoryDef('Home Loan', 'Finance > Loan', Icons.home, AnalysisColors.accentTertiary),
    CategoryDef('Insurance Loan', 'Finance > Loan', Icons.security, AnalysisColors.accentTertiary),
    CategoryDef('Investment', 'Finance', Icons.savings, AnalysisColors.catFinance),
    CategoryDef('Fixed Deposit', 'Finance > Investment', Icons.lock_clock, AnalysisColors.catFinance),
    CategoryDef('Transfer', 'Finance', Icons.swap_horiz, AnalysisColors.neutral),
    CategoryDef('Self Transfer', 'Finance > Transfer', Icons.swap_horiz, AnalysisColors.neutral),
    CategoryDef('Tax', 'Finance', Icons.receipt_long, AnalysisColors.expense),
    CategoryDef('GST', 'Finance > Tax', Icons.receipt_long, AnalysisColors.expense),

    // Food
    CategoryDef('Food', null, Icons.restaurant, AnalysisColors.catFood),
    CategoryDef('Snacks', 'Food', Icons.fastfood, AnalysisColors.catFood),
    CategoryDef('Street Food', 'Food', Icons.store, AnalysisColors.catFood),
    CategoryDef('Beverages', 'Food', Icons.local_cafe, AnalysisColors.catFood),
    CategoryDef('Desserts', 'Food', Icons.icecream, AnalysisColors.catFood),
    CategoryDef('Delivery', 'Food', Icons.delivery_dining, AnalysisColors.catFood),
    CategoryDef('Grocery', 'Food', Icons.shopping_basket, AnalysisColors.catFood),
    CategoryDef('Restaurant', 'Food', Icons.restaurant_menu, AnalysisColors.catFood),
    CategoryDef('Dairy', 'Food', Icons.egg, AnalysisColors.catFood),

    // Transport
    CategoryDef('Transport', null, Icons.directions_bus, AnalysisColors.catTransport),
    CategoryDef('Bus', 'Transport', Icons.directions_bus, AnalysisColors.catTransport),
    CategoryDef('Rickshaw', 'Transport', Icons.electric_rickshaw, AnalysisColors.catTransport),
    CategoryDef('Train', 'Transport', Icons.train, AnalysisColors.catTransport),
    CategoryDef('Railway Wallet', 'Transport > Train', Icons.account_balance_wallet, AnalysisColors.catTransport),

    // Vehicle
    CategoryDef('Vehicle', null, Icons.two_wheeler, AnalysisColors.catVehicle),
    CategoryDef('Fuel', 'Vehicle', Icons.local_gas_station, AnalysisColors.catVehicle),
    CategoryDef('Maintenance', 'Vehicle', Icons.build, AnalysisColors.catVehicle),
    CategoryDef('Accessories', 'Vehicle', Icons.add_circle, AnalysisColors.catVehicle),
    CategoryDef('Documents', 'Vehicle', Icons.description, AnalysisColors.catVehicle),
    CategoryDef('PUC', 'Vehicle > Documents', Icons.description, AnalysisColors.catVehicle),

    // Shopping
    CategoryDef('Shopping', null, Icons.shopping_bag, AnalysisColors.catShopping),
    CategoryDef('Clothing', 'Shopping', Icons.checkroom, AnalysisColors.catShopping),
    CategoryDef('Electronics', 'Shopping', Icons.devices, AnalysisColors.catShopping),
    CategoryDef('Sports', 'Shopping', Icons.sports_cricket, AnalysisColors.catShopping),
    CategoryDef('General', 'Shopping', Icons.shopping_cart, AnalysisColors.catShopping),

    // Household
    CategoryDef('Household', null, Icons.house, AnalysisColors.catHousehold),
    CategoryDef('Gas Cylinder', 'Household', Icons.local_fire_department, AnalysisColors.catHousehold),
    CategoryDef('Appliances', 'Household', Icons.kitchen, AnalysisColors.catHousehold),
    CategoryDef('Cleaning', 'Household', Icons.cleaning_services, AnalysisColors.catHousehold),

    // Entertainment
    CategoryDef('Entertainment', null, Icons.movie, AnalysisColors.catEntertainment),
    CategoryDef('Movies', 'Entertainment', Icons.movie_filter, AnalysisColors.catEntertainment),
    CategoryDef('Games', 'Entertainment', Icons.sports_esports, AnalysisColors.catEntertainment),

    // Personal Care
    CategoryDef('Personal Care', null, Icons.face, AnalysisColors.catPersonal),
    CategoryDef('Grooming', 'Personal Care', Icons.content_cut, AnalysisColors.catPersonal),
    CategoryDef('Cosmetics', 'Personal Care', Icons.brush, AnalysisColors.catPersonal),

    // Bills & Recharge
    CategoryDef('Bills & Recharge', null, Icons.receipt, AnalysisColors.catUtilities),
    CategoryDef('Mobile Recharge', 'Bills & Recharge', Icons.phone_android, AnalysisColors.catUtilities),
    CategoryDef('Internet Bill', 'Bills & Recharge', Icons.wifi, AnalysisColors.catUtilities),

    // Travel
    CategoryDef('Travel', null, Icons.flight, AnalysisColors.catTravel),
    CategoryDef('Trip', 'Travel', Icons.luggage, AnalysisColors.catTravel),

    // Religious
    CategoryDef('Religious', null, Icons.temple_hindu, Color(0xFFE17055)),
    CategoryDef('Prasad', 'Religious', Icons.volunteer_activism, Color(0xFFE17055)),
    CategoryDef('Donation', 'Religious', Icons.favorite, Color(0xFFE17055)),
  ];

  /// Get all root (top-level) categories
  static List<CategoryDef> get rootCategories {
    final defaults = defaultCategories.where((c) => c.parentPath == null).toList();
    return [...defaults, ..._customCategories];
  }

  /// Get children of a category path
  static List<CategoryDef> getChildren(String parentPath) =>
      defaultCategories.where((c) => c.parentPath == parentPath).toList();

  /// Get full path for a category
  static String getFullPath(CategoryDef cat) {
    if (cat.parentPath == null) return cat.name;
    return '${cat.parentPath} > ${cat.name}';
  }

  /// Helper to get a flat list of all categories for dropdowns
  static List<Map<String, dynamic>> get categories {
    final List<Map<String, dynamic>> flatCats = [];
    
    for (var root in rootCategories) {
      flatCats.add({'title': root.name, 'icon': root.icon, 'color': root.color});
      
      final children = getChildren(root.name);
      for (var child in children) {
        flatCats.add({'title': child.fullPath, 'icon': child.icon, 'color': child.color});
      }
    }
    
    return flatCats;
  }
}

class CategoryDef {
  final String name;
  final String? parentPath;
  final IconData icon;
  final Color color;

  const CategoryDef(this.name, this.parentPath, this.icon, this.color);

  String get fullPath {
    if (parentPath == null) return name;
    return '$parentPath > $name';
  }
}
