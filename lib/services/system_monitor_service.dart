import 'dart:async';
import 'dart:io';
import 'dart:math';

class SystemMonitorService {
  // Singleton
  static final SystemMonitorService _instance = SystemMonitorService._internal();
  factory SystemMonitorService() => _instance;
  SystemMonitorService._internal();

  final _memoryController = StreamController<MemoryInfo>.broadcast();
  final _diskController = StreamController<DiskInfo>.broadcast();
  final _systemInfoController = StreamController<SystemInfo>.broadcast();

  Stream<MemoryInfo> get memoryStream => _memoryController.stream;
  Stream<DiskInfo> get diskStream => _diskController.stream;
  Stream<SystemInfo> get systemInfoStream => _systemInfoController.stream;

  Timer? _timer;

  void startMonitoring({Duration interval = const Duration(seconds: 2)}) {
    _timer?.cancel();
    _timer = Timer.periodic(interval, (_) => _updateStats());
    _emitSystemInfo();
  }

  void stopMonitoring() {
    _timer?.cancel();
    _timer = null;
  }

  void dispose() {
    stopMonitoring();
    _memoryController.close();
    _diskController.close();
    _systemInfoController.close();
  }

  void _emitSystemInfo() {
    final info = SystemInfo(
      osName: Platform.operatingSystem,
      osVersion: Platform.operatingSystemVersion,
      processorCount: Platform.numberOfProcessors,
    );
    _systemInfoController.add(info);
  }

  Future<void> _updateStats() async {
    // Generate simulated metrics so the app can run without native plugins.
    final rng = Random();

    // Memory
    final totalMemoryMB = 8 * 1024; // 8 GB
    final usedMemoryMB = (rng.nextDouble() * totalMemoryMB * 0.9).round();
    final availableMemoryMB = totalMemoryMB - usedMemoryMB;
    final memoryPercent = (usedMemoryMB / totalMemoryMB) * 100;

    _memoryController.add(MemoryInfo(
      totalMemoryMB: totalMemoryMB,
      usedMemoryMB: usedMemoryMB,
      availableMemoryMB: availableMemoryMB,
      usagePercent: memoryPercent,
    ));

    // Disk
    final totalDiskGB = 256.0;
    final usedDiskGB = double.parse((rng.nextDouble() * totalDiskGB * 0.9).toStringAsFixed(1));
    final freeDiskGB = double.parse((totalDiskGB - usedDiskGB).toStringAsFixed(1));
    final diskPercent = (usedDiskGB / totalDiskGB) * 100;

    _diskController.add(DiskInfo(
      totalDiskGB: totalDiskGB,
      usedDiskGB: usedDiskGB,
      freeDiskGB: freeDiskGB,
      usagePercent: diskPercent,
    ));
  }
}

class MemoryInfo {
  final int totalMemoryMB;
  final int usedMemoryMB;
  final int availableMemoryMB;
  final double usagePercent;

  MemoryInfo({
    required this.totalMemoryMB,
    required this.usedMemoryMB,
    required this.availableMemoryMB,
    required this.usagePercent,
  });
}

class DiskInfo {
  final double totalDiskGB;
  final double usedDiskGB;
  final double freeDiskGB;
  final double usagePercent;

  DiskInfo({
    required this.totalDiskGB,
    required this.usedDiskGB,
    required this.freeDiskGB,
    required this.usagePercent,
  });
}

class SystemInfo {
  final String osName;
  final String osVersion;
  final int processorCount;

  SystemInfo({
    required this.osName,
    required this.osVersion,
    required this.processorCount,
  });
}
