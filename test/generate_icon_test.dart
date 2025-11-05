import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Generate app icon', (WidgetTester tester) async {
    // Set the test surface size to 1024x1024
    await tester.binding.setSurfaceSize(const Size(1024, 1024));

    // Create the full icon widget
    final fullIconWidget = RepaintBoundary(
      child: Container(
        width: 1024,
        height: 1024,
        color: const Color(0xFF0D0D0D), // Black background
        child: Center(
          child: Container(
            width: 800,
            height: 800,
            padding: const EdgeInsets.all(100),
            decoration: BoxDecoration(
              color: const Color(0xFFFC4C02).withOpacity(0.1),
              shape: BoxShape.circle,
              border: Border.all(
                color: const Color(0xFFFC4C02),
                width: 12,
              ),
            ),
            child: const FittedBox(
              child: Icon(
                Icons.directions_run,
                color: Color(0xFFFC4C02),
                size: 400,
              ),
            ),
          ),
        ),
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: fullIconWidget,
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Capture the widget as image
    final RenderRepaintBoundary boundary = tester.firstRenderObject(
      find.byType(RepaintBoundary),
    ) as RenderRepaintBoundary;

    final ui.Image image = await boundary.toImage(pixelRatio: 1.0);
    final ByteData? byteData = await image.toByteData(
      format: ui.ImageByteFormat.png,
    );

    final File file = File('assets/icon.png');
    await file.writeAsBytes(byteData!.buffer.asUint8List());
    print('✓ Generated: assets/icon.png');

    // Now create foreground icon
    final foregroundWidget = RepaintBoundary(
      child: Container(
        width: 1024,
        height: 1024,
        color: Colors.transparent,
        child: const Center(
          child: Icon(
            Icons.directions_run,
            color: Color(0xFFFC4C02),
            size: 600, // 60% of 1024 to fit in safe zone
          ),
        ),
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          backgroundColor: Colors.transparent,
          body: foregroundWidget,
        ),
      ),
    );

    await tester.pumpAndSettle();

    final RenderRepaintBoundary foregroundBoundary = tester.firstRenderObject(
      find.byType(RepaintBoundary),
    ) as RenderRepaintBoundary;

    final ui.Image foregroundImage = await foregroundBoundary.toImage(pixelRatio: 1.0);
    final ByteData? foregroundByteData = await foregroundImage.toByteData(
      format: ui.ImageByteFormat.png,
    );

    final File foregroundFile = File('assets/icon_foreground.png');
    await foregroundFile.writeAsBytes(foregroundByteData!.buffer.asUint8List());
    print('✓ Generated: assets/icon_foreground.png');

    print('\n✓ Icons generated successfully using Flutter rendering!');
  });
}
