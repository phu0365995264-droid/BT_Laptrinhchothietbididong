// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:lab2_form_nav/main.dart';

void main() {
  testWidgets('Lab 2 app smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const Lab2App());

    // Verify that the AppBar displays the student name.
    expect(find.text('Trần Minh Phú'), findsOneWidget);

    // Verify that the home tab content is shown initially.
    expect(find.text('Trang chủ'), findsOneWidget);
    expect(find.text('Tìm kiếm'), findsNothing);

    // Tap the 'Tìm kiếm' tab and trigger a frame.
    await tester.tap(find.text('Tìm kiếm'));
    await tester.pump();

    // Verify that the tab switched to 'Tìm kiếm'.
    expect(find.text('Trang chủ'), findsNothing);
    expect(find.text('Tìm kiếm'), findsOneWidget);
  });
}