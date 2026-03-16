class TextModel {
  final String id;
  final String content;
  final String backgroundColor;
  final String textColor;

  TextModel({
    required this.id,
    required this.content,
    required this.backgroundColor,
    required this.textColor,
  });

  factory TextModel.fromJson(Map<String, dynamic> json) {
    return TextModel(
      id: json['_id'] ?? '',
      content: json['content'] ?? '',
      backgroundColor: json['backgroundColor'] ?? 'FFFFFF',
      textColor: json['textColor'] ?? '000000',
    );
  }
}
