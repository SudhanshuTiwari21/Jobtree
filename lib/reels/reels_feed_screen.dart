import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import 'reel_models.dart';
import 'reel_video_player.dart';
import 'reels_api.dart';
import 'reel_composer_screen.dart';
import 'saved_reels_screen.dart';

/// Instagram-Reels-style vertical feed shared by seekers and owners.
///
/// [onAuthorTap] lets the host (main.dart) decide what opening an author does -
/// e.g. an owner connects + opens the seeker's profile to hire/chat/schedule.
class ReelsFeedScreen extends StatefulWidget {
  final bool isSalonOwner;
  final String languageCode; // 'hi' | 'en'
  final Future<void> Function(BuildContext context, Reel reel)? onAuthorTap;
  final String? focusReelId;

  const ReelsFeedScreen({
    super.key,
    required this.isSalonOwner,
    required this.languageCode,
    this.onAuthorTap,
    this.focusReelId,
  });

  @override
  State<ReelsFeedScreen> createState() => _ReelsFeedScreenState();
}

class _ReelsFeedScreenState extends State<ReelsFeedScreen> {
  final ReelsApi _api = ReelsApi();
  final PageController _pageController = PageController();
  final List<Reel> _reels = [];

  bool _loading = true;
  bool _loadingMore = false;
  bool _hasMore = true;
  int _offset = 0;
  int _currentPage = 0;
  bool _muted = false;

  bool get _hi => widget.languageCode == 'hi';
  String _t(String en, String hi) => _hi ? hi : en;

