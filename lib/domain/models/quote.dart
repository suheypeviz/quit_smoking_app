class Quote {
  final String id;
  final String text;
  final String author;
  final List<String> tags;

  Quote({required this.id, required this.text, required this.author, required this.tags});

  factory Quote.fromJson(Map<String, dynamic> json) => Quote(
        id: json["id"] as String,
        text: json["text"] as String,
        author: json["author"] as String,
        tags: (json["tags"] as List<dynamic>? ?? []).cast<String>(),
      );
}
