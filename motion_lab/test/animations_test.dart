import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motion_lab/demos/animated_list_demo.dart';
import 'package:lottie/lottie.dart';
import 'package:motion_lab/demos/custom_painter_demo.dart';
import 'package:motion_lab/demos/designer_demo.dart';
import 'package:motion_lab/demos/explicit_demo.dart';
import 'package:motion_lab/demos/hero_demo.dart';
import 'package:motion_lab/demos/implicit_demo.dart';
import 'package:motion_lab/demos/physics_demo.dart';
import 'package:motion_lab/demos/precanned_demo.dart';
import 'package:motion_lab/demos/staggered_demo.dart';
import 'package:motion_lab/main.dart';

Widget _wrap(Widget child) => MaterialApp(home: child);

void main() {
  group('Part 1 · home list', () {
    testWidgets('home list opens a demo by its numbered title', (tester) async {
      await tester.pumpWidget(const MotionLabApp());
      expect(find.text('1 · Tween'), findsOneWidget);

      await tester.tap(find.text('4 · Implicit'));
      await tester.pumpAndSettle();
      expect(find.byType(ImplicitDemo), findsOneWidget);
    });
  });

  group('Part 2 · implicit and tween', () {
    testWidgets('AnimatedContainer is mid-way after 300 ms, 220 when settled',
        (tester) async {
      await tester.pumpWidget(_wrap(const ImplicitDemo()));
      final box = find.byType(AnimatedContainer);
      expect(tester.getSize(box).width, 100);

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pump(); // start the animation
      await tester.pump(const Duration(milliseconds: 300));
      final mid = tester.getSize(box).width;
      expect(mid, greaterThan(100));
      expect(mid, lessThan(220));

      await tester.pumpAndSettle();
      expect(tester.getSize(box).width, 220);
    });

    testWidgets('AnimatedOpacity reaches full opacity after the tap',
        (tester) async {
      await tester.pumpWidget(_wrap(const ImplicitDemo()));
      final fade = find.descendant(
        of: find.byType(AnimatedOpacity),
        matching: find.byType(FadeTransition),
      );
      expect(tester.widget<FadeTransition>(fade).opacity.value, 0.2);

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      expect(tester.widget<FadeTransition>(fade).opacity.value, 1.0);
    });
  });

  group('Part 3 · explicit, staggered, physics', () {
    testWidgets('explicit demo shows 50 % one second after Forward',
        (tester) async {
      await tester.pumpWidget(_wrap(const ExplicitDemo()));
      await tester.tap(find.text('Forward'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('50 %'), findsOneWidget);
      expect(find.text('Status: forward'), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.text('Status: completed'), findsOneWidget);
    });

    testWidgets('staggered box is 200 wide when the animation settles',
        (tester) async {
      await tester.pumpWidget(_wrap(const StaggeredDemo()));
      final box = find.byKey(const ValueKey('stagger-box'));
      expect(tester.getSize(box).width, 50);

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      expect(tester.getSize(box).width, 200);
    });

    testWidgets('staggered list: all five tiles end in place', (tester) async {
      await tester.pumpWidget(_wrap(const StaggeredListDemo()));
      await tester.pumpAndSettle();
      final tiles = find.descendant(
        of: find.byType(ListView),
        matching: find.byType(SlideTransition),
      );
      expect(tiles, findsNWidgets(5));
      for (final t in tester.widgetList<SlideTransition>(tiles)) {
        expect(t.position.value, Offset.zero);
      }
    });

    testWidgets('Drop button lets the ball fall and settle without errors',
        (tester) async {
      await tester.pumpWidget(_wrap(const PhysicsDemo()));
      await tester.tap(find.text('Drop'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });

  group('Part 4 · pre-canned, hero, animated list', () {
    testWidgets('OpenContainer card opens its detail page and closes again',
        (tester) async {
      await tester.pumpWidget(_wrap(const PrecannedDemo()));
      await tester.tap(find.byKey(const ValueKey('card-2')));
      await tester.pumpAndSettle();
      expect(find.text('Card 2 details'), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Card 2 details'), findsNothing);
    });

    testWidgets('shared axis steps forward and fade-through switches tabs',
        (tester) async {
      await tester.pumpWidget(_wrap(const PrecannedDemo()));
      await tester.tap(find.text('Axis'));
      await tester.pumpAndSettle();
      expect(find.text('Step 1 of 3'), findsOneWidget);

      await tester.tap(find.text('Next'));
      await tester.pump(const Duration(milliseconds: 100));
      // Mid-transition both steps are on screen.
      expect(find.text('Step 1 of 3'), findsOneWidget);
      expect(find.text('Step 2 of 3'), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.text('Step 1 of 3'), findsNothing);
      expect(find.text('Step 2 of 3'), findsOneWidget);
    });

    testWidgets('Hero flies to the detail page', (tester) async {
      await tester.pumpWidget(_wrap(const HeroDemo()));
      final small = tester.getSize(find.byType(Hero).first);

      await tester.tap(find.text('Colour 1'));
      await tester.pump(); // push the route
      await tester.pump(const Duration(milliseconds: 100));
      // During the flight the hero lives in the overlay, between both sizes.
      final flying = tester.getSize(find.byType(Hero).last);
      expect(flying.width, greaterThan(small.width));

      await tester.pumpAndSettle();
      expect(find.byType(HeroDetail), findsOneWidget);
    });

    testWidgets('AnimatedList inserts and removes items with an animation',
        (tester) async {
      await tester.pumpWidget(_wrap(const AnimatedListDemo()));
      expect(find.text('Animated list (3)'), findsOneWidget);

      await tester.tap(find.byTooltip('Add item'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Item 4'), findsOneWidget); // already growing in
      await tester.pumpAndSettle();
      expect(find.text('Animated list (4)'), findsOneWidget);

      await tester.tap(find.byTooltip('Remove item 2'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Item 2'), findsOneWidget); // still shrinking out
      await tester.pumpAndSettle();
      expect(find.text('Item 2'), findsNothing);
      expect(find.text('Animated list (3)'), findsOneWidget);
    });
  });

  group('Part 5 · custom painter and Lottie', () {
    testWidgets('WavePainter repaints every frame without rebuilding',
        (tester) async {
      await tester.pumpWidget(_wrap(const CustomPainterDemo()));
      WavePainter.paintCount = 0;
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(WavePainter.paintCount, greaterThanOrEqualTo(5));

      // Pause: the controller stops, so no more paints.
      await tester.tap(find.byTooltip('Play / pause'));
      await tester.pumpAndSettle(); // let the button ripple finish
      final paused = WavePainter.paintCount;
      await tester.pump(const Duration(milliseconds: 500));
      expect(WavePainter.paintCount, paused);
    });

    testWidgets('Lottie asset loads and its controller gets the file length',
        (tester) async {
      await tester.pumpWidget(_wrap(const DesignerDemo()));
      // Asset loading is real async work, outside the fake clock.
      await tester.runAsync(() => Future<void>.delayed(
          const Duration(milliseconds: 200)));
      await tester.pump();

      final lottie = tester.widget<Lottie>(find.byType(Lottie));
      final controller = lottie.controller! as AnimationController;
      expect(controller.duration, const Duration(seconds: 2));
      expect(controller.isAnimating, isTrue);

      await tester.tap(find.text('Pause'));
      await tester.pump();
      expect(find.text('Play'), findsOneWidget);
    });
  });
}
