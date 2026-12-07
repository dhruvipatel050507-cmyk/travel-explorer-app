import 'package:flutter_test/flutter_test.dart';
import 'package:travel_explorer_app/main.dart';

void main() {
  testWidgets(
    'Travel Explorer app starts',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const TravelExplorerApp(),
      );

      await tester.pump();

      expect(
        find.byType(TravelExplorerApp),
        findsOneWidget,
      );
    },
  );
}