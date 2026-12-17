import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('a sprite keeps its size and stands on the bottom of its box', (tester) async {
    const key = Key('sprite');
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Stack(
          children: [
            Positioned(
              left: 0,
              top: 100,
              width: 300,
              height: 300,
              child: Transform(
                alignment: Alignment.bottomCenter,
                transform: Matrix4.diagonal3Values(1.4, 1.4, 1),
                // Same setup as the battle scene.
                child: const OverflowBox(
                  minWidth: 0,
                  minHeight: 0,
                  maxWidth: double.infinity,
                  maxHeight: double.infinity,
                  alignment: Alignment.bottomCenter,
                  child: SizedBox(key: key, width: 20, height: 40),
                ),
              ),
            ),
          ],
        ),
      ),
    );
    final box = tester.renderObject<RenderBox>(find.byKey(key));
    expect(box.size, const Size(20, 40));
    // Feet on the bottom edge (y = 400), centered (x = 150).
    final feet = box.localToGlobal(box.size.bottomCenter(Offset.zero));
    expect(feet.dy, closeTo(400, 0.01));
    expect(feet.dx, closeTo(150, 0.01));
  });
}
