import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:korean_vietnamese_app/models/word.dart';
import 'package:korean_vietnamese_app/widgets/word_image_widget.dart';

const _asset = 'assets/images/food/food_045.png';
const _areaKey = ValueKey('learning-image-area');
const _marker = Color(0xFFFF6600);
const _background = Color(0xFF224466);

Word _word(String path) => Word(
  id: 'word.test.image',
  korean: '형태 검증',
  vietnamese: 'kiểm tra hình ảnh',
  koreanPronunciation: '',
  vietnamesePronunciation: '',
  category: 'test',
  imagePath: path,
);

class _ImageBundle extends CachingAssetBundle {
  _ImageBundle(this.png);

  final Future<ByteData> png;
  final requested = Completer<void>();

  @override
  Future<ByteData> load(String key) {
    if (key != _asset) return rootBundle.load(key);
    if (!requested.isCompleted) requested.complete();
    return png;
  }
}

Future<ByteData> _markedPng(
  int width,
  int height, {
  required int margin,
}) async {
  final recorder = ui.PictureRecorder();
  Canvas(recorder).drawRect(
    Rect.fromLTRB(
      margin.toDouble(),
      margin.toDouble(),
      (width - margin).toDouble(),
      (height - margin).toDouble(),
    ),
    Paint()..color = _marker,
  );
  final picture = recorder.endRecording();
  final image = await picture.toImage(width, height);
  try {
    return (await image.toByteData(format: ui.ImageByteFormat.png))!;
  } finally {
    image.dispose();
    picture.dispose();
  }
}