  @override
  void initState() {
    super.initState();
    _loadInitial();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _loadInitial() async {
    setState(() => _loading = true);
    final page = await _api.getFeed(limit: 8, offset: 0);
    if (!mounted) return;

    var items = List<Reel>.from(page.items);
    if (widget.focusReelId != null && widget.focusReelId!.isNotEmpty) {
      final exists = items.any((r) => r.id == widget.focusReelId);
      if (!exists) {
        final focused = await _api.getReelById(widget.focusReelId!);
        if (focused != null) items.insert(0, focused);
      }
    }

    setState(() {
      _reels
        ..clear()
        ..addAll(items);
      _offset = page.nextOffset;
      _hasMore = page.hasMore;
      _loading = false;
      if (widget.focusReelId != null) {
        final idx = _reels.indexWhere((r) => r.id == widget.focusReelId);
        _currentPage = idx >= 0 ? idx : 0;
      } else {
        _currentPage = 0;
      }
    });

    if (_reels.isNotEmpty) {
      _api.recordView(_reels[_currentPage].id);
      if (widget.focusReelId != null && _currentPage > 0) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (_pageController.hasClients) {
            _pageController.jumpToPage(_currentPage);
          }
        });
      }
    }
  }

  void _openSaved() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SavedReelsScreen(
          languageCode: widget.languageCode,
          isSalonOwner: widget.isSalonOwner,
          onAuthorTap: widget.onAuthorTap,
        ),
      ),
    );
  }

  Future<void> _loadMore() async {
    if (_loadingMore || !_hasMore) return;
    _loadingMore = true;
    final page = await _api.getFeed(limit: 8, offset: _offset);
    if (!mounted) {
      _loadingMore = false;
      return;
    }
    setState(() {
      _reels.addAll(page.items);
      _offset = page.nextOffset;
      _hasMore = page.hasMore;
    });
    _loadingMore = false;
  }

  void _onPageChanged(int index) {
    setState(() => _currentPage = index);
    if (index < _reels.length) _api.recordView(_reels[index].id);
    if (index >= _reels.length - 3) _loadMore();
  }

  Future<void> _toggleLike(Reel reel) async {
    setState(() {
      reel.isLiked = !reel.isLiked;
      reel.likeCount += reel.isLiked ? 1 : -1;
      if (reel.likeCount < 0) reel.likeCount = 0;
    });
    await _api.setLike(reel.id, reel.isLiked);
  }

  Future<void> _toggleSave(Reel reel) async {
    setState(() => reel.isSaved = !reel.isSaved);
    final saved = await _api.toggleSave(reel.id);
    if (mounted && saved != reel.isSaved) setState(() => reel.isSaved = saved);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(reel.isSaved ? _t('Saved', 'सेव किया') : _t('Removed', 'हटाया')),
          duration: const Duration(seconds: 1),
        ),
      );
    }
  }

  Future<void> _share(Reel reel) async {
    final who = reel.author.name;
    await Share.share(_t('Check out $who on Jobtree', 'Jobtree पर $who का काम देखें'));
    _api.share(reel.id);
  }

  Future<void> _openComposer() async {
    final created = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => ReelComposerScreen(languageCode: widget.languageCode)),
    );
    if (created == true) _loadInitial();
  }

  void _openComments(Reel reel) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _ReelCommentsSheet(reel: reel, api: _api, hi: _hi),
    ).then((_) {
      if (mounted) setState(() {});
    });
  }

  void _openMore(Reel reel) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF1C1C1E),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 8),
            if (reel.isMine)
              ListTile(
                leading: const Icon(Icons.delete_outline, color: Colors.redAccent),
                title: Text(_t('Delete reel', 'रील हटाएँ'), style: const TextStyle(color: Colors.white)),
                onTap: () async {
                  Navigator.pop(ctx);
                  final ok = await _api.deleteReel(reel.id);
                  if (ok && mounted) {
                    setState(() => _reels.removeWhere((r) => r.id == reel.id));
                  }
                },
              )
            else ...[
              ListTile(
                leading: const Icon(Icons.flag_outlined, color: Colors.white),
                title: Text(_t('Report', 'रिपोर्ट करें'), style: const TextStyle(color: Colors.white)),
                onTap: () {
                  Navigator.pop(ctx);
                  _openReport(reel);
                },
              ),
              ListTile(
                leading: const Icon(Icons.share_outlined, color: Colors.white),
                title: Text(_t('Share', 'शेयर करें'), style: const TextStyle(color: Colors.white)),
                onTap: () {
                  Navigator.pop(ctx);
                  _share(reel);
                },
              ),
            ],
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  void _openReport(Reel reel) {
    const reasons = <String, Map<String, String>>{
      'spam': {'en': 'Spam or misleading', 'hi': 'स्पैम या भ्रामक'},
      'nudity': {'en': 'Nudity or sexual content', 'hi': 'अश्लील सामग्री'},
      'violence': {'en': 'Violence', 'hi': 'हिंसा'},
      'hate': {'en': 'Hate speech', 'hi': 'नफ़रत भरी बातें'},
      'scam': {'en': 'Scam or fraud', 'hi': 'धोखाधड़ी'},
      'harassment': {'en': 'Harassment or bullying', 'hi': 'उत्पीड़न'},
      'false_info': {'en': 'False information', 'hi': 'गलत जानकारी'},
      'other': {'en': 'Something else', 'hi': 'कुछ और'},
    };
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF1C1C1E),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            Text(_t('Report this reel', 'इस रील की रिपोर्ट करें'),
                style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
            const Divider(color: Colors.white12, height: 20),
            ...reasons.entries.map(
              (e) => ListTile(
                title: Text(e.value[_hi ? 'hi' : 'en']!, style: const TextStyle(color: Colors.white)),
                onTap: () async {
                  Navigator.pop(ctx);
                  await _api.report(reel.id, e.key);
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(_t('Thanks - we\'ll review this.', 'धन्यवाद - हम इसकी समीक्षा करेंगे।'))),
                    );
                  }
                },
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          if (_loading)
            const Center(child: CircularProgressIndicator(color: Colors.white))
          else if (_reels.isEmpty)
            _buildEmptyState()
          else
            PageView.builder(
              controller: _pageController,
              scrollDirection: Axis.vertical,
              itemCount: _reels.length,
              onPageChanged: _onPageChanged,
              itemBuilder: (context, index) {
                final reel = _reels[index];
                return ReelSlide(
                  reel: reel,
                  isActive: index == _currentPage,
                  muted: _muted,
                  hi: _hi,
                  isSalonOwner: widget.isSalonOwner,
                  onToggleMute: () => setState(() => _muted = !_muted),
                  onLike: () => _toggleLike(reel),
                  onComment: () => _openComments(reel),
                  onShare: () => _share(reel),
                  onSave: () => _toggleSave(reel),
                  onMore: () => _openMore(reel),
                  onAuthorTap: () => widget.onAuthorTap?.call(context, reel),
                );
              },
            ),
          // Top bar
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  Text(
                    _t('Reels', 'रील्स'),
                    style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: _openSaved,
                    icon: const Icon(Icons.bookmark_outline, color: Colors.white, size: 26),
                    tooltip: _t('Saved', 'सेव'),
                  ),
                  IconButton(
                    onPressed: () => setState(() => _muted = !_muted),
                    icon: Icon(_muted ? Icons.volume_off_rounded : Icons.volume_up_rounded, color: Colors.white),
                  ),
                  IconButton(
                    onPressed: _openComposer,
                    icon: const Icon(Icons.add_box_outlined, color: Colors.white, size: 28),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.movie_creation_outlined, color: Colors.white38, size: 72),
            const SizedBox(height: 16),
            Text(
              _t('No reels yet', 'अभी कोई रील नहीं'),
              style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              _t('Share your work and get discovered.', 'अपना काम शेयर करें और पहचान पाएँ।'),
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white54, fontSize: 14),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _openComposer,
              icon: const Icon(Icons.add),
              label: Text(_t('Create a reel', 'रील बनाएँ')),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF3D3D7B),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Single reel page (media + overlays + action rail) - shared with profile viewer
