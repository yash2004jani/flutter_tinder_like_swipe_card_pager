import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_tinder_like_swipe_card_pager/flutter_tinder_like_swipe_card_pager.dart';

void main() {
  group('SwipeCardPager', () {
    testWidgets('renders correct number of cards', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SwipeCardPager(
              itemCount: 5,
              cardBuilder: (context, index) => Text('Card $index'),
            ),
          ),
        ),
      );

      // Should show the top card and the next one in the stack (stackSize = 2)
      expect(find.text('Card 0'), findsOneWidget);
      expect(find.text('Card 1'), findsOneWidget);
      expect(find.text('Card 2'), findsNothing);
    });

    testWidgets('calls onSwipe when swiped programmatically', (WidgetTester tester) async {
      final controller = SwipeCardController();
      int? swipedIndex;
      SwipeDirection? swipedDirection;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SwipeCardPager(
              itemCount: 5,
              controller: controller,
              cardBuilder: (context, index) => Text('Card $index'),
              onSwipe: (index, direction) {
                swipedIndex = index;
                swipedDirection = direction;
              },
            ),
          ),
        ),
      );

      controller.swipeRight();
      await tester.pumpAndSettle();

      expect(swipedIndex, 0);
      expect(swipedDirection, SwipeDirection.right);
      expect(find.text('Card 0'), findsNothing);
      expect(find.text('Card 1'), findsOneWidget);
    });

    testWidgets('calls onEnd when all cards are swiped', (WidgetTester tester) async {
      final controller = SwipeCardController();
      bool onEndCalled = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SwipeCardPager(
              itemCount: 1,
              controller: controller,
              cardBuilder: (context, index) => Text('Card $index'),
              onEnd: () {
                onEndCalled = true;
              },
            ),
          ),
        ),
      );

      controller.swipeLeft();
      await tester.pumpAndSettle();

      expect(onEndCalled, true);
    });

    testWidgets('undo returns to previous card', (WidgetTester tester) async {
      final controller = SwipeCardController();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SwipeCardPager(
              itemCount: 5,
              controller: controller,
              cardBuilder: (context, index) => Text('Card $index'),
            ),
          ),
        ),
      );

      controller.swipeRight();
      await tester.pumpAndSettle();

      expect(find.text('Card 0'), findsNothing);
      expect(find.text('Card 1'), findsOneWidget);

      controller.undo();
      await tester.pumpAndSettle();

      expect(find.text('Card 0'), findsOneWidget);
      expect(find.text('Card 1'), findsOneWidget);
    });
  });
}
