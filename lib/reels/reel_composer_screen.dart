import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'reels_api.dart';

/// Create-a-reel: pick a video or photo, add a caption, and post.
class ReelComposerScreen extends StatefulWidget {
  final String languageCode; // 'hi' | 'en'
  const ReelComposerScreen({super.key, required this.languageCode});

  @override
  State<ReelComposerScreen> createState() => _ReelComposerScreenState();
}

class _ReelComposerScreenState extends State<ReelComposerScreen> {
  final ReelsApi _api = ReelsApi();
  final TextEditingController _caption = TextEditingController();

  Uint8List? _bytes;
  String? _filename;
  String? _contentType;
  String _mediaType = 'video'; // 'video' | 'image'
  bool _posting = false;

  bool get _hi => widget.languageCode == 'hi';
  String _t(String en, String hi) => _hi ? hi : en;

  @override
  void dispose() {
    _caption.dispose();
    super.dispose();
  }

  Future<void> _pickVideo() async {
    final res = await FilePicker.platform.pickFiles(type: FileType.video, allowMultiple: false, withData: true);
    if (res == null || res.files.isEmpty) return;
    final f = res.files.first;
    final data = f.bytes;
    if (data == null) return;
    setState(() {
      _bytes = data;
      _filename = f.name;
      _mediaType = 'video';
      _contentType = _videoContentType(f.extension);
    });
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery, maxWidth: 1440, imageQuality: 88);
    if (picked == null) return;
    final data = await picked.readAsBytes();
    setState(() {
      _bytes = data;
      _filename = picked.name;
      _mediaType = 'image';
      _contentType = _imageContentType(picked.name);
    });
  }

  String _videoContentType(String? ext) {
    switch ((ext ?? '').toLowerCase()) {
      case 'mov':
        return 'video/quicktime';
      case 'webm':
        return 'video/webm';
      default:
        return 'video/mp4';
    }
  }

  String _imageContentType(String name) {
    final n = name.toLowerCase();
    if (n.endsWith('.png')) return 'image/png';
    if (n.endsWith('.webp')) return 'image/webp';
    return 'image/jpeg';
  }

  Future<void> _post() async {
    if (_bytes == null || _contentType == null) return;
    setState(() => _posting = true);
    final fileUrl = await _api.uploadMedia(
      bytes: _bytes!,
      contentType: _contentType!,
      mediaType: _mediaType,
      filename: _filename,
    );
    if (fileUrl == null) {
      if (mounted) {
        setState(() => _posting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_t('Upload failed. Try again.', 'अपलोड विफल। पुनः प्रयास करें।'))),
        );
      }
      return;
    }
    final reel = await _api.createReel(
      mediaUrl: fileUrl,
      mediaType: _mediaType,
      caption: _caption.text.trim().isEmpty ? null : _caption.text.trim(),
    );
    if (!mounted) return;
    setState(() => _posting = false);
    if (reel != null) {
      Navigator.of(context).pop(true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_t('Could not post reel.', 'रील पोस्ट नहीं हो सकी।'))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasMedia = _bytes != null;
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(_t('New reel', 'नई रील')),
        actions: [
          TextButton(
            onPressed: hasMedia && !_posting ? _post : null,
            child: Text(
              _t('Share', 'शेयर'),
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: hasMedia && !_posting ? const Color(0xFF3D3D7B) : Colors.grey,
              ),
            ),
          ),
        ],
      ),
      body: _posting
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text(_t('Posting your reel…', 'आपकी रील पोस्ट हो रही है…')),
                ],
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Preview / picker
                  AspectRatio(
                    aspectRatio: 9 / 12,
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0F0F3),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFE8ECF4)),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: hasMedia
                          ? (_mediaType == 'image'
                              ? Image.memory(_bytes!, fit: BoxFit.cover)
                              : Center(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.videocam, size: 56, color: Color(0xFF3D3D7B)),
                                      const SizedBox(height: 8),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 24),
                                        child: Text(
                                          _filename ?? _t('Video selected', 'वीडियो चुना गया'),
                                          textAlign: TextAlign.center,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(color: Colors.grey.shade700),
                                        ),
                                      ),
                                    ],
                                  ),
                                ))
                          : Center(
                              child: Text(
                                _t('Pick a video or photo to begin', 'शुरू करने के लिए वीडियो या फ़ोटो चुनें'),
                                style: TextStyle(color: Colors.grey.shade500),
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _pickVideo,
                          icon: const Icon(Icons.video_library_outlined),
                          label: Text(_t('Video', 'वीडियो')),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _pickImage,
                          icon: const Icon(Icons.photo_library_outlined),
                          label: Text(_t('Photo', 'फ़ोटो')),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: _caption,
                    minLines: 2,
                    maxLines: 5,
                    maxLength: 2200,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(
                      hintText: _t('Write a caption…', 'कैप्शन लिखें…'),
                      filled: true,
                      fillColor: const Color(0xFFF7F8FC),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
