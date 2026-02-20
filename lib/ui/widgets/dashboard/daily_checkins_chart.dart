import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gym_management_app/ui/config/theme.dart';

class DailyCheckInsChart extends StatelessWidget {
  final String period;

  const DailyCheckInsChart({super.key, this.period = 'Weekly'});

  @override
  Widget build(BuildContext context) {
    return LineChart(
      LineChartData(
        gridData: FlGridData(
          drawVerticalLine: false,
          horizontalInterval: 1,
          getDrawingHorizontalLine: (value) {
            return FlLine(
              color: AppTheme.outlineLight.withOpacity(0.3),
              strokeWidth: 1,
            );
          },
        ),
        titlesData: FlTitlesData(
          rightTitles: const AxisTitles(),
          topTitles: const AxisTitles(),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 30,
              interval: period == 'Daily' ? 4 : 1,
              getTitlesWidget: (value, meta) {
                String text = '';
                final int index = value.toInt();

                if (period == 'Daily') {
                  // Hourly view for 24 hours
                  switch (index) {
                    case 0:
                      text = '00:00';
                      break;
                    case 6:
                      text = '06:00';
                      break;
                    case 12:
                      text = '12:00';
                      break;
                    case 18:
                      text = '18:00';
                      break;
                    case 23:
                      text = '23:59';
                      break;
                  }
                } else if (period == 'Weekly') {
                  // This week: MON to SUN
                  const days = [
                    'MON',
                    'TUE',
                    'WED',
                    'THU',
                    'FRI',
                    'SAT',
                    'SUN',
                  ];
                  if (index >= 0 && index < days.length) {
                    text = days[index];
                  }
                } else if (period == 'Monthly') {
                  // This month: WEEK 1 to WEEK 4
                  if (index >= 0 && index <= 3) {
                    text = 'WEEK ${index + 1}';
                  }
                }

                if (text.isEmpty) return const SizedBox.shrink();

                return Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: Text(
                    text,
                    style: GoogleFonts.inter(
                      color: AppTheme.textSecondary,
                      fontWeight: FontWeight.bold,
                      fontSize: 10,
                    ),
                  ),
                );
              },
            ),
          ),
          leftTitles: const AxisTitles(),
        ),
        borderData: FlBorderData(show: false),
        minX: 0,
        maxX: _getMaxX(),
        minY: 0,
        maxY: 6,
        lineBarsData: [
          LineChartBarData(
            spots: _getDataSpots(),
            isCurved: true,
            color: AppTheme.primaryBlue,
            barWidth: 3,
            isStrokeCapRound: true,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                colors: [
                  AppTheme.primaryBlue.withOpacity(0.2),
                  AppTheme.primaryBlue.withOpacity(0),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
          LineChartBarData(
            spots: _getSecondaryDataSpots(),
            isCurved: true,
            color: Colors.orange.withOpacity(0.5),
            isStrokeCapRound: true,
            dashArray: [5, 5],
            dotData: const FlDotData(show: false),
          ),
        ],
      ),
    );
  }

  double _getMaxX() {
    switch (period) {
      case 'Daily':
        return 23;
      case 'Weekly':
        return 6;
      case 'Monthly':
        return 3;
      default:
        return 6;
    }
  }

  List<FlSpot> _getDataSpots() {
    switch (period) {
      case 'Daily':
        // Peak hours in a gym (early morning and evening)
        return const [
          FlSpot(0, 0.5),
          FlSpot(3, 0.2),
          FlSpot(6, 4.5),
          FlSpot(9, 3),
          FlSpot(12, 1.8),
          FlSpot(15, 2.2),
          FlSpot(18, 5.5),
          FlSpot(21, 3.5),
          FlSpot(23, 1),
        ];
      case 'Weekly':
        return const [
          FlSpot(0, 3),
          FlSpot(1, 4.5),
          FlSpot(2, 3.8),
          FlSpot(3, 5),
          FlSpot(4, 4.2),
          FlSpot(5, 5.8),
          FlSpot(6, 4),
        ];
      case 'Monthly':
        return const [
          FlSpot(0, 1.5),
          FlSpot(1, 4),
          FlSpot(2, 4.8),
          FlSpot(3, 2),
        ];
      default:
        return const [];
    }
  }

  List<FlSpot> _getSecondaryDataSpots() {
    switch (period) {
      case 'Daily':
        return const [
          FlSpot(0, 0.2),
          FlSpot(3, 0.1),
          FlSpot(6, 2.5),
          FlSpot(9, 1.5),
          FlSpot(12, 1),
          FlSpot(15, 1.2),
          FlSpot(18, 3.5),
          FlSpot(21, 2),
          FlSpot(23, 0.5),
        ];
      case 'Weekly':
        return const [
          FlSpot(0, 2),
          FlSpot(1, 2.8),
          FlSpot(2, 2.5),
          FlSpot(3, 3),
          FlSpot(4, 2.8),
          FlSpot(5, 4.2),
          FlSpot(6, 2.5),
        ];
      case 'Monthly':
        return const [
          FlSpot(0, 0.8),
          FlSpot(1, 1.5),
          FlSpot(2, 2.2),
          FlSpot(3, 1.2),
        ];
      default:
        return const [];
    }
  }
}
