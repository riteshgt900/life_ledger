import 'package:flutter_test/flutter_test.dart';
import 'package:life_ledger/main.dart';

void main() {
  testWidgets('App starts and shows Life Ledger title', (WidgetTester tester) async {
    // Build our app and trigger a frame
    await tester.pumpWidget(const LifeLedgerApp());
    await tester.pumpAndSettle();

    // Verify that the app title appears
    expect(find.text('Life Ledger'), findsOneWidget);
  });
}
