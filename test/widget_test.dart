import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:terra_crypt_email/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const TerraCryptEmailApp());
    expect(find.byType(MaterialApp), findsOneWidget);
  });
} 