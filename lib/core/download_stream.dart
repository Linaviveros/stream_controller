import 'dart:async';
import 'dart:math';
import 'download_model.dart';

class DownloadStream {
  final _controller = StreamController<DownloadStatus>.broadcast();
  Timer? _timer;
  double _progress = 0.0;
  final double _fileSizeMB;
  double _speedMbps = 0.0;
  bool _isPaused = false;

  DownloadStream({double fileSizeMB = 50.0}) : _fileSizeMB = fileSizeMB;

  Stream<DownloadStatus> get stream => _controller.stream;

  void start() {
    if (_timer != null) return;
    _progress = 0.0;
    _isPaused = false;
    _emitStatus();

    _timer = Timer.periodic(const Duration(milliseconds: 500), (timer) {
      if (_isPaused) return;

      // Velocidad simulada cambia cada tick
      _speedMbps = (Random().nextDouble() * 5) + 1; // 1 a 6 MB/s
      final downloadedMB = _progress * _fileSizeMB;
      final remainingMB = _fileSizeMB - downloadedMB;
      final increment = _speedMbps * 0.5; // porque cada tick es 0.5 s

      _progress += increment / _fileSizeMB;

      if (_progress >= 1.0) {
        _progress = 1.0;
        _emitStatus(isComplete: true);
        stop();
      } else {
        final etaSeconds = remainingMB / _speedMbps;
        _emitStatus(eta: Duration(seconds: etaSeconds.round()));
      }
    });
  }

  void pause() {
    _isPaused = true;
    _emitStatus();
  }

  void resume() {
    _isPaused = false;
    _emitStatus();
  }

  void cancel() {
    stop();
    _progress = 0.0;
    _emitStatus();
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  void _emitStatus({bool isComplete = false, Duration? eta}) {
    _controller.add(
      DownloadStatus(
        progress: _progress,
        speedMbps: _speedMbps,
        eta: eta ?? Duration.zero,
        isComplete: isComplete,
      ),
    );
  }

  void dispose() {
    stop();
    _controller.close();
  }
}
