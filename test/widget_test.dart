import 'package:flutter_test/flutter_test.dart';
import 'package:store_project/main.dart';

void main() {
  testWidgets('App loads successfully', (WidgetTester tester) async {

    await tester.pumpWidget(const MyApp());

    expect(find.byType(MyApp), findsOneWidget);

  });
}