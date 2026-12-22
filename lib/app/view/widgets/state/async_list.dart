import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../motion/motion.dart';
import 'empty_state.dart';

/// A list that cross-fades between its skeleton, error, empty and data states.
class AsyncList extends StatelessWidget {
  const AsyncList({
    super.key,
    required this.loading,
    required this.error,
    required this.onRetry,
    required this.skeleton,
    required this.empty,
    required this.itemCount,
    required this.itemBuilder,
    this.padding,
  });

  final bool loading;
  final String? error;
  final VoidCallback onRetry;

  /// One placeholder tile, repeated to fill the screen.
  final Widget skeleton;
  final Widget empty;
  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) {
    final padding = this.padding ?? EdgeInsets.symmetric(vertical: 32.h);
    final (key, child) = switch (null) {
      _ when itemCount > 0 => (
        "data",
        ListView.separated(
          itemCount: itemCount,
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          padding: padding,
          itemBuilder: (context, index) =>
              Entrance(index: index, child: itemBuilder(context, index)),
          separatorBuilder: (_, _) => SizedBox(height: 16.h),
        ),
      ),
      _ when loading => (
        "loading",
        ListView.separated(
          primary: false,
          itemCount: 5,
          physics: const NeverScrollableScrollPhysics(),
          padding: padding,
          itemBuilder: (_, index) => Entrance(index: index, child: skeleton),
          separatorBuilder: (_, _) => SizedBox(height: 16.h),
        ),
      ),
      _ when error != null => (
        "error",
        EmptyState.error(message: error!, onAction: onRetry),
      ),
      _ => ("empty", empty),
    };
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: KeyedSubtree(key: ValueKey(key), child: child),
    );
  }
}