// ---------------------------------------------------------------------------
class ReelSlide extends StatelessWidget {
  final Reel reel;
  final bool isActive;
  final bool muted;
  final bool hi;
  final bool isSalonOwner;
  final VoidCallback onToggleMute;
  final VoidCallback onLike;
  final VoidCallback onComment;
  final VoidCallback onShare;
  final VoidCallback onSave;
  final VoidCallback onMore;
  final VoidCallback onAuthorTap;

  const ReelSlide({
    required this.reel,
    required this.isActive,
    required this.muted,
    required this.hi,
    required this.isSalonOwner,
    required this.onToggleMute,
    required this.onLike,
    required this.onComment,
    required this.onShare,
    required this.onSave,
    required this.onMore,
    required this.onAuthorTap,
  });

  String _t(String en, String hiText) => hi ? hiText : en;

  @override
  Widget build(BuildContext context) {
    final showHireCta = isSalonOwner && reel.author.isSeeker;
    return GestureDetector(
      onDoubleTap: onLike,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ReelMediaView(reel: reel, isActive: isActive, muted: muted, onToggleMute: onToggleMute),
          // Bottom gradient for legibility
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.center,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, Colors.black54, Colors.black87],
              ),
            ),
          ),
          // Left: author + caption
          Positioned(
            left: 14,
            right: 84,
            bottom: 22,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                GestureDetector(
                  onTap: onAuthorTap,
                  child: Row(
                    children: [
                      _ReelFeedAvatar(seed: reel.author.name, imageUrl: reel.author.avatarUrl, size: 40),
                      const SizedBox(width: 10),
                      Flexible(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    reel.author.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700),
                                  ),
                                ),
                                if (reel.author.verified)
                                  const Padding(
                                    padding: EdgeInsets.only(left: 4),
                                    child: Icon(Icons.verified, color: Colors.lightBlueAccent, size: 15),
                                  ),
                              ],
                            ),
                            if ((reel.author.role ?? '').isNotEmpty || (reel.author.city ?? '').isNotEmpty)
                              Text(
                                [reel.author.role, reel.author.city].where((e) => (e ?? '').isNotEmpty).join(' · '),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(color: Colors.white70, fontSize: 12),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                if (reel.caption.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(
                    reel.caption,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white, fontSize: 14, height: 1.3),
                  ),
                ],
                if (showHireCta) ...[
                  const SizedBox(height: 12),
                  GestureDetector(
                    onTap: onAuthorTap,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(colors: [Color(0xFF7B5BFF), Color(0xFF3D3D7B)]),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.work_outline, color: Colors.white, size: 16),
                          const SizedBox(width: 6),
                          Text(
                            _t('View profile & hire', 'प्रोफ़ाइल देखें व हायर करें'),
                            style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          // Right: action rail
          Positioned(
            right: 10,
            bottom: 22,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _RailButton(
                  icon: reel.isLiked ? Icons.favorite : Icons.favorite_border,
                  color: reel.isLiked ? Colors.redAccent : Colors.white,
                  label: _count(reel.likeCount),
                  onTap: onLike,
                ),
                const SizedBox(height: 18),
                _RailButton(icon: Icons.mode_comment_outlined, label: _count(reel.commentCount), onTap: onComment),
                const SizedBox(height: 18),
                _RailButton(icon: Icons.send_outlined, label: _count(reel.shareCount), onTap: onShare),
                const SizedBox(height: 18),
                _RailButton(
                  icon: reel.isSaved ? Icons.bookmark : Icons.bookmark_border,
                  label: _t('Save', 'सेव'),
                  onTap: onSave,
                ),
                const SizedBox(height: 18),
                _RailButton(icon: Icons.more_horiz, label: '', onTap: onMore),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _count(int n) {
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return '$n';
  }
}

class _RailButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _RailButton({required this.icon, required this.label, this.color = Colors.white, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 30, shadows: const [Shadow(color: Colors.black54, blurRadius: 6)]),
          if (label.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(label, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
            ),
        ],
      ),
    );
  }
}

