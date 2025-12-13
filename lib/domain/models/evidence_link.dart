class EvidenceLink {
  final String title;
  final String url;
  final String publisher;

  EvidenceLink({required this.title, required this.url, required this.publisher});

  factory EvidenceLink.fromJson(Map<String, dynamic> json) => EvidenceLink(
        title: json["title"] as String,
        url: json["url"] as String,
        publisher: json["publisher"] as String,
      );
}
