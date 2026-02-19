class CopyResult {
  final String mode;
  final String content;
  final List<String> tags;
  final Map<String, dynamic> metadata;

  CopyResult({
    required this.mode,
    required this.content,
    required this.tags,
    required this.metadata,
  });

  factory CopyResult.fromJson(Map<String, dynamic> json) {
    return CopyResult(
      mode: json['mode'] ?? '',
      content: json['content'] ?? '',
      tags: List<String>.from(json['tags'] ?? []),
      metadata: json['metadata'] ?? {},
    );
  }
}
