import 'package:flutter_test/flutter_test.dart';
import 'package:abacus_pro/app.dart';

void main() {
  testWidgets('App loads successfully', (WidgetTester tester) async {
    await tester.pumpWidget(const AbacusProApp());
    expect(find.byType(AbacusProApp), findsOneWidget);
  });
}
