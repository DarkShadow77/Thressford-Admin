import 'package:flutter/material.dart';

/// Fades, lifts and scales [child] in once, the first time it is shown.
///
/// Items near the top of a list are staggered by [index]; items revealed by
/// scrolling animate straight away so fast scrolling never shows gaps.
class Entrance extends StatefulWidget {
  const Entrance({super.key, this.index = 0, required this.child});

  final int index;
  final Widget child;

  @override
  State<Entrance> createState() => _EntranceState();
}

class _EntranceState extends State<Entrance>
    with SingleTickerProviderStateMixin {
  static const _duration = 450;
  static const _stagger = 60;
  static const _maxStaggered = 8;

  late final AnimationController _controller;
  late final Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    final delay = widget.index < _maxStaggered ? widget.index * _stagger : 0;
    final total = delay + _duration;
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: total),
    );
    _animation = CurvedAnimation(
      parent: _controller,
      curve: Interval(delay / total, 1, curve: Curves.easeOutCubic),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
    } else if (_controller.isDismissed) {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      // Ink paints on the nearest Material, so keep one that moves with us.
      child: Material(type: MaterialType.transparency, child: widget.child),
      builder: (context, child) {
        final t = _animation.value;
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, 28 * (1 - t)),
            child: Transform.scale(scale: .96 + .04 * t, child: child),
          ),
        );
      },
    );
  }
}

/// Wraps each child in a staggered [Entrance], ignoring plain spacers.
List<Widget> staggered(List<Widget> children) {
  var index = 0;
  return [
    for (final child in children)
      if (child is SizedBox && child.child == null)
        child
      else
        Entrance(index: index++, child: child),
  ];
}

/// Shrinks [child] slightly while it is being pressed.
class Pressable extends StatefulWidget {
  const Pressable({super.key, required this.child});

  final Widget child;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;

  void _set(bool down) => setState(() => _down = down);

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (_) => _set(true),
      onPointerUp: (_) => _set(false),
      onPointerCancel: (_) => _set(false),
      child: AnimatedScale(
        scale: _down ? .94 : 1,
        duration: Duration(milliseconds: _down ? 90 : 260),
        curve: _down ? Curves.easeOut : Curves.easeOutBack,
        child: Material(type: MaterialType.transparency, child: widget.child),
      ),
    );
  }
}

/// Counts up to [value], and from the old value to the new one on change.
class AnimatedCount extends StatelessWidget {
  const AnimatedCount({
    super.key,
    required this.value,
    required this.format,
    required this.style,
  });

  final num value;
  final String Function(num value) format;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return AnimatedProgress(
      value: value.toDouble(),
      builder: (context, current) => RichText(
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        text: TextSpan(
          // Use the exact value at the end so rounding never shows.
          text: format(current == value ? value : current),
          style: style,
        ),
      ),
    );
  }
}

/// Animates a number from 0 to [value] and rebuilds with each step.
class AnimatedProgress extends StatelessWidget {
  const AnimatedProgress({super.key, this.value = 1, required this.builder});

  final double value;
  final Widget Function(BuildContext context, double value) builder;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value),
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 900),
      curve: Curves.easeOutCubic,
      builder: (context, current, _) => builder(context, current),
    );
  }
}
