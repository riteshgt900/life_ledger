import 'package:flutter_test/flutter_test.dart';
import 'package:life_ledger/core/enums/app_enums.dart';
import 'package:life_ledger/core/utils/formatting_utils.dart';

void main() {
  group('Math Integrity: The Accountant', () {
    
    test('Savings Rate Accuracy', () {
      const income = 100000.0;
      const expense = 65000.0;
      const expectedSavings = 35000.0;
      const expectedRate = 0.35;

      final actualSavings = income - expense;
      final actualRate = actualSavings / income;

      expect(actualSavings, expectedSavings);
      expect(actualRate, closeTo(expectedRate, 0.001));
    });

    test('Over-Budget Constraint', () {
      const income = 50000.0;
      const expense = 60000.0;
      final rate = (income - expense) / income;
      
      // We expect negative savings rate in over-spend scenarios
      expect(rate, lessThan(0));
      
      // Progress UI should clamp to 1.0 (100%)
      final budgetProgress = (expense / income).clamp(0.0, 1.0);
      expect(budgetProgress, 1.0);
    });

    test('Leap Year Frequency Logic', () {
      // Logic check for Feb 2024 (Leap Year)
      final febVal = DateTime(2024, 2, 28);
      final nextDay = febVal.add(const Duration(days: 1));
      
      expect(nextDay.month, 2);
      expect(nextDay.day, 29);
      
      final march1 = nextDay.add(const Duration(days: 1));
      expect(march1.month, 3);
      expect(march1.day, 1);
    });

    test('Large Number Formatting (Lakh/K conversion)', () {
      double amount = 150000;
      String formatted;
      
      if (amount >= 100000) {
        formatted = '${(amount / 100000).toStringAsFixed(1)}L';
      } else {
        formatted = '${(amount / 1000).toStringAsFixed(1)}K';
      }
      
      expect(formatted, '1.5L');
    });

    group('Large Currency Formatting (AppFormat)', () {
      test('Lakh threshold: 1,50,000 -> ₹1.5L', () {
        expect(AppFormat.smartCurrency(150000), '₹1.5L');
      });

      test('Crore threshold: 1,20,00,000 -> ₹1.2Cr', () {
        expect(AppFormat.smartCurrency(12000000), '₹1.2Cr');
      });

      test('Extreme Billion/KCr threshold: 9,99,99,99,999 -> ₹100Cr', () {
        // Based on logic: 1,00,00,00,000 is 100Cr
        expect(AppFormat.smartCurrency(999999999), '₹100Cr');
      });

      test('Ten Billion -> ₹1KCr', () {
        expect(AppFormat.smartCurrency(10000000000), '₹1KCr');
      });

      test('Negative Billion -> -₹1KCr', () {
        expect(AppFormat.smartCurrency(-10000000000), '-₹1KCr');
      });
    });
  });
}
