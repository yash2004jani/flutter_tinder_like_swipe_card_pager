import 'dart:async';
import 'swipe_direction.dart';

class SwipeCardController {
  final _swipeStreamController = StreamController<SwipeDirection>.broadcast();
  final _undoStreamController = StreamController<void>.broadcast();

  Stream<SwipeDirection> get swipeStream => _swipeStreamController.stream;
  Stream<void> get undoStream => _undoStreamController.stream;

  void swipeLeft() => _swipeStreamController.add(SwipeDirection.left);
  void swipeRight() => _swipeStreamController.add(SwipeDirection.right);
  void swipeUp() => _swipeStreamController.add(SwipeDirection.up);
  void swipeDown() => _swipeStreamController.add(SwipeDirection.down);
  void undo() => _undoStreamController.add(null);

  void dispose() {
    _swipeStreamController.close();
    _undoStreamController.close();
  }
}
