class Article {
  final String id;
  final String name;
  final String title;
  final List<String> content;
  final String category;
  final bool isActive;

  Article({
    required this.id,
    required this.name,
    required this.title,
    required this.content,
    required this.isActive,
    required this.category,
  });

  factory Article.fromJson(Map<String, dynamic> json) {
    return Article(
      id: json['_id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      category: json['category'] as String,
      content:
          json['content'] != null
              ? List<String>.from(json['content'].map((e) => e.toString()))
              : <String>[],
      isActive: json['isActive'] == true,
    );
  }
}
