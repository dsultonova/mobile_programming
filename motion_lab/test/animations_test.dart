import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motion_lab/demos/explicit_demo.dart';
import 'package:motion_lab/demos/implicit_demo.dart';
import 'package:motion_lab/demos/physics_demo.dart';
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
}
