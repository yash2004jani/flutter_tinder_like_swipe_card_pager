import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'swipe_card_controller.dart';
import 'swipe_direction.dart';

typedef CardBuilder = Widget Function(BuildContext context, int index);
typedef OverlayBuilder = Widget Function(
  BuildContext context,
  int index,
  SwipeDirection direction,
  double progress,
);

class SwipeCardPager extends StatefulWidget {
  final int itemCount;
  final CardBuilder cardBuilder;
  final OverlayBuilder? overlayBuilder;
  final SwipeCardController? controller;
  final void Function(int index, SwipeDirection direction)? onSwipe;
  final VoidCallback? onEnd;
  final double swipeThreshold;
  final Duration animationDuration;
  final int stackSize;
  final EdgeInsetsGeometry padding;

  const SwipeCardPager({
    super.key,
    required this.itemCount,
    required this.cardBuilder,
    this.overlayBuilder,
    this.controller,
    this.onSwipe,
    this.onEnd,
    this.swipeThreshold = 0.3,
    this.animationDuration = const Duration(milliseconds: 300),
    this.stackSize = 2,
    this.padding = const EdgeInsets.all(16.0),
  });

  @override
  State<SwipeCardPager> createState() => _SwipeCardPagerState();
}

class _SwipeCardPagerState extends State<SwipeCardPager>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<Offset> _offsetAnimation;
  late Animation<double> _rotationAnimation;

  int _currentIndex = 0;
  Offset _dragOffset = Offset.zero;
  bool _isDragging = false;
  SwipeDirection _swipeDirection = SwipeDirection.none;
  double _swipeProgress = 0.0;

  StreamSubscription? _swipeSubscription;
  StreamSubscription? _undoSubscription;

  final List<int> _history = [];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: widget.animationDuration,
    );

    _animationController.addListener(() {
      if (!_isDragging) {
        setState(() {
          _dragOffset = _offsetAnimation.value;
          _updateSwipeProgress();
        });
      }
    });

    _animationController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        if (_swipeDirection != SwipeDirection.none) {
          _completeSwipe();
        }
      }
    });

    _swipeSubscription = widget.controller?.swipeStream.listen(_handleProgrammaticSwipe);
    _undoSubscription = widget.controller?.undoStream.listen((_) => _handleUndo());
  }

  @override
  void didUpdateWidget(SwipeCardPager oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller != oldWidget.controller) {
      _swipeSubscription?.cancel();
      _undoSubscription?.cancel();
      _swipeSubscription = widget.controller?.swipeStream.listen(_handleProgrammaticSwipe);
      _undoSubscription = widget.controller?.undoStream.listen((_) => _handleUndo());
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    _swipeSubscription?.cancel();
    _undoSubscription?.cancel();
    super.dispose();
  }

  void _handleProgrammaticSwipe(SwipeDirection direction) {
    if (_isDragging || _animationController.isAnimating || _currentIndex >= widget.itemCount) return;

    _swipeDirection = direction;
    final Size size = MediaQuery.of(context).size;
    Offset target;
    switch (direction) {
      case SwipeDirection.left:
        target = Offset(-size.width * 1.5, 0);
        break;
      case SwipeDirection.right:
        target = Offset(size.width * 1.5, 0);
        break;
      case SwipeDirection.up:
        target = Offset(0, -size.height * 1.5);
        break;
      case SwipeDirection.down:
        target = Offset(0, size.height * 1.5);
        break;
      case SwipeDirection.none:
        target = Offset.zero;
        break;
    }

    _offsetAnimation = Tween<Offset>(
      begin: Offset.zero,
      end: target,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    ));
    _rotationAnimation = Tween<double>(
      begin: 0.0,
      end: (direction == SwipeDirection.left ? -0.5 : (direction == SwipeDirection.right ? 0.5 : 0.0)),
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    ));

    _animationController.forward(from: 0.0);
  }

  void _handleUndo() {
    if (_isDragging || _animationController.isAnimating || _history.isEmpty) return;

    setState(() {
      _currentIndex = _history.removeLast();
      _swipeDirection = SwipeDirection.none;
      _dragOffset = Offset.zero;
      _swipeProgress = 0.0;
    });
  }

  void _updateSwipeProgress() {
    final Size size = MediaQuery.of(context).size;
    if (_dragOffset.dx.abs() > _dragOffset.dy.abs()) {
      _swipeProgress = (_dragOffset.dx.abs() / (size.width * widget.swipeThreshold)).clamp(0.0, 1.0);
      _swipeDirection = _dragOffset.dx > 0 ? SwipeDirection.right : SwipeDirection.left;
    } else {
      _swipeProgress = (_dragOffset.dy.abs() / (size.height * widget.swipeThreshold)).clamp(0.0, 1.0);
      _swipeDirection = _dragOffset.dy > 0 ? SwipeDirection.down : SwipeDirection.up;
    }
    if (_dragOffset == Offset.zero) {
      _swipeDirection = SwipeDirection.none;
      _swipeProgress = 0.0;
    }
  }

  void _onPanStart(DragStartDetails details) {
    if (_animationController.isAnimating || _currentIndex >= widget.itemCount) return;
    setState(() {
      _isDragging = true;
    });
  }

  void _onPanUpdate(DragUpdateDetails details) {
    if (!_isDragging) return;
    setState(() {
      _dragOffset += details.delta;
      _updateSwipeProgress();
    });
  }

  void _onPanEnd(DragEndDetails details) {
    if (!_isDragging) return;
    setState(() {
      _isDragging = false;
    });

    final Size size = MediaQuery.of(context).size;
    bool shouldSwipe = false;
    Offset targetOffset = Offset.zero;

    if (_dragOffset.dx.abs() > size.width * widget.swipeThreshold) {
      shouldSwipe = true;
      targetOffset = Offset(size.width * 1.5 * _dragOffset.dx.sign, _dragOffset.dy);
    } else if (_dragOffset.dy.abs() > size.height * widget.swipeThreshold) {
      shouldSwipe = true;
      targetOffset = Offset(_dragOffset.dx, size.height * 1.5 * _dragOffset.dy.sign);
    }

    if (shouldSwipe) {
      _offsetAnimation = Tween<Offset>(
        begin: _dragOffset,
        end: targetOffset,
      ).animate(CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeOut,
      ));
      _rotationAnimation = Tween<double>(
        begin: _dragOffset.dx / size.width * 0.5,
        end: targetOffset.dx / size.width * 0.5,
      ).animate(CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeOut,
      ));
      _animationController.forward(from: 0.0);
    } else {
      _offsetAnimation = Tween<Offset>(
        begin: _dragOffset,
        end: Offset.zero,
      ).animate(CurvedAnimation(
        parent: _animationController,
        curve: Curves.elasticOut,
      ));
      _rotationAnimation = Tween<double>(
        begin: _dragOffset.dx / size.width * 0.5,
        end: 0.0,
      ).animate(CurvedAnimation(
        parent: _animationController,
        curve: Curves.elasticOut,
      ));
      _animationController.forward(from: 0.0);
      _swipeDirection = SwipeDirection.none;
    }
  }

  void _completeSwipe() {
    final direction = _swipeDirection;
    final index = _currentIndex;
    
    _history.add(_currentIndex);
    
    setState(() {
      _currentIndex++;
      _dragOffset = Offset.zero;
      _swipeDirection = SwipeDirection.none;
      _swipeProgress = 0.0;
    });

    widget.onSwipe?.call(index, direction);

    if (_currentIndex >= widget.itemCount) {
      widget.onEnd?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Padding(
          padding: widget.padding,
          child: Stack(
            clipBehavior: Clip.none,
            children: _buildCards(constraints),
          ),
        );
      },
    );
  }

  List<Widget> _buildCards(BoxConstraints constraints) {
    List<Widget> cards = [];
    int end = math.min(_currentIndex + widget.stackSize, widget.itemCount);

    for (int i = end - 1; i >= _currentIndex; i--) {
      bool isTopCard = i == _currentIndex;
      cards.add(
        Positioned.fill(
          child: isTopCard ? _buildTopCard() : _buildBackgroundCard(i),
        ),
      );
    }

    return cards;
  }

  Widget _buildTopCard() {
    final rotation = _isDragging 
        ? (_dragOffset.dx / MediaQuery.of(context).size.width * 0.5)
        : (_animationController.isAnimating ? _rotationAnimation.value : 0.0);

    return GestureDetector(
      onPanStart: _onPanStart,
      onPanUpdate: _onPanUpdate,
      onPanEnd: _onPanEnd,
      child: Transform.translate(
        offset: _dragOffset,
        child: Transform.rotate(
          angle: rotation,
          child: Stack(
            children: [
              widget.cardBuilder(context, _currentIndex),
              if (widget.overlayBuilder != null && _swipeDirection != SwipeDirection.none)
                widget.overlayBuilder!(context, _currentIndex, _swipeDirection, _swipeProgress),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBackgroundCard(int index) {
    double offset = (index - _currentIndex) * 10.0;
    double scale = 1.0 - (index - _currentIndex) * 0.05;

    return Transform.translate(
      offset: Offset(0, offset),
      child: Transform.scale(
        scale: scale,
        child: widget.cardBuilder(context, index),
      ),
    );
  }
}
