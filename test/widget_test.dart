import 'package:flutter_test/flutter_test.dart';
import 'package:bazaar_flow/main.dart';

void main() {
  testWidgets('App launches with SplashScreen smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    expect(find.text('Nyxora Marketing'), findsOneWidget);
    expect(find.text('Your next big deal starts here.'), findsOneWidget);
  });
}
