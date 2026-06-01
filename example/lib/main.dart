import 'package:flutter/material.dart';
import 'package:flutter_tinder_like_swipe_card_pager/flutter_tinder_like_swipe_card_pager.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tinder Swipe Card Pager Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const MyHomePage(),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final SwipeCardController _controller = SwipeCardController();

  final List<Map<String, dynamic>> _items = [
    {'name': 'Person 1', 'color': Colors.red, 'image': 'https://picsum.photos/seed/1/400/600'},
    {'name': 'Person 2', 'color': Colors.blue, 'image': 'https://picsum.photos/seed/2/400/600'},
    {'name': 'Person 3', 'color': Colors.green, 'image': 'https://picsum.photos/seed/3/400/600'},
    {'name': 'Person 4', 'color': Colors.orange, 'image': 'https://picsum.photos/seed/4/400/600'},
    {'name': 'Person 5', 'color': Colors.purple, 'image': 'https://picsum.photos/seed/5/400/600'},
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('Tinder Swipe Card Pager'),
      ),
      body: Column(
        children: [
          Expanded(
            child: SwipeCardPager(
              itemCount: _items.length,
              controller: _controller,
              onSwipe: (index, direction) {
                debugPrint('Swiped $index to $direction');
              },
              onEnd: () {
                debugPrint('All cards finished');
              },
              overlayBuilder: (context, index, direction, progress) {
                return Center(
                  child: Opacity(
                    opacity: progress,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: _getDirectionColor(direction),
                          width: 4,
                        ),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        _getDirectionText(direction),
                        style: TextStyle(
                          color: _getDirectionColor(direction),
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                );
              },
              cardBuilder: (context, index) {
                final item = _items[index];
                return Card(
                  elevation: 8,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  clipBehavior: Clip.antiAlias,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.network(
                        item['image'],
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(color: item['color']);
                        },
                      ),
                      Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [Colors.transparent, Colors.black.withOpacity(0.8)],
                            ),
                          ),
                          child: Text(
                            item['name'],
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                IconButton(
                  onPressed: () => _controller.undo(),
                  icon: const Icon(Icons.undo, color: Colors.orange, size: 36),
                ),
                IconButton(
                  onPressed: () => _controller.swipeLeft(),
                  icon: const Icon(Icons.close, color: Colors.red, size: 48),
                ),
                IconButton(
                  onPressed: () => _controller.swipeUp(),
                  icon: const Icon(Icons.star, color: Colors.blue, size: 36),
                ),
                IconButton(
                  onPressed: () => _controller.swipeRight(),
                  icon: const Icon(Icons.favorite, color: Colors.green, size: 48),
                ),
                IconButton(
                  onPressed: () => _controller.swipeDown(),
                  icon: const Icon(Icons.arrow_downward, color: Colors.purple, size: 36),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _getDirectionColor(SwipeDirection direction) {
    switch (direction) {
      case SwipeDirection.left:
        return Colors.red;
      case SwipeDirection.right:
        return Colors.green;
      case SwipeDirection.up:
        return Colors.blue;
      case SwipeDirection.down:
        return Colors.purple;
      default:
        return Colors.transparent;
    }
  }

  String _getDirectionText(SwipeDirection direction) {
    switch (direction) {
      case SwipeDirection.left:
        return 'NOPE';
      case SwipeDirection.right:
        return 'LIKE';
      case SwipeDirection.up:
        return 'SUPER LIKE';
      case SwipeDirection.down:
        return 'DOWN';
      default:
        return '';
    }
  }
}
