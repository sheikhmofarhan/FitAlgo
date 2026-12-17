import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:fitalgo/main.dart';
import 'package:fitalgo/services/theme_service.dart';

void main() {
  testWidgets('MyApp smoke test builds MaterialApp', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => ThemeService(),
        child: const MyApp(home: Scaffold()),
      ),
    );

    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
