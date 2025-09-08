import 'package:flutter/material.dart';

Color getColorForPercentage(double percentage) {
  if (percentage < 50) return Colors.green;
  if (percentage < 80) return Colors.orange;
  return Colors.red;
}

class AppConstants {
  static const Duration updateInterval = Duration(seconds: 2);
  static const int maxDataPoints = 30;
  static const double minChartValue = 0.0;
  static const double maxChartValue = 100.0;
}
