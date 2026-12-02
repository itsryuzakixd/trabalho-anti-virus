class DownloadFile {
  final String name;
  final int size;
  final double modified;

  const DownloadFile({required this.name, required this.size, required this.modified});

  factory DownloadFile.fromJson(Map<String, dynamic> json) => DownloadFile(
        name: json['name'] as String,
        size: (json['size'] as num).toInt(),
        modified: (json['modified'] as num).toDouble(),
      );
}
