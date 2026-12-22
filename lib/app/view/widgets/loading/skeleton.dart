import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/constants/app_colors.dart';

/// Sweeps a brand-tinted highlight across the [Bone]s inside [child].
class Shimmer extends StatefulWidget {
  const Shimmer({super.key, this.color, required this.child});

  /// Bone colour. Defaults to the theme's dynamic colour.
  final Color? color;
  final Widget child;

  @override
  State<Shimmer> createState() => _ShimmerState();
}

class _ShimmerState extends State<Shimmer> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Theme.of(context); // Rebuild when switching between light and dark.
    final base = (widget.color ?? AppColors.dynamic).withValues(alpha: .1);
    final glow = widget.color?.withValues(alpha: .3) ?? AppColors.primary20;
    return Semantics(
      label: "Loading",
      child: ExcludeSemantics(
        child: AnimatedBuilder(
          animation: _controller,
          child: widget.child,
          builder: (context, child) {
            final x = -2 + 4 * _controller.value;
            return ShaderMask(
              blendMode: BlendMode.srcIn,
              shaderCallback: LinearGradient(
                begin: Alignment(x - 1, -.3),
                end: Alignment(x + 1, .3),
                colors: [base, glow, base],
              ).createShader,
              child: child,
            );
          },
        ),
      ),
    );
  }
}

/// A placeholder shape. Must be inside a [Shimmer], which colours it.
class Bone extends StatelessWidget {
  const Bone({
    super.key,
    this.width,
    this.height = 12,
    this.radius = 6,
    this.strength = 1,
  });

  final double? width;
  final double height;
  final double radius;

  /// Lower values are fainter; used for boxes that hold other bones.
  final double strength;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width?.w,
      height: height.h,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: strength),
        borderRadius: BorderRadius.circular(radius.r),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({this.spacing = 16, required this.children});

  final double spacing;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    Theme.of(context);
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      decoration: BoxDecoration(
        color: AppColors.dynamic025,
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Shimmer(
        child: Column(
          spacing: spacing.h,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: children,
        ),
      ),
    );
  }
}

class _Lines extends StatelessWidget {
  const _Lines(this.widths);

  final List<double> widths;

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 8.h,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [for (final width in widths) Bone(width: width)],
    );
  }
}

class _IconLine extends StatelessWidget {
  const _IconLine(this.width);

  final double width;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 8.w,
      children: [
        const Bone(width: 20, height: 20),
        Bone(width: width),
      ],
    );
  }
}

class _Buttons extends StatelessWidget {
  const _Buttons();

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 10.w,
      children: const [
        Expanded(child: Bone(height: 42, radius: 100)),
        Expanded(child: Bone(height: 42, radius: 100)),
      ],
    );
  }
}

/// Mirrors ReferralTile, PaymentTile and SubmissionTile.
class ReferralSkeleton extends StatelessWidget {
  const ReferralSkeleton({
    super.key,
    this.showEdit = false,
    this.showAmount = true,
    this.showButtons = false,
  });

  final bool showEdit;
  final bool showAmount;
  final bool showButtons;

  @override
  Widget build(BuildContext context) {
    return _Card(
      children: [
        Row(
          spacing: 12.w,
          children: [
            const Expanded(child: _Lines([120, 170])),
            const Bone(width: 60, height: 22, radius: 100),
            if (showEdit) const Bone(width: 36, height: 36, radius: 12),
          ],
        ),
        const SizedBox(
          width: double.infinity,
          child: Bone(height: 70, radius: 14, strength: .5),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Column(
                spacing: 17.h,
                children: const [_IconLine(180), _IconLine(150)],
              ),
            ),
            if (showAmount) const Bone(width: 40, height: 14),
          ],
        ),
        if (showButtons) const _Buttons(),
      ],
    );
  }
}

/// Mirrors WithdrawalRequestTile.
class WithdrawalSkeleton extends StatelessWidget {
  const WithdrawalSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const _Card(
      children: [
        Row(
          children: [
            Expanded(child: _Lines([120, 170])),
            Bone(width: 70, height: 22, radius: 100),
          ],
        ),
        SizedBox(
          width: double.infinity,
          child: Bone(height: 156, radius: 14, strength: .5),
        ),
        _IconLine(170),
        _Buttons(),
      ],
    );
  }
}

/// Mirrors UsersTile.
class UserSkeleton extends StatelessWidget {
  const UserSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return _Card(
      children: [
        Row(
          spacing: 16.w,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Bone(width: 40, height: 40, radius: 100),
            Expanded(
              child: Column(
                spacing: 10.h,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _Lines([110, 170, 120]),
                  Row(
                    spacing: 16.w,
                    children: const [
                      Bone(width: 44, height: 20, radius: 100),
                      Bone(width: 110),
                    ],
                  ),
                ],
              ),
            ),
            const Bone(width: 6, height: 20),
          ],
        ),
        const SizedBox(width: double.infinity, child: Bone(height: 1)),
        const SizedBox(
          width: double.infinity,
          child: Bone(height: 54, radius: 14, strength: .5),
        ),
      ],
    );
  }
}

/// Mirrors AdminTile.
class AdminSkeleton extends StatelessWidget {
  const AdminSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const _Card(
      spacing: 14,
      children: [
        Row(
          children: [
            Expanded(child: _IconLine(120)),
            Bone(width: 50, height: 22, radius: 100),
          ],
        ),
        _Lines([60, 140]),
        _Lines([40, 190]),
        _Lines([34, 90]),
        _IconLine(140),
      ],
    );
  }
}

/// Mirrors the bar and line charts on the Reports page.
class ChartSkeleton extends StatelessWidget {
  const ChartSkeleton({super.key});

  static const _bars = [70.0, 130.0, 95.0, 50.0, 110.0, 80.0];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 200.h,
      child: Shimmer(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            for (final bar in _bars)
              Column(
                spacing: 10.h,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Bone(width: 22, height: bar, radius: 4),
                  const Bone(width: 22, height: 10),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

/// Mirrors the Top Performers rows on the Reports page.
class PerformersSkeleton extends StatelessWidget {
  const PerformersSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer(
      child: Column(
        spacing: 28.h,
        children: [
          for (var i = 0; i < 3; i++)
            Row(
              spacing: 12.w,
              children: const [
                Bone(width: 36, height: 36, radius: 100),
                Expanded(child: _Lines([120, 160])),
                Bone(width: 44, height: 14),
              ],
            ),
        ],
      ),
    );
  }
}
