import 'package:flutter_test/flutter_test.dart';

import 'package:shelfcheck/main.dart';

void main() {
  testWidgets('Početni ekran prikazuje izbor uloge', (tester) async {
    await tester.pumpWidget(const ShelfCheckApp());
    expect(find.text('ShelfCheck'), findsOneWidget);
    expect(find.text('Nastavi kao član'), findsOneWidget);
    expect(find.text('Nastavi kao bibliotekar'), findsOneWidget);
  });

  testWidgets('Član otvara katalog', (tester) async {
    await tester.pumpWidget(const ShelfCheckApp());
    await tester.tap(find.text('Nastavi kao član'));
    await tester.pumpAndSettle();
    expect(find.text('Katalog'), findsWidgets);
  });
}
