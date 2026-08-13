import 'package:flutter/material.dart';

import 'reel_models.dart';
import 'reels_api.dart';
import 'reels_feed_screen.dart';

/// Instagram-style author profile: header stats + 3-column reel grid.
///
/// Owners viewing a seeker get Connect / Chat / Schedule actions via [onOwnerHire].
class ReelAuthorProfileScreen extends StatefulWidget {
  final ReelAuthor author;
  final bool isSalonOwner;
  final String languageCode;
  final Future<void> Function(BuildContext context, ReelAuthor author, String applicationId)? onOwnerHire;

  const ReelAuthorProfileScreen({
    super.key,
    required this.author,
    required this.isSalonOwner,
    required this.languageCode,
    this.onOwnerHire,
  });

  @override
  State<ReelAuthorProfileScreen> createState() => _ReelAuthorProfileScreenState();
}

class _ReelAuthorProfileScreenState extends State<ReelAuthorProfileScreen> {
  final ReelsApi _api = ReelsApi();
  List<Reel> _reels = [];
  bool _loading = true;
  bool _connecting = false;

  bool get _hi => widget.languageCode == 'hi';
  String _t(String en, String hi) => _hi ? hi : en;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final items = await _api.getAuthorReels(widget.author.type, widget.author.id);
    if (!mounted) return;
    setState(() {
      _reels = items;
      _loading = false;
    });
  }

  int get _totalLikes => _reels.fold<int>(0, (sum, r) => sum + r.likeCount);

  Future<void> _ownerConnect() async {
    if (!widget.author.isSeeker || widget.onOwnerHire == null) return;
    setState(() => _connecting = true);
    try {
      final appId = await _api.connectToSeeker(widget.author.id);
      if (!mounted) return;
      setState(() => _connecting = false);
      if (appId != null) {
        await widget.onOwnerHire!(context, widget.author, appId);
      }
    } on ReelsApiException catch (e) {
      if (!mounted) return;
      setState(() => _connecting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.code == 'NO_ACTIVE_JOB'
              ? _t('Post a job first to connect with candidates.', 'कनेक्ट करने के लिए पहले जॉब पोस्ट करें।')
              : e.message),
          backgroundColor: Colors.orange,
        ),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _connecting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_t('Could not connect', 'कनेक्ट नहीं हो सका'))),
      );
    }
  }

  void _openReelAt(int index) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => _AuthorReelViewer(
          reels: _reels,
          initialIndex: index,
          languageCode: widget.languageCode,
          isSalonOwner: widget.isSalonOwner,
          onOwnerHire: widget.onOwnerHire,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final showHire = widget.isSalonOwner && widget.author.isSeeker && widget.onOwnerHire != null;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF121A2C),
        title: Text(
          widget.author.name,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 17),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : CustomScrollView(
              slivers: [
                SliverToBoxAdapter(child: _buildHeader(showHire)),
                if (_reels.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: Text(
                        _t('No posts yet', 'अभी कोई पोस्ट नहीं'),
                        style: TextStyle(color: Colors.grey.shade500),
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.all(2),
                    sliver: SliverGrid(
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        crossAxisSpacing: 2,
                        mainAxisSpacing: 2,
                        childAspectRatio: 9 / 12,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (context, i) {
                          final reel = _reels[i];
                          return GestureDetector(
                            onTap: () => _openReelAt(i),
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
                                    child: Icon(Icons.play_arrow_rounded, color: Colors.white, size: 18),
                                  ),
                                if (reel.likeCount > 0)
                                  Positioned(
                                    bottom: 4,
                                    left: 6,
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(Icons.favorite, color: Colors.white, size: 12),
                                        const SizedBox(width: 2),
                                        Text(
                                          '${reel.likeCount}',
                                          style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600),
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                          );
                        },
                        childCount: _reels.length,
                      ),
                    ),
                  ),
              ],
            ),
    );
  }

  Widget _buildHeader(bool showHire) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _ProfileAvatar(author: widget.author, size: 86),
              const SizedBox(width: 22),
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _stat('${_reels.length}', _t('Posts', 'पोस्ट')),
                    _stat('$_totalLikes', _t('Likes', 'लाइक्स')),
                    _stat(widget.author.city ?? '-', _t('City', 'शहर'), small: true),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Flexible(
                child: Text(
                  widget.author.name,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
              ),
              if (widget.author.verified)
                const Padding(
                  padding: EdgeInsets.only(left: 4),
                  child: Icon(Icons.verified, color: Color(0xFF1565C0), size: 18),
                ),
            ],
          ),
          if ((widget.author.role ?? '').isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                widget.author.role!,
                style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
              ),
            ),
          if (showHire) ...[
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: ElevatedButton(
                onPressed: _connecting ? null : _ownerConnect,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF3D3D7B),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  elevation: 0,
                ),
                child: _connecting
                    ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : Text(
                        _t('Connect · Chat · Hire', 'कनेक्ट · चैट · हायर'),
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
              ),
            ),
          ],
          const Divider(height: 28),
        ],
      ),
    );
  }

  Widget _stat(String value, String label, {bool small = false}) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: small ? 13 : 19,
            fontWeight: FontWeight.w800,
            color: const Color(0xFF121A2C),
          ),
        ),
        const SizedBox(height: 2),
        Text(label, style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
      ],
    );
  }
}

