import 'package:flutter/material.dart';

/// Default category definitions with hierarchical structure
class CategoryConstants {
  static const List<CategoryDef> defaultCategories = [
    // Finance
    CategoryDef('Finance', null, Icons.account_balance, Color(0xFF6C5CE7)),
    CategoryDef('Income', 'Finance', Icons.trending_up, Color(0xFF00B894)),
    CategoryDef('Salary', 'Finance > Income', Icons.payments, Color(0xFF00B894)),
    CategoryDef('Family', 'Finance > Income', Icons.family_restroom, Color(0xFF00B894)),
    CategoryDef('Freelance', 'Finance > Income', Icons.work, Color(0xFF00B894)),
    CategoryDef('Loan', 'Finance', Icons.account_balance_wallet, Color(0xFFE17055)),
    CategoryDef('Home Loan', 'Finance > Loan', Icons.home, Color(0xFFE17055)),
    CategoryDef('Insurance Loan', 'Finance > Loan', Icons.security, Color(0xFFE17055)),
    CategoryDef('Investment', 'Finance', Icons.savings, Color(0xFF0984E3)),
    CategoryDef('Fixed Deposit', 'Finance > Investment', Icons.lock_clock, Color(0xFF0984E3)),
    CategoryDef('Transfer', 'Finance', Icons.swap_horiz, Color(0xFF636E72)),
    CategoryDef('Self Transfer', 'Finance > Transfer', Icons.swap_horiz, Color(0xFF636E72)),
    CategoryDef('Tax', 'Finance', Icons.receipt_long, Color(0xFFD63031)),
    CategoryDef('GST', 'Finance > Tax', Icons.receipt_long, Color(0xFFD63031)),

    // Food
    CategoryDef('Food', null, Icons.restaurant, Color(0xFFFF7675)),
    CategoryDef('Snacks', 'Food', Icons.fastfood, Color(0xFFFF7675)),
    CategoryDef('Street Food', 'Food', Icons.store, Color(0xFFFF7675)),
    CategoryDef('Beverages', 'Food', Icons.local_cafe, Color(0xFFFF7675)),
    CategoryDef('Desserts', 'Food', Icons.icecream, Color(0xFFFF7675)),
    CategoryDef('Delivery', 'Food', Icons.delivery_dining, Color(0xFFFF7675)),
    CategoryDef('Grocery', 'Food', Icons.shopping_basket, Color(0xFFFF7675)),
    CategoryDef('Restaurant', 'Food', Icons.restaurant_menu, Color(0xFFFF7675)),
    CategoryDef('Dairy', 'Food', Icons.egg, Color(0xFFFF7675)),

    // Transport
    CategoryDef('Transport', null, Icons.directions_bus, Color(0xFFFDAA5E)),
    CategoryDef('Bus', 'Transport', Icons.directions_bus, Color(0xFFFDAA5E)),
    CategoryDef('Rickshaw', 'Transport', Icons.electric_rickshaw, Color(0xFFFDAA5E)),
    CategoryDef('Train', 'Transport', Icons.train, Color(0xFFFDAA5E)),
    CategoryDef('Railway Wallet', 'Transport > Train', Icons.account_balance_wallet, Color(0xFFFDAA5E)),

    // Vehicle
    CategoryDef('Vehicle', null, Icons.two_wheeler, Color(0xFF00CEC9)),
    CategoryDef('Fuel', 'Vehicle', Icons.local_gas_station, Color(0xFF00CEC9)),
    CategoryDef('Maintenance', 'Vehicle', Icons.build, Color(0xFF00CEC9)),
    CategoryDef('Accessories', 'Vehicle', Icons.add_circle, Color(0xFF00CEC9)),
    CategoryDef('Documents', 'Vehicle', Icons.description, Color(0xFF00CEC9)),
    CategoryDef('PUC', 'Vehicle > Documents', Icons.description, Color(0xFF00CEC9)),

    // Shopping
    CategoryDef('Shopping', null, Icons.shopping_bag, Color(0xFFA29BFE)),
    CategoryDef('Clothing', 'Shopping', Icons.checkroom, Color(0xFFA29BFE)),
    CategoryDef('Electronics', 'Shopping', Icons.devices, Color(0xFFA29BFE)),
    CategoryDef('Sports', 'Shopping', Icons.sports_cricket, Color(0xFFA29BFE)),
    CategoryDef('General', 'Shopping', Icons.shopping_cart, Color(0xFFA29BFE)),

    // Household
    CategoryDef('Household', null, Icons.house, Color(0xFF74B9FF)),
    CategoryDef('Gas Cylinder', 'Household', Icons.local_fire_department, Color(0xFF74B9FF)),
    CategoryDef('Appliances', 'Household', Icons.kitchen, Color(0xFF74B9FF)),
    CategoryDef('Cleaning', 'Household', Icons.cleaning_services, Color(0xFF74B9FF)),

    // Personal Care
    CategoryDef('Personal Care', null, Icons.face, Color(0xFFFD79A8)),
    CategoryDef('Grooming', 'Personal Care', Icons.content_cut, Color(0xFFFD79A8)),

    // Bills & Recharge
    CategoryDef('Bills & Recharge', null, Icons.receipt, Color(0xFF636E72)),
    CategoryDef('Mobile Recharge', 'Bills & Recharge', Icons.phone_android, Color(0xFF636E72)),

    // Travel
    CategoryDef('Travel', null, Icons.flight, Color(0xFF0984E3)),
    CategoryDef('Trip', 'Travel', Icons.luggage, Color(0xFF0984E3)),

    // Religious
    CategoryDef('Religious', null, Icons.temple_hindu, Color(0xFFE17055)),
    CategoryDef('Prasad', 'Religious', Icons.volunteer_activism, Color(0xFFE17055)),
    CategoryDef('Donation', 'Religious', Icons.favorite, Color(0xFFE17055)),
  ];

  /// Get all root (top-level) categories
  static List<CategoryDef> get rootCategories =>
      defaultCategories.where((c) => c.parentPath == null).toList();

  /// Get children of a category path
  static List<CategoryDef> getChildren(String parentPath) =>
      defaultCategories.where((c) => c.parentPath == parentPath).toList();

  /// Get full path for a category
  static String getFullPath(CategoryDef cat) {
    if (cat.parentPath == null) return cat.name;
    return '${cat.parentPath} > ${cat.name}';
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
