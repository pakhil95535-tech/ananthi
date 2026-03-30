class Video {
  final String? id;
  final String title;
  final String url;
  final bool isImage;

  Video({
    this.id,
    required this.title,
    required this.url,
    this.isImage = false,
  });

  factory Video.fromJson(Map<String, dynamic> json) {
    final title = (json['title'] ?? json['name'] ?? 'Untitled').toString();
    final thumb =
        (json['thumbnail'] ??
                json['thumbUrl'] ??
                json['videoUrl'] ??
                json['url'] ??
                '')
            .toString();
    final id = (json['_id'] ?? json['id'] ?? '').toString();

    // Basic heuristic to detect images if backend doesn't provide a type
    final lowerUrl = thumb.toLowerCase();
    final isImg =
        lowerUrl.endsWith('.jpg') ||
        lowerUrl.endsWith('.jpeg') ||
        lowerUrl.endsWith('.png') ||
        lowerUrl.endsWith('.webp') ||
        lowerUrl.contains('picsum.photos');

    return Video(
      id: id.isEmpty ? null : id,
      title: title,
      url: thumb.isNotEmpty
          ? thumb
          : 'https://picsum.photos/seed/${title.hashCode}/800/450',
      isImage: isImg,
    );
  }
}
