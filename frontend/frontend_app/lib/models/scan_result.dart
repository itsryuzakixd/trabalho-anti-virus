enum ScanStatus { scanning, queued, done, error }

class ScanStats {
  final Map<String, int> counts;
  const ScanStats(this.counts);

  factory ScanStats.fromJson(Map<String, dynamic>? json) => ScanStats({
        for (final e in (json ?? {}).entries)
          if (e.value is num) e.key: (e.value as num).toInt(),
      });

  int get malicious => counts['malicious'] ?? 0;
  int get suspicious => counts['suspicious'] ?? 0;
  int get total => counts.values.fold(0, (a, b) => a + b);
}

class ScanResult {
  final ScanStatus status;
  final String? sha256;
  final String? link;
  final String? analysisId;
  final String? error;
  final ScanStats? stats;
  final bool submitted;

  const ScanResult({
    required this.status,
    this.sha256,
    this.link,
    this.analysisId,
    this.error,
    this.stats,
    this.submitted = false,
  });

  const ScanResult.scanning() : this(status: ScanStatus.scanning);

  const ScanResult.failure(String message) : this(status: ScanStatus.error, error: message);

  factory ScanResult.fromJson(Map<String, dynamic> json, {bool? submitted}) {
    final done = json['status'] == 'done';
    return ScanResult(
      status: done ? ScanStatus.done : ScanStatus.queued,
      sha256: json['sha256'] as String?,
      link: json['link'] as String?,
      analysisId: json['analysis_id'] as String?,
      stats: done ? ScanStats.fromJson(json['stats'] as Map<String, dynamic>?) : null,
      submitted: submitted ?? json['submitted'] == true,
    );
  }

  bool get isBusy => status == ScanStatus.scanning || status == ScanStatus.queued;
}
