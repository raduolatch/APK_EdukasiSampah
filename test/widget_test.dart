// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:aplikasi_edukasisampah/app.dart';
import 'package:aplikasi_edukasisampah/models/bin_type.dart';
import 'package:aplikasi_edukasisampah/widgets/bin_tile.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('start screen opens a new game', (WidgetTester tester) async {
    await tester.pumpWidget(const PilahSampahApp());
    await tester.pumpAndSettle();

    expect(find.text('Pilah Sampah'), findsOneWidget);
    await tester.tap(find.text('Mulai bermain'));
    await tester.pumpAndSettle();

    expect(find.text('Sampah 1 dari 10'), findsOneWidget);
    expect(find.text('Pilih tong yang sesuai'), findsOneWidget);
    expect(find.text('Tanya EcoBot'), findsOneWidget);

    await tester.tap(find.byTooltip('Kembali ke menu awal'));
    await tester.pumpAndSettle();
    expect(find.text('Mulai bermain'), findsOneWidget);
  });

  testWidgets('correct recyclable bin status fits inside its tile', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 168,
              height: 118,
              child: BinTile(
                type: BinType.recyclable,
                isCorrect: true,
                onTap: () {},
                onDrop: (_) {},
              ),
            ),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
  });
}