Widget _host(Word word, AssetBundle bundle, {required Size size}) {
  return MaterialApp(
    home: Scaffold(
      body: Center(
        child: DefaultAssetBundle(
          bundle: bundle,
          child: RepaintBoundary(
            key: _areaKey,
            child: ColoredBox(
              color: _background,
              child: WordImageWidget(
                word: word,
                width: size.width,
                height: size.height,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

Future<void> _until(WidgetTester tester, bool Function() ready) async {
  for (var attempt = 0; attempt < 40; attempt++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump();
    if (ready()) return;
  }
  fail('The learning image did not reach the expected loading state.');
}

Color _pixel(ByteData pixels, ui.Image image, Offset point) {
  final i = (point.dy.floor() * image.width + point.dx.floor()) * 4;
  return Color.fromARGB(
    pixels.getUint8(i + 3),
    pixels.getUint8(i),
    pixels.getUint8(i + 1),
    pixels.getUint8(i + 2),
  );
}

void main() {
  final fixtures = [
    (
      name: 'portrait',
      width: 36,
      height: 96,
      margin: 0,
      area: const Size(128, 88),
    ),
    (
      name: 'landscape',
      width: 108,
      height: 32,
      margin: 0,
      area: const Size(78, 114),
    ),
    (
      name: 'square with four visible corners',
      width: 60,
      height: 60,
      margin: 0,
      area: const Size(76, 76),
    ),
    (
      name: 'transparent margins',
      width: 64,
      height: 84,
      margin: 12,
      area: const Size(120, 90),
    ),
    (
      name: 'different intrinsic pixel size',
      width: 300,
      height: 84,
      margin: 0,
      area: const Size(120, 90),
    ),
  ];

  // The widget shares one asynchronous asset-manifest lookup across image
  // instances. Exercise these cases within one widget-test event loop.
  testWidgets(
    'renders complete centered images and preserves loading and fallback areas',
    (tester) async {
      for (final fixture in fixtures) {
        final bytes = await tester.runAsync(
          () =>
              _markedPng(fixture.width, fixture.height, margin: fixture.margin),
        );
        await tester.pumpWidget(
          _host(
            _word(_asset),
            _ImageBundle(Future.value(bytes!)),
            size: fixture.area,
          ),
        );
        final raw = find.byType(RawImage);
        await _until(
          tester,
          () =>
              raw.evaluate().length == 1 &&
              tester.renderObject<RenderImage>(raw).image != null,
        );
        final area = find.byKey(_areaKey);
        expect(tester.getSize(area), fixture.area);
        final render = tester.renderObject<RenderImage>(raw);
        final original = Size(
          fixture.width.toDouble(),
          fixture.height.toDouble(),
        );
        expect(render.fit, BoxFit.contain, reason: fixture.name);
        final fitted = applyBoxFit(render.fit!, original, render.size);
        expect(fitted.source, original);
        expect(
          fitted.destination.aspectRatio,
          closeTo(original.aspectRatio, 1e-9),
        );
        final localImage = render.alignment
            .resolve(TextDirection.ltr)
            .inscribe(fitted.destination, Offset.zero & render.size);
        final offset = tester.getTopLeft(raw) - tester.getTopLeft(area);
        final painted = localImage.shift(offset);
        expect(
          (painted.center - (Offset.zero & fixture.area).center).distance,
          lessThan(1e-9),
        );
        final scale = painted.width / fixture.width;
        final marked = painted.deflate(fixture.margin * scale);
        await tester.runAsync(() async {
          final boundary = tester.renderObject<RenderRepaintBoundary>(area);
          final capture = await boundary.toImage();
          try {
            final pixels = (await capture.toByteData(
              format: ui.ImageByteFormat.rawRgba,
            ))!;
            final inner = marked.deflate(1.5);
            for (final point in [
              inner.topLeft,
              inner.topRight,
              inner.bottomLeft,
              inner.bottomRight,
            ]) {
              expect(
                _pixel(pixels, capture, point),
                _marker,
                reason: fixture.name,
              );
            }
            if (fixture.margin > 0) {
              expect(
                _pixel(pixels, capture, painted.topCenter + const Offset(0, 2)),
                _background,
              );
            }
          } finally {
            capture.dispose();
          }
        });
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
      }
      await _verifyLoading(tester);
      await tester.pumpWidget(const SizedBox.shrink());
      await _verifyMissing(tester);
      await tester.pumpWidget(const SizedBox.shrink());
      await _verifyDecodeError(tester);
    },
  );
}

Future<void> _verifyLoading(WidgetTester tester) async {
  const size = Size(76, 76);
  final pixels = await tester.runAsync(() => _markedPng(30, 50, margin: 0));
  final pending = Completer<ByteData>();
  final bundle = _ImageBundle(pending.future);
  await tester.pumpWidget(_host(_word(_asset), bundle, size: size));
  expect(find.byIcon(Icons.image_outlined), findsOneWidget);
  expect(tester.getSize(find.byKey(_areaKey)), size);
  await _until(tester, () => bundle.requested.isCompleted);
  pending.complete(pixels!);
  final raw = find.byType(RawImage);
  await _until(
    tester,
    () =>
        raw.evaluate().length == 1 &&
        tester.renderObject<RenderImage>(raw).image != null,
  );
  expect(tester.getSize(find.byKey(_areaKey)), size);
}

Future<void> _verifyMissing(WidgetTester tester) async {
  const size = Size(120, 90);
  await tester.pumpWidget(
    _host(_word('assets/images/test/missing.png'), rootBundle, size: size),
  );
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 10)),
  );
  await tester.pumpAndSettle();
  expect(find.byIcon(Icons.image_outlined), findsOneWidget);
  expect(find.byType(RawImage), findsNothing);
  expect(tester.getSize(find.byKey(_areaKey)), size);
}

Future<void> _verifyDecodeError(WidgetTester tester) async {
  const size = Size(120, 90);
  final invalidBytes = ByteData(4);
  final bundle = _ImageBundle(Future.value(invalidBytes));
  await tester.pumpWidget(_host(_word(_asset), bundle, size: size));
  await _until(
    tester,
    () =>
        bundle.requested.isCompleted &&
        find.byIcon(Icons.image_outlined).evaluate().length == 1,
  );
  expect(find.byType(RawImage), findsNothing);
  expect(tester.getSize(find.byKey(_areaKey)), size);
  expect(tester.takeException(), isNull);
}
