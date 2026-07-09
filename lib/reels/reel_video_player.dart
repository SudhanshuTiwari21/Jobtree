import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import 'reel_models.dart';

/// Full-bleed media view for a single reel. Videos autoplay/loop while [isActive]
/// and pause otherwise; a tap toggles play/pause. Images are shown as cover.
class ReelMediaView extends StatefulWidget {
  final Reel reel;
  final bool isActive;
  final bool muted;
  final VoidCallback? onToggleMute;

  const ReelMediaView({
    super.key,
    required this.reel,
    required this.isActive,
    this.muted = false,
    this.onToggleMute,
  });

  @override
  State<ReelMediaView> createState() => _ReelMediaViewState();
}

class _ReelMediaViewState extends State<ReelMediaView> {
  VideoPlayerController? _controller;
  bool _initialized = false;
  bool _manuallyPaused = false;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    if (widget.reel.isVideo) _initVideo();
  }

  Future<void> _initVideo() async {
    try {
      final c = VideoPlayerController.networkUrl(Uri.parse(widget.reel.mediaUrl));
      _controller = c;
      await c.initialize();
      await c.setLooping(true);
      await c.setVolume(widget.muted ? 0 : 1);
      if (!mounted) {
        c.dispose();
        return;
      }
      setState(() => _initialized = true);
      if (widget.isActive) c.play();
    } catch (_) {
      if (mounted) setState(() => _hasError = true);
    }
  }

  @override
  void didUpdateWidget(covariant ReelMediaView oldWidget) {
    super.didUpdateWidget(oldWidget);
    final c = _controller;
    if (c == null || !_initialized) return;
    if (widget.muted != oldWidget.muted) c.setVolume(widget.muted ? 0 : 1);
    if (widget.isActive && !_manuallyPaused) {
      if (!c.value.isPlaying) c.play();
    } else {
      if (c.value.isPlaying) c.pause();
      if (!widget.isActive) {
        _manuallyPaused = false;
        c.seekTo(Duration.zero);
      }
    }
  }

  void _togglePlay() {
    final c = _controller;
    if (c == null || !_initialized) return;
    setState(() {
      if (c.value.isPlaying) {
        c.pause();
        _manuallyPaused = true;
      } else {
        c.play();
        _manuallyPaused = false;
      }
    });
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.reel.isVideo) {
      return SizedBox.expand(
        child: Image.network(
          widget.reel.mediaUrl,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => const ColoredBox(
            color: Colors.black,
            child: Center(child: Icon(Icons.broken_image_outlined, color: Colors.white54, size: 48)),
          ),
        ),
      );
    }
    if (_hasError) {
      return const ColoredBox(
        color: Colors.black,
        child: Center(child: Icon(Icons.videocam_off, color: Colors.white54, size: 48)),
      );
    }
    if (!_initialized || _controller == null) {
      return Stack(
        fit: StackFit.expand,
        children: [
          if (widget.reel.thumbnailUrl != null)
            Image.network(widget.reel.thumbnailUrl!, fit: BoxFit.cover)
          else
            const ColoredBox(color: Colors.black),
          const Center(
            child: SizedBox(width: 34, height: 34, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white70)),
          ),
        ],
      );
    }

    final c = _controller!;
    return GestureDetector(
      onTap: _togglePlay,
      child: Stack(
        fit: StackFit.expand,
        children: [
          FittedBox(
            fit: BoxFit.cover,
            clipBehavior: Clip.hardEdge,
            child: SizedBox(
              width: c.value.size.width,
              height: c.value.size.height,
              child: VideoPlayer(c),
            ),
          ),
          if (_manuallyPaused)
            const Center(
              child: Icon(Icons.play_arrow_rounded, color: Colors.white70, size: 72),
            ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: VideoProgressIndicator(
              c,
              allowScrubbing: false,
              padding: EdgeInsets.zero,
              colors: const VideoProgressColors(
                playedColor: Colors.white,
                bufferedColor: Colors.white24,
                backgroundColor: Colors.white10,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