class _ReelFeedAvatar extends StatelessWidget {
  final String seed;
  final String? imageUrl;
  final double size;

  const _ReelFeedAvatar({required this.seed, this.imageUrl, this.size = 40});

  String get _initials {
    final n = seed.trim();
    if (n.isEmpty) return '?';
    final words = n.split(RegExp(r'\s+'));
    if (words.length == 1) return words.first.characters.take(1).toString().toUpperCase();
    return (words[0].characters.take(1).toString() + words[1].characters.take(1).toString()).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final inner = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(colors: [Color(0xFF6D6DC8), Color(0xFF3D3D7B)]),
      ),
      child: Text(_initials, style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: size * 0.4)),
    );
    Widget avatar = inner;
    if (imageUrl != null && imageUrl!.isNotEmpty) {
      avatar = ClipOval(
        child: Image.network(imageUrl!, width: size, height: size, fit: BoxFit.cover, errorBuilder: (_, __, ___) => inner),
      );
    }
    return Container(
      padding: const EdgeInsets.all(2),
      decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.white),
      child: avatar,
    );
  }
}

// ---------------------------------------------------------------------------
// Comments bottom sheet
// ---------------------------------------------------------------------------
class _ReelCommentsSheet extends StatefulWidget {
  final Reel reel;
  final ReelsApi api;
  final bool hi;

  const _ReelCommentsSheet({required this.reel, required this.api, required this.hi});

  @override
  State<_ReelCommentsSheet> createState() => _ReelCommentsSheetState();
}

class _ReelCommentsSheetState extends State<_ReelCommentsSheet> {
  final TextEditingController _input = TextEditingController();
  final List<ReelComment> _comments = [];
  bool _loading = true;
  bool _sending = false;

  String _t(String en, String hiText) => widget.hi ? hiText : en;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final list = await widget.api.listComments(widget.reel.id);
    if (!mounted) return;
    setState(() {
      _comments
        ..clear()
        ..addAll(list);
      _loading = false;
    });
  }

  Future<void> _send() async {
    final text = _input.text.trim();
    if (text.isEmpty || _sending) return;
    setState(() => _sending = true);
    final c = await widget.api.addComment(widget.reel.id, text);
    if (!mounted) return;
    setState(() {
      _sending = false;
      if (c != null) {
        _comments.insert(0, c);
        widget.reel.commentCount += 1;
        _input.clear();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              const SizedBox(height: 10),
              Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2))),
              const SizedBox(height: 10),
              Text(_t('Comments', 'टिप्पणियाँ'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              const Divider(height: 20),
              Expanded(
                child: _loading
                    ? const Center(child: CircularProgressIndicator())
                    : _comments.isEmpty
                        ? Center(
                            child: Text(_t('No comments yet', 'अभी कोई टिप्पणी नहीं'),
                                style: TextStyle(color: Colors.grey.shade500)),
                          )
                        : ListView.builder(
                            controller: scrollController,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            itemCount: _comments.length,
                            itemBuilder: (context, i) {
                              final c = _comments[i];
                              return Padding(
                                padding: const EdgeInsets.symmetric(vertical: 8),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _ReelFeedAvatar(seed: c.author.name, imageUrl: c.author.avatarUrl, size: 34),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(c.author.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                                          const SizedBox(height: 2),
                                          Text(c.body, style: const TextStyle(fontSize: 14, height: 1.3)),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
              ),
              Padding(
                padding: EdgeInsets.only(left: 12, right: 12, top: 6, bottom: 10 + bottomInset),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _input,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: InputDecoration(
                          hintText: _t('Add a comment…', 'टिप्पणी जोड़ें…'),
                          filled: true,
                          fillColor: const Color(0xFFF0F0F3),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        ),
                        onSubmitted: (_) => _send(),
                      ),
                    ),
                    IconButton(
                      onPressed: _sending ? null : _send,
                      icon: const Icon(Icons.send_rounded, color: Color(0xFF3D3D7B)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
