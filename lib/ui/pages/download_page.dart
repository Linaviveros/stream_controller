import 'dart:async';
import 'package:flutter/material.dart';
import '../widgets/progress_info.dart';

class DownloadPage extends StatefulWidget {
  const DownloadPage({Key? key}) : super(key: key);

  @override
  _DownloadPageState createState() => _DownloadPageState();
}

class _DownloadPageState extends State<DownloadPage> {
  final StreamController<double> _progressController = StreamController.broadcast();
  double progress = 0.0;
  String status = "Listo para descargar";
  bool isDownloading = false;
  bool isPaused = false;
  Timer? _timer;

  void _startDownload() {
    setState(() {
      isDownloading = true;
      isPaused = false;
      status = "Descargando...";
    });

    _timer = Timer.periodic(const Duration(milliseconds: 200), (timer) {
      if (isPaused) return;

      progress += 0.02;
      if (progress >= 1.0) {
        progress = 1.0;
        status = "Descarga completada ✅";
        isDownloading = false;
        timer.cancel();
      }
      _progressController.sink.add(progress);
      setState(() {});
    });
  }

  void _pauseDownload() {
    setState(() {
      isPaused = true;
      status = "Pausado ⏸️";
    });
  }

  void _resumeDownload() {
    setState(() {
      isPaused = false;
      status = "Reanudando...";
    });
  }

  void _cancelDownload() {
    _timer?.cancel();
    setState(() {
      progress = 0.0;
      status = "Descarga cancelada ❌";
      isDownloading = false;
      isPaused = false;
    });
    _progressController.sink.add(progress);
  }

  @override
  void dispose() {
    _progressController.close();
    _timer?.cancel();
    super.dispose();
  }

  Widget _buildActionButton(String text, IconData icon, VoidCallback onPressed, {bool enabled = true, Color? color}) {
    return ElevatedButton.icon(
      onPressed: enabled ? onPressed : null,
      icon: Icon(icon, size: 20),
      label: Text(text),
      style: ElevatedButton.styleFrom(
        backgroundColor: color ?? Colors.blueAccent,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Gestor de Descargas"),
        centerTitle: true,
        elevation: 2,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 4,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Icon(Icons.cloud_download, size: 80, color: Colors.blueAccent),
                const SizedBox(height: 10),
                Text(status, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500)),
                const SizedBox(height: 20),

                StreamBuilder<double>(
                  stream: _progressController.stream,
                  initialData: progress,
                  builder: (context, snapshot) {
                    return ProgressInfo(status: status, progress: snapshot.data ?? 0.0);
                  },
                ),

                const SizedBox(height: 30),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    _buildActionButton(
                      "Iniciar",
                      Icons.play_arrow,
                      _startDownload,
                      enabled: !isDownloading && progress == 0,
                      color: Colors.green,
                    ),
                    _buildActionButton(
                      "Pausar",
                      Icons.pause,
                      _pauseDownload,
                      enabled: isDownloading && !isPaused,
                      color: Colors.orange,
                    ),
                    _buildActionButton(
                      "Reanudar",
                      Icons.play_circle_fill,
                      _resumeDownload,
                      enabled: isPaused,
                      color: Colors.blue,
                    ),
                    _buildActionButton(
                      "Cancelar",
                      Icons.cancel,
                      _cancelDownload,
                      enabled: isDownloading || progress > 0,
                      color: Colors.red,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
