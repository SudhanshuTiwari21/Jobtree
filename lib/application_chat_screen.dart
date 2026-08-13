import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import 'services/api_service.dart';
import 'services/auth_service.dart';
import 'app_responsive.dart';

/// In-app chat for one job application (salon owner ↔ seeker). Uses REST history + WebSocket `/ws/chat`.
class ApplicationChatScreen extends StatefulWidget {
  final String applicationId;
  final String languageCode;
  final String title;
  final bool isSalonOwner;

  const ApplicationChatScreen({
    super.key,
    required this.applicationId,
    required this.languageCode,
    required this.title,
    required this.isSalonOwner,
  });

  @override
  State<ApplicationChatScreen> createState() => _ApplicationChatScreenState();
}

class _ApplicationChatScreenState extends State<ApplicationChatScreen> {
  bool get _hi => widget.languageCode == 'hi';
  final ApiService _api = ApiService();
  final AuthService _auth = AuthService();
  final TextEditingController _input = TextEditingController();
  final ScrollController _scroll = ScrollController();
  final List<Map<String, dynamic>> _messages = [];

  bool _loading = true;
  String? _error;
  WebSocketChannel? _channel;
  StreamSubscription<dynamic>? _sub;

  String _t(String en, String hi) => _hi ? hi : en;

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _markThreadReadLocally(DateTime? lastAt) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('chat_last_read_v1');
      final map = <String, String>{};
      if (raw != null && raw.isNotEmpty) {
        final decoded = json.decode(raw);
        if (decoded is Map) {
          decoded.forEach((k, v) {
            if (k != null && v != null) map[k.toString()] = v.toString();
          });
        }
      }
      map[widget.applicationId] = (lastAt ?? DateTime.now()).toIso8601String();
      await prefs.setString('chat_last_read_v1', json.encode(map));
    } catch (_) {}
  }

  Future<void> _bootstrap() async {
    final hist = await _api.getChatMessages(widget.applicationId);
    if (!mounted) return;
    if (!hist.success || hist.data == null) {
      setState(() {
        _loading = false;
        _error = hist.message ?? _t('Could not load messages', 'मैसेज लोड नहीं हो सके');
      });
      return;
    }
    setState(() {
      _messages.clear();
      _messages.addAll(hist.data!);
      _loading = false;
    });
    DateTime? lastAt;
    if (_messages.isNotEmpty) {
      lastAt = DateTime.tryParse(_messages.last['createdAt']?.toString() ?? '');
    }
    await _markThreadReadLocally(lastAt ?? DateTime.now());
    _scrollToEnd();
    await _connectSocket();
  }

  Future<void> _connectSocket() async {
    final token = await _auth.getAccessToken();
    if (token == null || !mounted) return;
    try {
      final uri = ApiConfig.webSocketChatUri(token);
      final ch = WebSocketChannel.connect(uri);
      _channel = ch;
      _sub = ch.stream.listen(
        _onSocketData,
        onError: (_) {},
        onDone: () {},
      );
      // Wait for server { type: ready } then join room
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_t('Chat connection failed', 'चैट कनेक्शन असफल'))),
        );
      }
    }
  }

  void _onSocketData(dynamic data) {
    Map<String, dynamic>? msg;
    try {
      msg = json.decode(data as String) as Map<String, dynamic>?;
    } catch (_) {
      return;
    }
    if (msg == null) return;
    final type = msg['type'] as String?;
    if (type == 'ready') {
      _channel?.sink.add(json.encode({
        'type': 'join',
        'applicationId': widget.applicationId,
      }));
      return;
    }
    if (type == 'joined') {
      return;
    }
    if (type == 'error') {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(msg['message']?.toString() ?? 'Error')),
        );
      }
      return;
    }
    if (type == 'message' && msg['message'] is Map) {
      final m = Map<String, dynamic>.from(msg['message'] as Map);
      if (!mounted) return;
      final id = m['id']?.toString();
      if (id != null && _messages.any((x) => x['id']?.toString() == id)) return;
      setState(() => _messages.add(m));
      _scrollToEnd();
      final created = DateTime.tryParse(m['createdAt']?.toString() ?? '');
      _markThreadReadLocally(created ?? DateTime.now());
    }
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.maxScrollExtent + 80,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  Future<void> _send() async {
    final text = _input.text.trim();
    if (text.isEmpty) return;
    _input.clear();
    final payload = json.encode({
      'type': 'message',
      'applicationId': widget.applicationId,
      'body': text,
    });
    if (_channel != null) {
      try {
        _channel!.sink.add(payload);
      } catch (_) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(_t('Send failed — check connection', 'भेजने में त्रुटि'))),
          );
        }
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_t('Not connected', 'कनेक्ट नहीं है'))),
        );
      }
    }
  }

  bool _isMine(Map<String, dynamic> m) {
    final role = m['senderRole'] as String?;
    if (widget.isSalonOwner) return role == 'owner';
    return role == 'seeker';
  }

  String get _peerName {
    // title is usually "Salon · Role" — take the first segment as the peer name.
    final parts = widget.title.split('·');
    final name = parts.first.trim();
    return name.isEmpty ? widget.title.trim() : name;
  }

  String get _peerInitials {
    final n = _peerName.trim();
    if (n.isEmpty) return '?';
    final words = n.split(RegExp(r'\s+'));
    if (words.length == 1) return words.first.characters.take(1).toString().toUpperCase();
    return (words[0].characters.take(1).toString() + words[1].characters.take(1).toString()).toUpperCase();
  }

  String _formatTime(Map<String, dynamic> m) {
    final raw = (m['createdAt'] ?? m['created_at'] ?? m['timestamp'])?.toString();
    if (raw == null) return '';
    final dt = DateTime.tryParse(raw)?.toLocal();
    if (dt == null) return '';
    final h = dt.hour == 0 ? 12 : (dt.hour > 12 ? dt.hour - 12 : dt.hour);
    final ap = dt.hour >= 12 ? 'PM' : 'AM';
    return '$h:${dt.minute.toString().padLeft(2, '0')} $ap';
  }

  Widget _gradientAvatar({required double size, required String initials, bool ring = true}) {
    final inner = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [Color(0xFF6D6DC8), Color(0xFF3D3D7B)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Text(
        initials,
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: size * 0.4),
      ),
    );
    if (!ring) return inner;
    return Container(
      padding: const EdgeInsets.all(2),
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
        child: inner,
      ),
    );
  }

  @override
  void dispose() {
    DateTime? lastAt;
    if (_messages.isNotEmpty) {
      lastAt = DateTime.tryParse(_messages.last['createdAt']?.toString() ?? '');
    }
    _markThreadReadLocally(lastAt ?? DateTime.now());
    _sub?.cancel();
    _channel?.sink.close();
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  bool _showAvatarFor(int i) {
    // Show the peer avatar only on the last message of a consecutive run.
    final m = _messages[i];
    if (_isMine(m)) return false;
    if (i == _messages.length - 1) return true;
    return _isMine(_messages[i + 1]);
  }

  bool _showTimeFor(int i) {
    if (i == _messages.length - 1) return true;
    return _isMine(_messages[i]) != _isMine(_messages[i + 1]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        foregroundColor: const Color(0xFF121A2C),
        titleSpacing: 0,
        title: Row(
          children: [
            _gradientAvatar(size: 34, initials: _peerInitials),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _peerName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF121A2C)),
                  ),
                  Text(
                    _t('Job chat', 'जॉब चैट'),
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade500, fontWeight: FontWeight.w400),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ResponsiveContent(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _error != null
                      ? Center(
                          child: Padding(
                            padding: AppResponsive.screenPaddingAll(context),
                            child: Text(_error!, textAlign: TextAlign.center),
                          ),
                        )
                      : _messages.isEmpty
                          ? _buildEmptyState()
                          : ListView.builder(
                              controller: _scroll,
                              padding: const EdgeInsets.fromLTRB(12, 16, 12, 12),
                              itemCount: _messages.length,
                              itemBuilder: (context, i) => _buildMessageRow(i),
                            ),
            ),
          ),
          _buildComposer(),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _gradientAvatar(size: 76, initials: _peerInitials),
          const SizedBox(height: 16),
          Text(_peerName, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Text(
            _t('Say hello and start the conversation', 'हैलो कहें और बातचीत शुरू करें'),
            style: TextStyle(fontSize: 13, color: Colors.grey.shade500),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageRow(int i) {
    final m = _messages[i];
    final mine = _isMine(m);
    final body = m['body']?.toString() ?? '';
    final maxBubble = (MediaQuery.sizeOf(context).width * 0.72).clamp(120.0, 460.0);
    final showAvatar = _showAvatarFor(i);
    final showTime = _showTimeFor(i);

    final bubble = Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
      constraints: BoxConstraints(maxWidth: maxBubble),
      decoration: BoxDecoration(
        gradient: mine
            ? const LinearGradient(
                colors: [Color(0xFF7B5BFF), Color(0xFF3D3D7B)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : null,
        color: mine ? null : const Color(0xFFF0F0F3),
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(20),
          topRight: const Radius.circular(20),
          bottomLeft: Radius.circular(mine ? 20 : 6),
          bottomRight: Radius.circular(mine ? 6 : 20),
        ),
      ),
      child: Text(
        body,
        style: TextStyle(
          fontSize: 15,
          height: 1.35,
          color: mine ? Colors.white : const Color(0xFF121A2C),
        ),
      ),
    );

    return Padding(
      padding: EdgeInsets.only(bottom: showTime ? 10 : 3),
      child: Column(
        crossAxisAlignment: mine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: mine ? MainAxisAlignment.end : MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (!mine)
                SizedBox(
                  width: 30,
                  child: showAvatar
                      ? _gradientAvatar(size: 26, initials: _peerInitials, ring: false)
                      : null,
                ),
              if (!mine) const SizedBox(width: 8),
              Flexible(child: bubble),
            ],
          ),
          if (showTime && _formatTime(m).isNotEmpty)
            Padding(
              padding: EdgeInsets.only(top: 4, left: mine ? 0 : 38, right: mine ? 4 : 0),
              child: Text(
                _formatTime(m),
                style: TextStyle(fontSize: 11, color: Colors.grey.shade400),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildComposer() {
    return Material(
      color: Colors.white,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
          child: Row(
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0F0F3),
                    borderRadius: BorderRadius.circular(26),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Row(
                    children: [
                      const SizedBox(width: 14),
                      Expanded(
                        child: TextField(
                          controller: _input,
                          minLines: 1,
                          maxLines: 4,
                          textCapitalization: TextCapitalization.sentences,
                          decoration: InputDecoration(
                            hintText: _t('Message…', 'मैसेज…'),
                            border: InputBorder.none,
                            isCollapsed: true,
                            contentPadding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          onChanged: (_) => setState(() {}),
                          onSubmitted: (_) => _send(),
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              AnimatedScale(
                scale: _input.text.trim().isEmpty ? 0.9 : 1.0,
                duration: const Duration(milliseconds: 150),
                child: Container(
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [Color(0xFF7B5BFF), Color(0xFF3D3D7B)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: IconButton(
                    onPressed: _send,
                    icon: const Icon(Icons.send_rounded, color: Colors.white, size: 22),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
