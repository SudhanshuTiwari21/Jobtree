import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../app_responsive.dart';
import '../../theme/jobtree_theme.dart';

/// Elevated card with subtle press feedback - use across lists and profile rows.
class JobtreeCard extends StatefulWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;
  final bool animateIn;
  final int animateDelayMs;
  final Color? borderColor;
  final bool showShadow;

  const JobtreeCard({
    super.key,
    required this.child,
    this.padding,
    this.onTap,
    this.animateIn = false,
    this.animateDelayMs = 0,
    this.borderColor,
    this.showShadow = true,
  });

  @override
  State<JobtreeCard> createState() => _JobtreeCardState();
}

class _JobtreeCardState extends State<JobtreeCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final pad = widget.padding ?? AppResponsive.cardPaddingInsets(context);
    final decoration = BoxDecoration(
      color: JobtreeColors.card,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(
        color: widget.borderColor ?? JobtreeColors.border,
        width: 1,
      ),
      boxShadow: widget.showShadow
          ? [
              BoxShadow(
                color: JobtreeColors.primary.withValues(alpha: 0.06),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ]
          : null,
    );

    Widget card = AnimatedScale(
      scale: _pressed ? 0.985 : 1.0,
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOutCubic,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        padding: pad,
        decoration: decoration,
        child: widget.child,
      ),
    );

    if (widget.onTap != null) {
      card = Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: widget.onTap,
          onHighlightChanged: (v) => setState(() => _pressed = v),
          borderRadius: BorderRadius.circular(16),
          splashColor: JobtreeColors.primary.withValues(alpha: 0.08),
          highlightColor: JobtreeColors.primary.withValues(alpha: 0.04),
          child: card,
        ),
      );
    }

    if (widget.animateIn) {
      card = card
          .animate(delay: Duration(milliseconds: widget.animateDelayMs))
          .fadeIn(duration: 320.ms, curve: Curves.easeOut)
          .slideY(begin: 0.04, end: 0, duration: 320.ms, curve: Curves.easeOutCubic);
    }

    return card;
  }
}
