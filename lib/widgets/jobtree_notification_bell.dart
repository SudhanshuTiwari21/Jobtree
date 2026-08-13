import 'package:flutter/material.dart';

/// Notification bell: grey+static when empty; red+badge+shake+flash label when unread.
/// Flash text only when [isScrolling] is false.
class JobtreeNotificationBell extends StatefulWidget {
  final int unreadCount;
  final bool isScrolling;
  final String flashLabel;
  final VoidCallback onTap;
  final Color idleColor;
  final Color activeColor;

  const JobtreeNotificationBell({
    super.key,
    required this.unreadCount,
    required this.onTap,
    required this.flashLabel,
    this.isScrolling = false,
    this.idleColor = const Color(0xFF6B7280),
    this.activeColor = const Color(0xFFEF4444),
  });

  @override
  State<JobtreeNotificationBell> createState() => _JobtreeNotificationBellState();
}

class _JobtreeNotificationBellState extends State<JobtreeNotificationBell>
    with TickerProviderStateMixin {
  late final AnimationController _shake;
  late final AnimationController _flash;
  late final Animation<double> _shakeAnim;
  late final Animation<double> _flashOpacity;

  bool get _hasUnread => widget.unreadCount > 0;

  @override
  void initState() {
    super.initState();
    _shake = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
    _flash = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600));
    _shakeAnim = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0, end: -0.18), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -0.18, end: 0.18), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 0.18, end: -0.12), weight: 2),
      TweenSequenceItem(tween: Tween(begin: -0.12, end: 0.08), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 0.08, end: 0), weight: 1),
    ]).animate(CurvedAnimation(parent: _shake, curve: Curves.easeInOut));
    _flashOpacity = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0, end: 1), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 1, end: 1), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 1, end: 0), weight: 1),
    ]).animate(CurvedAnimation(parent: _flash, curve: Curves.easeInOut));
    _syncAnimations();
  }

  @override
  void didUpdateWidget(covariant JobtreeNotificationBell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.unreadCount != widget.unreadCount ||
        oldWidget.isScrolling != widget.isScrolling) {
      _syncAnimations();
    }
  }

  void _syncAnimations() {
    if (!_hasUnread) {
      _shake.stop();
      _shake.value = 0;
      _flash.stop();
      _flash.value = 0;
      return;
    }
    // While scrolling: freeze bell + hide flash text
    if (widget.isScrolling) {
      _shake.stop();
      _shake.value = 0;
      _flash.stop();
      _flash.value = 0;
      return;
    }
    if (!_shake.isAnimating) {
      _shake.repeat();
    }
    if (!_flash.isAnimating) {
      _flash.repeat();
    }
  }

  @override
  void dispose() {
    _shake.dispose();
    _flash.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final countLabel = widget.unreadCount > 99 ? '99+' : '${widget.unreadCount}';
    return SizedBox(
      width: 56,
      height: 52,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          if (_hasUnread)
            Positioned(
              top: 0,
              child: FadeTransition(
                opacity: _flashOpacity,
                child: Text(
                  widget.flashLabel,
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    color: widget.activeColor,
                  ),
                ),
              ),
            ),
          Positioned(
            bottom: 0,
            child: IconButton(
              onPressed: widget.onTap,
              icon: AnimatedBuilder(
                animation: _shake,
                builder: (context, child) {
                  return Transform.rotate(
                    angle: _hasUnread ? _shakeAnim.value : 0,
                    child: child,
                  );
                },
                child: Badge(
                  isLabelVisible: _hasUnread,
                  backgroundColor: widget.activeColor,
                  label: Text(
                    countLabel,
                    style: const TextStyle(fontSize: 10, color: Colors.white, fontWeight: FontWeight.w700),
                  ),
                  child: Icon(
                    Icons.notifications_outlined,
                    color: _hasUnread ? widget.activeColor : widget.idleColor,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
