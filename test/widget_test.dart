
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/main.dart';

void main() {
  testWidgets('LaundryKu berhasil dibuka', (WidgetTester tester) async {
    await tester.pumpWidget(const LaundryKuApp());

    expect(find.text('LaundryKu'), findsOneWidget);
  });
}