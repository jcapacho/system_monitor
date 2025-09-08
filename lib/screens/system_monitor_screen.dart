import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../services/system_monitor_service.dart';
import '../widgets/monitor_widgets.dart';
import '../utils/colors.dart';

class SystemMonitorScreen extends StatefulWidget {
  const SystemMonitorScreen({super.key});

  @override
  State<SystemMonitorScreen> createState() => _SystemMonitorScreenState();
}

class _SystemMonitorScreenState extends State<SystemMonitorScreen> {
  final _systemMonitorService = SystemMonitorService();
  
  // Historial para gráficos
  List<FlSpot> memoryHistory = [];
  List<FlSpot> diskHistory = [];
  double timeIndex = 0;

  @override
  void initState() {
    super.initState();
    _systemMonitorService.startMonitoring(
      interval: AppConstants.updateInterval,
    );
  }

  @override
  void dispose() {
    _systemMonitorService.dispose();
    super.dispose();
  }

  void _updateChartData(double memoryPercent, double diskPercent) {
    setState(() {
      timeIndex++;
      memoryHistory.add(FlSpot(timeIndex, memoryPercent));
      diskHistory.add(FlSpot(timeIndex, diskPercent));
      
      if (memoryHistory.length > AppConstants.maxDataPoints) {
        memoryHistory.removeAt(0);
        diskHistory.removeAt(0);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Monitor del Sistema'),
        elevation: 2,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            StreamBuilder<SystemInfo>(
              stream: _systemMonitorService.systemInfoStream,
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const CircularProgressIndicator();
                }
                
                final info = snapshot.data!;
                return SystemInfoCard(
                  information: {
                    'Sistema Operativo:': info.osName,
                    'Versión:': info.osVersion,
                    'Procesadores:': '${info.processorCount} núcleos',
                  },
                );
              },
            ),
            const SizedBox(height: 16),
            
            StreamBuilder<MemoryInfo>(
              stream: _systemMonitorService.memoryStream,
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const CircularProgressIndicator();
                }
                
                final memory = snapshot.data!;
                return UsageCard(
                  title: 'Memoria RAM',
                  usagePercent: memory.usagePercent,
                  details: [
                    'Usado: ${memory.usedMemoryMB} MB',
                    'Disponible: ${memory.availableMemoryMB} MB',
                    'Total: ${memory.totalMemoryMB} MB',
                  ],
                );
              },
            ),
            const SizedBox(height: 16),
            
            StreamBuilder<DiskInfo>(
              stream: _systemMonitorService.diskStream,
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const CircularProgressIndicator();
                }
                
                final disk = snapshot.data!;
                _updateChartData(snapshot.data!.usagePercent, disk.usagePercent);
                
                return UsageCard(
                  title: 'Disco Duro',
                  usagePercent: disk.usagePercent,
                  details: [
                    'Usado: ${disk.usedDiskGB.toStringAsFixed(1)} GB',
                    'Libre: ${disk.freeDiskGB.toStringAsFixed(1)} GB',
                    'Total: ${disk.totalDiskGB.toStringAsFixed(1)} GB',
                  ],
                );
              },
            ),
            const SizedBox(height: 16),
            
            UsageChart(
              datasets: [memoryHistory, diskHistory],
              legendItems: const [
                ChartLegendItem(
                  color: Colors.blue,
                  label: 'Memoria RAM',
                ),
                ChartLegendItem(
                  color: Colors.green,
                  label: 'Disco Duro',
                ),
              ],
              minY: AppConstants.minChartValue,
              maxY: AppConstants.maxChartValue,
            ),
          ],
        ),
      ),
    );
  }
}
