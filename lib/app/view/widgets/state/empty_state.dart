import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../styles/text_styles.dart';
import '../buttons/action_button.dart';
import '../motion/motion.dart';

/// Shown wherever there is nothing to display, or loading it failed.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.title,
    required this.message,
    this.asset,
    this.icon,
    this.color = AppColors.primary,
    this.actionLabel,
    this.onAction,
    this.compact = false,
  });

  /// Used when a search or filter matches nothing.
  const EmptyState.noResults({
    super.key,
    this.title = "No matches found",
    this.message = "Try a different search or clear your filters.",
    this.actionLabel,
    this.onAction,
    this.compact = false,
  }) : asset = null,
       icon = Icons.search_off_rounded,
       color = AppColors.orange;

  /// Used when loading failed, so an error is never mistaken for "no data".
  const EmptyState.error({
    super.key,
    required this.message,
    required this.onAction,
    this.compact = false,
  }) : title = "Couldn't load this",
       asset = null,
       icon = Icons.cloud_off_rounded,
       color = AppColors.error,
       actionLabel = "Try again";

  final String title;
  final String message;
  final String? asset;
  final IconData? icon;
  final Color color;
  final String? actionLabel;
  final VoidCallback? onAction;

  /// A smaller version for cards and bottom sheets.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    Theme.of(context); // Rebuild when switching between light and dark.
    final content = Padding(
      padding: EdgeInsets.symmetric(
        horizontal: 24.w,
        vertical: compact ? 12.h : 24.h,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _FloatingIcon(
            size: compact ? 72.r : 128.r,
            asset: asset,
            icon: icon,
            color: color,
          ),
          SizedBox(height: compact ? 12.h : 24.h),
          Entrance(
            index: 1,
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: compact
                  ? TextStyles.normalSemibold14(context)
                  : TextStyles.titleSemiBold20(context),
            ),
          ),
          SizedBox(height: compact ? 4.h : 8.h),
          Entrance(
            index: 2,
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: compact
                  ? TextStyles.smallRegular12(context, opacity: .6)
                  : TextStyles.normalRegular14(context, opacity: .6),
            ),
          ),
          if (actionLabel != null && onAction != null) ...[
            SizedBox(height: compact ? 12.h : 24.h),
            Entrance(
              index: 3,
              child: SizedBox(
                width: 180.w,
                child: ActionButton(onPressed: onAction!, text: actionLabel!),
              ),
            ),
          ],
        ],
      ),
    );
    // Scrolls so the keyboard can never cause an overflow.
    return compact
        ? Center(child: content)
        : Center(child: SingleChildScrollView(child: content));
  }
}

/// The icon bobbing gently inside two pulsing rings.
class _FloatingIcon extends StatefulWidget {
  const _FloatingIcon({
    required this.size,
    required this.asset,
    required this.icon,
    required this.color,
  });

  final double size;
  final String? asset;
  final IconData? icon;
  final Color color;

  @override
  State<_FloatingIcon> createState() => _FloatingIconState();
}

class _FloatingIconState extends State<_FloatingIcon>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _circle(double size, Color color, [Widget? child]) => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    child: child,
  );

  @override
  Widget build(BuildContext context) {
    final size = widget.size;
    final iconSize = size * .27;
    final badge = _circle(
      size * .55,
      widget.color,
      widget.asset != null
          ? SvgPicture.asset(
              widget.asset!,
              width: iconSize,
              height: iconSize,
              colorFilter: const ColorFilter.mode(
                AppColors.white,
                BlendMode.srcIn,
              ),
            )
          : Icon(widget.icon, size: iconSize, color: AppColors.white),
    );
    return Entrance(
      child: SizedBox.square(
        dimension: size,
        child: AnimatedBuilder(
          animation: _controller,
          child: badge,
          builder: (context, child) {
            final t = Curves.easeInOut.transform(_controller.value);
            return Stack(
              alignment: Alignment.center,
              children: [
                _circle(
                  size * (.86 + .14 * t),
                  widget.color.withValues(alpha: .08),
                ),
                _circle(
                  size * (.7 + .06 * t),
                  widget.color.withValues(alpha: .14),
                ),
                Transform.translate(
                  offset: Offset(0, size * .03 * (1 - 2 * t)),
                  child: child,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
