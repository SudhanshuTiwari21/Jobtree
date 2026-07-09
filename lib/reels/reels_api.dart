import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../services/api_service.dart';
import '../services/auth_service.dart';
import 'reel_models.dart';

class ReelFeedPage {
  final List<Reel> items;
  final bool hasMore;
  final int nextOffset;
  const ReelFeedPage({required this.items, required this.hasMore, required this.nextOffset});
}

/// Thin API client for the Reels endpoints (`/api/reels/*`).
class ReelsApi {
  static final ReelsApi _instance = ReelsApi._internal();
  factory ReelsApi() => _instance;
  ReelsApi._internal();

  final AuthService _auth = AuthService();

  Future<Map<String, String>> _headers({bool json = true}) async {
    final token = await _auth.getAccessToken();
    return {
      if (json) 'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  Uri _uri(String path, [Map<String, String>? query]) =>
      Uri.parse('${ApiConfig.baseUrl}$path').replace(queryParameters: query);

  Future<ReelFeedPage> getFeed({int limit = 10, int offset = 0}) async {
    try {
      final res = await http
          .get(_uri('/reels/feed', {'limit': '$limit', 'offset': '$offset'}), headers: await _headers())
          .timeout(ApiConfig.connectionTimeout);
      if (res.statusCode == 200) {
        final body = json.decode(res.body) as Map<String, dynamic>;
        final items = (body['items'] as List? ?? [])
            .map((e) => Reel.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
        return ReelFeedPage(
          items: items,
          hasMore: body['hasMore'] == true,
          nextOffset: (body['nextOffset'] as num?)?.toInt() ?? (offset + items.length),
        );
      }
    } catch (_) {}
    return const ReelFeedPage(items: [], hasMore: false, nextOffset: 0);
  }

  Future<List<Reel>> getAuthorReels(String authorType, String authorId) async {
    try {
      final res = await http
          .get(_uri('/reels/author/$authorType/$authorId'), headers: await _headers())
          .timeout(ApiConfig.connectionTimeout);
      if (res.statusCode == 200) {
        final body = json.decode(res.body) as Map<String, dynamic>;
        return (body['items'] as List? ?? [])
            .map((e) => Reel.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
      }
    } catch (_) {}
    return [];
  }

  Future<List<Reel>> getSavedReels({int limit = 50, int offset = 0}) async {
    try {
      final res = await http
          .get(_uri('/reels/saved', {'limit': '$limit', 'offset': '$offset'}), headers: await _headers())
          .timeout(ApiConfig.connectionTimeout);
      if (res.statusCode == 200) {
        final body = json.decode(res.body) as Map<String, dynamic>;
        return (body['items'] as List? ?? [])
            .map((e) => Reel.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
      }
    } catch (_) {}
    return [];
  }

  Future<Reel?> getReelById(String reelId) async {
    try {
      final res = await http
          .get(_uri('/reels/$reelId'), headers: await _headers())
          .timeout(ApiConfig.connectionTimeout);
      if (res.statusCode == 200) {
        final body = json.decode(res.body) as Map<String, dynamic>;
        if (body['reel'] != null) {
          return Reel.fromJson(Map<String, dynamic>.from(body['reel'] as Map));
        }
      }
    } catch (_) {}
    return null;
  }

  /// Uploads raw media bytes; returns the stored (canonical) file URL or null.
  Future<String?> uploadMedia({
    required List<int> bytes,
    required String contentType,
    required String mediaType, // 'video' | 'image'
    String? filename,
  }) async {
    try {
      final token = await _auth.getAccessToken();
      final res = await http
          .post(
            _uri('/reels/media/upload'),
            headers: {
              if (token != null) 'Authorization': 'Bearer $token',
              'Accept': 'application/json',
              'Content-Type': contentType,
              'X-Media-Type': mediaType,
              if (filename != null && filename.isNotEmpty) 'X-Filename': filename,
            },
            body: bytes,
          )
          .timeout(const Duration(minutes: 3));
      if (res.statusCode >= 200 && res.statusCode < 300) {
        final body = json.decode(res.body) as Map<String, dynamic>;
        return body['fileUrl']?.toString();
      }
    } catch (_) {}
    return null;
  }

  Future<Reel?> createReel({
    required String mediaUrl,
    required String mediaType,
    String? caption,
    String? jobRole,
    String? city,
    String? thumbnailUrl,
  }) async {
    try {
      final res = await http
          .post(
            _uri('/reels'),
            headers: await _headers(),
            body: json.encode({
              'mediaUrl': mediaUrl,
              'mediaType': mediaType,
              if (caption != null) 'caption': caption,
              if (jobRole != null) 'jobRole': jobRole,
              if (city != null) 'city': city,
              if (thumbnailUrl != null) 'thumbnailUrl': thumbnailUrl,
            }),
          )
          .timeout(ApiConfig.connectionTimeout);
      if (res.statusCode >= 200 && res.statusCode < 300) {
        final body = json.decode(res.body) as Map<String, dynamic>;
        if (body['reel'] != null) return Reel.fromJson(Map<String, dynamic>.from(body['reel'] as Map));
      }
    } catch (_) {}
    return null;
  }

  Future<bool> setLike(String reelId, bool liked) async {
    try {
      final uri = _uri('/reels/$reelId/like');
      final headers = await _headers();
      final res = liked
          ? await http.post(uri, headers: headers).timeout(ApiConfig.connectionTimeout)
          : await http.delete(uri, headers: headers).timeout(ApiConfig.connectionTimeout);
      return res.statusCode >= 200 && res.statusCode < 300;
    } catch (_) {
      return false;
    }
  }

  Future<bool> toggleSave(String reelId) async {
    try {
      final res = await http
          .post(_uri('/reels/$reelId/save'), headers: await _headers())
          .timeout(ApiConfig.connectionTimeout);
      if (res.statusCode >= 200 && res.statusCode < 300) {
        final body = json.decode(res.body) as Map<String, dynamic>;
        return body['saved'] == true;
      }
    } catch (_) {}
    return false;
  }

  Future<void> recordView(String reelId) async {
    try {
      await http.post(_uri('/reels/$reelId/view'), headers: await _headers()).timeout(ApiConfig.connectionTimeout);
    } catch (_) {}
  }

  Future<void> share(String reelId) async {
    try {
      await http.post(_uri('/reels/$reelId/share'), headers: await _headers()).timeout(ApiConfig.connectionTimeout);
    } catch (_) {}
  }

  Future<void> report(String reelId, String reason, {String? details}) async {
    try {
      await http
          .post(
            _uri('/reels/$reelId/report'),
            headers: await _headers(),
            body: json.encode({'reason': reason, if (details != null) 'details': details}),
          )
          .timeout(ApiConfig.connectionTimeout);
    } catch (_) {}
  }

  Future<bool> deleteReel(String reelId) async {
    try {
      final res = await http
          .delete(_uri('/reels/$reelId'), headers: await _headers())
          .timeout(ApiConfig.connectionTimeout);
      return res.statusCode >= 200 && res.statusCode < 300;
    } catch (_) {
      return false;
    }
  }

  Future<List<ReelComment>> listComments(String reelId) async {
    try {
      final res = await http
          .get(_uri('/reels/$reelId/comments'), headers: await _headers())
          .timeout(ApiConfig.connectionTimeout);
      if (res.statusCode == 200) {
        final body = json.decode(res.body) as Map<String, dynamic>;
        return (body['items'] as List? ?? [])
            .map((e) => ReelComment.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
      }
    } catch (_) {}
    return [];
  }

  Future<ReelComment?> addComment(String reelId, String body) async {
    try {
      final res = await http
          .post(
            _uri('/reels/$reelId/comments'),
            headers: await _headers(),
            body: json.encode({'body': body}),
          )
          .timeout(ApiConfig.connectionTimeout);
      if (res.statusCode >= 200 && res.statusCode < 300) {
        final data = json.decode(res.body) as Map<String, dynamic>;
        if (data['comment'] != null) return ReelComment.fromJson(Map<String, dynamic>.from(data['comment'] as Map));
      }
    } catch (_) {}
    return null;
  }

  /// Owner-only: creates/links an application to the seeker so the owner can
  /// chat / schedule / hire from the reel. Returns the applicationId.
  Future<String?> connectToSeeker(String seekerId, {String? jobId}) async {
    try {
      final res = await http
          .post(
            _uri('/reels/connect/$seekerId'),
            headers: await _headers(),
            body: json.encode({if (jobId != null) 'jobId': jobId}),
          )
          .timeout(ApiConfig.connectionTimeout);
      if (res.statusCode >= 200 && res.statusCode < 300) {
        final body = json.decode(res.body) as Map<String, dynamic>;
        return body['applicationId']?.toString();
      }
      // Surface a typed error for "no active job" so the UI can prompt.
      final body = json.decode(res.body) as Map<String, dynamic>;
      throw ReelsApiException(body['message']?.toString() ?? 'Could not connect', code: body['code']?.toString());
    } on ReelsApiException {
      rethrow;
    } on SocketException {
      throw ReelsApiException('No internet connection');
    } catch (e) {
      if (e is ReelsApiException) rethrow;
      throw ReelsApiException('Could not connect');
    }
  }
}

class ReelsApiException implements Exception {
  final String message;
  final String? code;
  ReelsApiException(this.message, {this.code});
  @override
  String toString() => message;
}