class _InnerAvatar extends StatelessWidget {
  final String seed;
  final String? imageUrl;
  final double size;

  const _InnerAvatar({required this.seed, this.imageUrl, required this.size});

  String get _initials {
    final n = seed.trim();
    if (n.isEmpty) return '?';
    final words = n.split(RegExp(r'\s+'));
    if (words.length == 1) return words.first.substring(0, 1).toUpperCase();
    return (words[0].substring(0, 1) + words[1].substring(0, 1)).toUpperCase();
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
      child: Text(_initials, style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: size * 0.38)),
    );
    if (imageUrl != null && imageUrl!.isNotEmpty) {
      return ClipOval(
        child: Image.network(imageUrl!, width: size, height: size, fit: BoxFit.cover, errorBuilder: (_, __, ___) => inner),
      );
    }
    return inner;
  }
}

class _ProfileAvatar extends StatelessWidget {
  final ReelAuthor author;
  final double size;

  const _ProfileAvatar({required this.author, required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [Color(0xFFF58529), Color(0xFFDD2A7B), Color(0xFF8134AF)],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
      ),
      child: Container(
        padding: const EdgeInsets.all(2),
        decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.white),
        child: _InnerAvatar(seed: author.name, imageUrl: author.avatarUrl, size: size),
      ),
    );
  }
}

/// Full-screen vertical viewer for one author's reels (from profile grid).
class _AuthorReelViewer extends StatelessWidget {
  final List<Reel> reels;
  final int initialIndex;
  final String languageCode;
  final bool isSalonOwner;
  final Future<void> Function(BuildContext context, ReelAuthor author, String applicationId)? onOwnerHire;

  const _AuthorReelViewer({
    required this.reels,
    required this.initialIndex,
    required this.languageCode,
    required this.isSalonOwner,
    this.onOwnerHire,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: PageView.builder(
        scrollDirection: Axis.vertical,
        controller: PageController(initialPage: initialIndex),
        itemCount: reels.length,
        itemBuilder: (context, index) {
          final reel = reels[index];
          return ReelSlide(
            reel: reel,
            isActive: true,
            muted: false,
            hi: languageCode == 'hi',
            isSalonOwner: isSalonOwner,
            onToggleMute: () {},
            onLike: () {},
            onComment: () {},
            onShare: () {},
            onSave: () {},
            onMore: () {},
            onAuthorTap: () {},
          );
        },
      ),
    );
  }
}
