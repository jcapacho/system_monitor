import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../utils/colors.dart';

class ChartLegendItem {
  final Color color;
  final String label;

  const ChartLegendItem({
    required this.color,
    required this.label,
  });
}

class UsageCard extends StatelessWidget {
  final String title;
  final double usagePercent;
  final List<String> details;
  final List<Widget>? extraWidgets;

  const UsageCard({
    Key? key,
    required this.title,
    required this.usagePercent,
    required this.details,
    this.extraWidgets,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                Text(
                  '${usagePercent.toStringAsFixed(1)}%',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: getColorForPercentage(usagePercent),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: usagePercent / 100,
              backgroundColor: Colors.grey[300],
              valueColor: AlwaysStoppedAnimation(getColorForPercentage(usagePercent)),
              minHeight: 8,
            ),
            const SizedBox(height: 12),
            ...details.map((detail) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 4.0),
              child: Text(detail),
            )),
            if (extraWidgets != null) ...extraWidgets!,
          ],
        ),
      ),
    );
  }
}

class SystemInfoCard extends StatelessWidget {
  final Map<String, String> information;

  const SystemInfoCard({
    Key? key,
    required this.information,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Información del Sistema',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 12),
            ...information.entries.map(
              (entry) => _buildInfoRow(entry.key, entry.value),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
          Text(value),
        ],
      ),
    );
  }
}

class UsageChart extends StatelessWidget {
  final List<List<FlSpot>> datasets;
  final List<ChartLegendItem> legendItems;
  final double minY;
  final double maxY;

  const UsageChart({
    Key? key,
    required this.datasets,
    required this.legendItems,
    this.minY = 0,
    this.maxY = 100,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final safeDatasets = datasets.map((d) => d.isNotEmpty ? d : [FlSpot(0, 0)]).toList();

    final firstLine = safeDatasets.isNotEmpty ? safeDatasets[0] : <FlSpot>[FlSpot(0, 0)];

    final minX = firstLine.isNotEmpty ? firstLine.first.x : 0.0;
    final maxX = firstLine.isNotEmpty ? firstLine.last.x : 30.0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Uso en Tiempo Real',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: LineChart(
                LineChartData(
                  gridData: FlGridData(show: true),
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 40,
                        getTitlesWidget: (value, meta) {
                          return Text('${value.toInt()}%');
                        },
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    topTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                  ),
                  borderData: FlBorderData(show: true),
                  minX: minX,
                  maxX: maxX,
                  minY: minY,
                  maxY: maxY,
                  lineBarsData: safeDatasets
                      .asMap()
                      .entries
                      .map(
                        (entry) => LineChartBarData(
                          spots: entry.value,
                          isCurved: true,
                          color: legendItems[entry.key].color,
                          barWidth: 2,
                          isStrokeCapRound: true,
                          dotData: FlDotData(show: false),
                        ),
                      )
                      .toList(),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ...legendItems.map((item) => _buildLegendItem(item)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegendItem(ChartLegendItem item) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10.0),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: item.color,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 6),
          Text(item.label),
        ],
      ),
    );
  }
}
