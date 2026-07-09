// Data models for the Reels feature.

class ReelAuthor {
  final String id;
  final String type; // 'seeker' | 'owner'
  final String name;
  final String? avatarUrl;
  final String? role;
  final String? city;
  final bool verified;

  const ReelAuthor({
    required this.id,
    required this.type,
    required this.name,
    this.avatarUrl,
    this.role,
    this.city,
    this.verified = false,
  });

  bool get isSeeker => type == 'seeker';

  factory ReelAuthor.fromJson(Map<String, dynamic> json) {
    return ReelAuthor(
      id: json['id']?.toString() ?? '',
      type: json['type']?.toString() ?? 'seeker',
      name: json['name']?.toString() ?? 'User',
      avatarUrl: (json['avatarUrl']?.toString().isNotEmpty ?? false) ? json['avatarUrl'].toString() : null,
      role: json['role']?.toString(),
      city: json['city']?.toString(),
      verified: json['verified'] == true,
    );
  }
}

class Reel {
  final String id;
  final String mediaType; // 'video' | 'image'
  final String mediaUrl;
  final String? thumbnailUrl;
  final String caption;
  final String? jobRole;
  final String? city;
  int likeCount;
  int commentCount;
  final int viewCount;
  int shareCount;
  final DateTime? createdAt;
  final ReelAuthor author;
  bool isLiked;
  bool isSaved;
  final bool isMine;

  Reel({
    required this.id,
    required this.mediaType,
    required this.mediaUrl,
    this.thumbnailUrl,
    required this.caption,
    this.jobRole,
    this.city,
    required this.likeCount,
    required this.commentCount,
    required this.viewCount,
    required this.shareCount,
    this.createdAt,
    required this.author,
    required this.isLiked,
    required this.isSaved,
    required this.isMine,
  });

  bool get isVideo => mediaType == 'video';

  factory Reel.fromJson(Map<String, dynamic> json) {
    return Reel(
      id: json['id']?.toString() ?? '',
      mediaType: json['mediaType']?.toString() ?? 'video',
      mediaUrl: json['mediaUrl']?.toString() ?? '',
      thumbnailUrl: (json['thumbnailUrl']?.toString().isNotEmpty ?? false) ? json['thumbnailUrl'].toString() : null,
      caption: json['caption']?.toString() ?? '',
      jobRole: json['jobRole']?.toString(),
      city: json['city']?.toString(),
      likeCount: (json['likeCount'] as num?)?.toInt() ?? 0,
      commentCount: (json['commentCount'] as num?)?.toInt() ?? 0,
      viewCount: (json['viewCount'] as num?)?.toInt() ?? 0,
      shareCount: (json['shareCount'] as num?)?.toInt() ?? 0,
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? ''),
      author: ReelAuthor.fromJson(Map<String, dynamic>.from(json['author'] as Map? ?? {})),
      isLiked: json['isLiked'] == true,
      isSaved: json['isSaved'] == true,
      isMine: json['isMine'] == true,
    );
  }
}

class ReelComment {
  final String id;
  final String body;
  final DateTime? createdAt;
  final ReelAuthor author;

  const ReelComment({
    required this.id,
    required this.body,
    this.createdAt,
    required this.author,
  });

  factory ReelComment.fromJson(Map<String, dynamic> json) {
    return ReelComment(
      id: json['id']?.toString() ?? '',
      body: json['body']?.toString() ?? '',
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? ''),
      author: ReelAuthor.fromJson(Map<String, dynamic>.from(json['author'] as Map? ?? {})),
    );
  }
}
