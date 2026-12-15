import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smarttask/screens/about_page.dart';

void main() {
  testWidgets('About page renders correctly', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: AboutPage(),
        ),
      ),
    );

    expect(
      find.text('Multi-Platform Checklist'),
      findsOneWidget,
    );

    expect(find.text('Android APK'), findsOneWidget);
    expect(find.text('Flutter Web'), findsOneWidget);
  });
}
