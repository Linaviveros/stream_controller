class DownloadStatus {
  final double progress;      // 0.0 - 1.0
  final double speedMbps;     // Velocidad en MB/s
  final Duration eta;         // Tiempo estimado restante
  final bool isComplete;

  DownloadStatus({
    required this.progress,
    required this.speedMbps,
    required this.eta,
    this.isComplete = false,
  });
}
