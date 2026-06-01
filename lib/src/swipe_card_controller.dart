import 'dart:async';
import 'swipe_direction.dart';

/// Controller for programmatic control of the [SwipeCardPager].
class SwipeCardController {
  final _swipeStreamController = StreamController<SwipeDirection>.broadcast();
  final _undoStreamController = StreamController<void>.broadcast();

  /// Stream of swipe events triggered programmatically.
  Stream<SwipeDirection> get swipeStream => _swipeStreamController.stream;

  /// Stream of undo events triggered programmatically.
  Stream<void> get undoStream => _undoStreamController.stream;

  /// Programmatically swipe the card to the left.
  void swipeLeft() => _swipeStreamController.add(SwipeDirection.left);

  /// Programmatically swipe the card to the right.
  void swipeRight() => _swipeStreamController.add(SwipeDirection.right);

  /// Programmatically swipe the card upwards.
  void swipeUp() => _swipeStreamController.add(SwipeDirection.up);

  /// Programmatically swipe the card downwards.
  void swipeDown() => _swipeStreamController.add(SwipeDirection.down);

  /// Programmatically undo the last swipe.
  void undo() => _undoStreamController.add(null);

  /// Disposes the controller and its streams.
  void dispose() {
    _swipeStreamController.close();
    _undoStreamController.close();
  }
}
