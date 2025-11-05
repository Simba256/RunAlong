import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

/// This script renders the app icon using Flutter's rendering engine
/// to create a pixel-perfect icon matching the home screen design
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Create the full icon (1024x1024) with circle and runner
  await createFullIcon();

  // Create the foreground for adaptive icons
  await createForegroundIcon();

  print('✓ Icons generated successfully using Flutter rendering!');
  exit(0);
}

Future<void> createFullIcon() async {
  const size = 1024.0;

  final widget = Container(
    width: size,
    height: size,
    color: const Color(0xFF0D0D0D), // Black background
    child: Center(
      child: Container(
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
  );

  await _captureWidget(widget, 'assets/icon.png', size.toInt());
}

Future<void> createForegroundIcon() async {
  const size = 1024.0;

  final widget = Container(
    width: size,
    height: size,
    color: Colors.transparent,
    child: Center(
      child: Icon(
        Icons.directions_run,
        color: const Color(0xFFFC4C02),
        size: size * 0.6, // 60% of the size to fit in safe zone
      ),
    ),
  );

  await _captureWidget(widget, 'assets/icon_foreground.png', size.toInt());
}

Future<void> _captureWidget(Widget widget, String filePath, int size) async {
  final RenderRepaintBoundary repaintBoundary = RenderRepaintBoundary();

  final PipelineOwner pipelineOwner = PipelineOwner();
  final BuildOwner buildOwner = BuildOwner(focusManager: FocusManager());

  final RenderView renderView = RenderView(
    view: WidgetsBinding.instance.platformDispatcher.views.first,
    child: RenderPositionedBox(
      alignment: Alignment.center,
      child: repaintBoundary,
    ),
    configuration: ViewConfiguration(
      size: Size(size.toDouble(), size.toDouble()),
      devicePixelRatio: 1.0,
    ),
  );

  pipelineOwner.rootNode = renderView;
  renderView.prepareInitialFrame();

  final RenderObjectToWidgetElement<RenderBox> rootElement =
      RenderObjectToWidgetAdapter<RenderBox>(
    container: repaintBoundary,
    child: Directionality(
      textDirection: TextDirection.ltr,
      child: widget,
    ),
  ).attachToRenderTree(buildOwner);

  buildOwner.buildScope(rootElement);
  buildOwner.finalizeTree();

  pipelineOwner.flushLayout();
  pipelineOwner.flushCompositingBits();
  pipelineOwner.flushPaint();

  final ui.Image image = await repaintBoundary.toImage(pixelRatio: 1.0);
  final ByteData? byteData = await image.toByteData(
    format: ui.ImageByteFormat.png,
  );

  final File file = File(filePath);
  await file.writeAsBytes(byteData!.buffer.asUint8List());

  print('Generated: $filePath');
}
