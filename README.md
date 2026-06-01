# 🃏 Flutter Tinder-like Swipe Card Pager

A beautiful, high-performance, and fully customizable Flutter library for creating a Tinder-like swipe card pager. Smooth animations, 4-way swiping, custom overlays, and full programmatic control.

Ideal for dating apps, flashcards, product discovery, and interactive galleries.

## ✨ Features

- **🎯 4-way Swiping**: Support for Left, Right, Up, and Down swipes with customizable thresholds.
- **🎨 Custom Overlays**: Easily add "LIKE", "NOPE", or any other visual feedback that reacts to swipe progress.
- **🎮 Programmatic Control**: Trigger swipes and undos (rewind) via `SwipeCardController`.
- **📚 Stack Effect**: Configurable stack size with realistic layering and scaling effects.
- **⚡ High Performance**: Optimized for 60fps animations and efficient rendering using builder patterns.
- **🔄 Undo Safety Net**: Built-in support to undo the last swipe action.
- **🧩 Dependency-Free**: Pure Flutter implementation, lightweight and fast.

## ✨ Preview
![img.png](img.png)

## 📁 Folder Structure
```text
flutter_tinder_like_swipe_card_pager/
│
├── lib/
│   ├── flutter_tinder_like_swipe_card_pager.dart  # Main Export
│   └── src/
│       ├── swipe_card_pager.dart                  # Core Widget
│       ├── swipe_card_controller.dart             # Programmatic Controller
│       └── swipe_direction.dart                   # Swipe Enums
│
├── example/
│   └── lib/main.dart                              # Interactive Demo
│
└── README.md
```

## 🚀 Installation

Add this to your package's `pubspec.yaml` file:

```yaml
dependencies:
  flutter_tinder_like_swipe_card_pager:
    git:
      url: https://github.com/yash2004jani/flutter_tinder_like_swipe_card_pager.git
```

Then Run:
```bash
flutter pub get
```

## 🚀 Usage

```dart
import 'package:flutter/material.dart';
import 'package:flutter_tinder_like_swipe_card_pager/flutter_tinder_like_swipe_card_pager.dart';

void main() {
  runApp(const MaterialApp(home: SwipeDemo()));
}

class SwipeDemo extends StatelessWidget {
  const SwipeDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SwipeCardPager(
        itemCount: 10,
        onSwipe: (index, direction) {
          print('Swiped $index to $direction');
        },
        overlayBuilder: (context, index, direction, progress) {
          return Opacity(
            opacity: progress,
            child: Center(
              child: Text(
                direction == SwipeDirection.right ? 'LIKE' : 'NOPE',
                style: const TextStyle(fontSize: 48, color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
          );
        },
        cardBuilder: (context, index) {
          return Card(
            color: Colors.blueAccent,
            child: Center(child: Text('Card $index', style: const TextStyle(fontSize: 32))),
          );
        },
      ),
    );
  }
}
```

## 🎮 Controller

Use `SwipeCardController` for programmatic actions:

```dart
final controller = SwipeCardController();

// Inside your Widget
SwipeCardPager(
  controller: controller,
  itemCount: items.length,
  cardBuilder: (context, index) => MyCard(items[index]),
)

// Trigger actions
controller.swipeRight();
controller.undo();
```

## 📜 License

MIT License

Copyright (c) 2026 Excelsior Technologies

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.