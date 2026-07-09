import 'package:flutter/material.dart';

import 'reel_models.dart';
import 'reels_api.dart';
import 'reels_feed_screen.dart';

/// Instagram-style saved reels collection — grid of bookmarked posts.
class SavedReelsScreen extends StatefulWidget {
  final String languageCode;
  final bool isSalonOwner;
  final Future<void> Function(BuildContext context, Reel reel)? onAuthorTap;

  const SavedReelsScreen({
    super.key,
    required this.languageCode,
    required this.isSalonOwner,
    this.onAuthorTap,
  });

  @override
  State<SavedReelsScreen> createState() => _SavedReelsScreenState();
}

class _SavedReelsScreenState extends State<SavedReelsScreen> {
  final ReelsApi _api = ReelsApi();
  List<Reel> _reels = [];
  bool _loading = true;

  bool get _hi => widget.languageCode == 'hi';
  String _t(String en, String hi) => _hi ? hi : en;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final items = await _api.getSavedReels();
    if (!mounted) return;
    setState(() {
      _reels = items;
      _loading = false;
    });
  }

  void _openReel(int index) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => _SavedReelViewer(
          reels: _reels,
          initialIndex: index,
          languageCode: widget.languageCode,
          isSalonOwner: widget.isSalonOwner,
          onAuthorTap: widget.onAuthorTap,
          api: _api,
          onUnsaved: (reel) {
            setState(() => _reels.removeWhere((r) => r.id == reel.id));
          },
        ),
      ),
    ).then((_) => _load());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF121A2C),
        title: Text(_t('Saved reels', 'सेव की गई रील्स'), style: const TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _reels.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.bookmark_border, size: 64, color: Colors.grey.shade300),
                        const SizedBox(height: 16),
                        Text(
                          _t('No saved reels yet', 'अभी कोई सेव रील नहीं'),
                          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _t('Tap the bookmark on any reel to save it here.', 'किसी भी रील पर बुकमार्क टैप करें।'),
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                        ),
                      ],
                    ),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _load,
                  child: GridView.builder(
                    padding: const EdgeInsets.all(2),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      crossAxisSpacing: 2,
                      mainAxisSpacing: 2,
                      childAspectRatio: 9 / 12,
                    ),
                    itemCount: _reels.length,
                    itemBuilder: (context, i) {
                      final reel = _reels[i];
                      return GestureDetector(
                        onTap: () => _openReel(i),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            reel.isVideo
                                ? (reel.thumbnailUrl != null
                                    ? Image.network(reel.thumbnailUrl!, fit: BoxFit.cover)
                                    : ColoredBox(
                                        color: Colors.grey.shade300,
                                        child: const Icon(Icons.play_circle_outline, size: 36),
                                      ))
                                : Image.network(reel.mediaUrl, fit: BoxFit.cover),
                            if (reel.isVideo)
                              const Positioned(
                                top: 6,
                                right: 6,
                                child: Icon(Icons.play_arrow_rounded, color: Colors.white, size: 20),
                              ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}

/// Vertical viewer for saved reels with full interaction rail.
class _SavedReelViewer extends StatefulWidget {
  final List<Reel> reels;
  final int initialIndex;
  final String languageCode;
  final bool isSalonOwner;
  final ReelsApi api;
  final Future<void> Function(BuildContext context, Reel reel)? onAuthorTap;
  final void Function(Reel reel)? onUnsaved;

  const _SavedReelViewer({
    required this.reels,
    required this.initialIndex,
    required this.languageCode,
    required this.isSalonOwner,
    required this.api,
    this.onAuthorTap,
    this.onUnsaved,
  });

  @override
  State<_SavedReelViewer> createState() => _SavedReelViewerState();
}

class _SavedReelViewerState extends State<_SavedReelViewer> {
  late final PageController _controller;
  late int _currentPage;
  bool _muted = false;

  bool get _hi => widget.languageCode == 'hi';
  String _t(String en, String hi) => _hi ? hi : en;

  @override
  void initState() {
    super.initState();
    _currentPage = widget.initialIndex;
    _controller = PageController(initialPage: widget.initialIndex);
    if (widget.reels.isNotEmpty) widget.api.recordView(widget.reels[_currentPage].id);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _toggleLike(Reel reel) async {
    setState(() {
      reel.isLiked = !reel.isLiked;
      reel.likeCount += reel.isLiked ? 1 : -1;
      if (reel.likeCount < 0) reel.likeCount = 0;
    });
    await widget.api.setLike(reel.id, reel.isLiked);
  }

  Future<void> _toggleSave(Reel reel) async {
    final wasSaved = reel.isSaved;
    setState(() => reel.isSaved = false);
    final saved = await widget.api.toggleSave(reel.id);
    if (!mounted) return;
    if (!saved && wasSaved) {
      widget.onUnsaved?.call(reel);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_t('Removed from saved', 'सेव से हटाया'))),
      );
      if (widget.reels.length <= 1) {
        Navigator.of(context).pop();
      } else {
        setState(() {});
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          PageView.builder(
            controller: _controller,
            scrollDirection: Axis.vertical,
            itemCount: widget.reels.length,
            onPageChanged: (i) {
              setState(() => _currentPage = i);
              widget.api.recordView(widget.reels[i].id);
            },
            itemBuilder: (context, index) {
              final reel = widget.reels[index];
              return ReelSlide(
                reel: reel,
                isActive: index == _currentPage,
                muted: _muted,
                hi: _hi,
                isSalonOwner: widget.isSalonOwner,
                onToggleMute: () => setState(() => _muted = !_muted),
                onLike: () => _toggleLike(reel),
                onComment: () {},
                onShare: () {},
                onSave: () => _toggleSave(reel),
                onMore: () {},
                onAuthorTap: () => widget.onAuthorTap?.call(context, reel),
              );
            },
          ),
          SafeArea(
            child: IconButton(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.arrow_back, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
