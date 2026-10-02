class MediaModel {
  final int id;
  final String name;
  final String thumbnail;
  final String description;
  final String url;
  final int likesCount;
  final bool liked;

  const MediaModel({
    required this.id,
    required this.name,
    required this.thumbnail,
    required this.description,
    required this.url,
    required this.likesCount,
    required this.liked,
  });

  factory MediaModel.fromJson(Map<String, dynamic> json) {
    return MediaModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: (json['name'] as String? ?? '').trim(),
      thumbnail: (json['thumbnail'] as String? ?? '').trim(),
      description: (json['description'] as String? ?? '').trim(),
      url: (json['url'] as String? ?? '').trim(),
      likesCount: (json['likes_count'] as num?)?.toInt() ?? 0,
      liked: (json['like'] as bool?) ?? false,
    );
  }
}
