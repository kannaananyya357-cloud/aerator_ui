import 'package:flutter_test/flutter_test.dart';
import 'package:aerator_ui/main.dart';

void main() {
  testWidgets('SmartSynergiesApp smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const SmartSynergiesApp());
    expect(find.byType(SmartSynergiesApp), findsOneWidget);
  });
}
