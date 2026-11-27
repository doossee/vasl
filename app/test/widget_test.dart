import 'package:flutter_test/flutter_test.dart';
import 'package:vasl/app.dart';

void main() {
  testWidgets('app starts', (tester) async {
    await tester.pumpWidget(const VaslApp());

    expect(find.text('vasl'), findsOneWidget);
  });
}
