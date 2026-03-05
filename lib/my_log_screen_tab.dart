import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fl_chart/fl_chart.dart';

class DailyLog {
  final String dayName;
  final int percentage;

  DailyLog(this.dayName, this.percentage);
}

class MyLogScreenTab extends StatelessWidget {
  const MyLogScreenTab({super.key});

  @override
  Widget build(BuildContext context) {
    // Sample Data
    final List<DailyLog> weeklyLogs = [
      DailyLog('الأحد', 100),
      DailyLog('الاثنين', 80),
      DailyLog('الثلاثاء', 60),
      DailyLog('الأربعاء', 100),
      DailyLog('الخميس', 40),
      DailyLog('الجمعة', 90),
      DailyLog('السبت', 0),
    ];

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. TOP SECTION - Weekly Summary Card
            Container(
              padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
              decoration: BoxDecoration(
                color: const Color(0xFF1B4332),
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 10,
                    offset: Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Text(
                    'ملخص الأسبوع',
                    style: GoogleFonts.cairo(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildStatItem('7', 'أيام متتالية'),
                      _buildStatItem('85%', 'معدل الالتزام'),
                      _buildStatItem('3', 'ختمات'),
                      _buildStatItem('420', 'ذكر قُرئ'),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // 2. MIDDLE SECTION - Weekly Chart
            Text(
              'الأيام السبعة الماضية',
              style: GoogleFonts.cairo(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF1B4332),
              ),
            ),
            const SizedBox(height: 16),
            Container(
              height: 250,
              padding: const EdgeInsets.only(
                top: 24,
                bottom: 8,
                left: 16,
                right: 16,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 8,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: 100,
                  minY: 0,
                  barTouchData: BarTouchData(
                    enabled: true,
                    touchTooltipData: BarTouchTooltipData(
                      getTooltipColor: (_) => const Color(0xFF1B4332),
                      getTooltipItem: (group, groupIndex, rod, rodIndex) {
                        return BarTooltipItem(
                          '${rod.toY.round()}%',
                          GoogleFonts.cairo(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        );
                      },
                    ),
                  ),
                  titlesData: FlTitlesData(
                    show: true,
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          if (value < 0 || value >= weeklyLogs.length) {
                            return const SizedBox.shrink();
                          }
                          String dayLabel = weeklyLogs[value.toInt()].dayName;
                          String shortLabel = '';

                          if (dayLabel == 'الأحد') {
                            shortLabel = 'أحد';
                          } else if (dayLabel == 'الاثنين') {
                            shortLabel = 'اثن';
                          } else if (dayLabel == 'الثلاثاء') {
                            shortLabel = 'ثلا';
                          } else if (dayLabel == 'الأربعاء') {
                            shortLabel = 'أرب';
                          } else if (dayLabel == 'الخميس') {
                            shortLabel = 'خمس';
                          } else if (dayLabel == 'الجمعة') {
                            shortLabel = 'جمع';
                          } else if (dayLabel == 'السبت') {
                            shortLabel = 'سبت';
                          }

                          return Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Text(
                              shortLabel,
                              style: GoogleFonts.cairo(
                                color: Colors.grey[600],
                                fontWeight: FontWeight.bold,
                                fontSize: 10,
                              ),
                            ),
                          );
                        },
                        reservedSize: 30,
                      ),
                    ),
                    leftTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    getDrawingHorizontalLine: (value) =>
                        FlLine(color: Colors.grey[200], strokeWidth: 1),
                  ),
                  barGroups: weeklyLogs.asMap().entries.map((entry) {
                    final index = entry.key;
                    final log = entry.value;
                    return BarChartGroupData(
                      x: index,
                      barRods: [
                        BarChartRodData(
                          toY: log.percentage.toDouble(),
                          color: log.percentage > 0
                              ? const Color(0xFF2D6A4F)
                              : Colors.grey[300],
                          width: 16,
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(6),
                            topRight: Radius.circular(6),
                          ),
                          backDrawRodData: BackgroundBarChartRodData(
                            show: true,
                            toY: 100,
                            color: Colors.grey[100],
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ),

            const SizedBox(height: 32),

            // 3. BOTTOM SECTION - Daily Log List
            Text(
              'سجل الأيام',
              style: GoogleFonts.cairo(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF1B4332),
              ),
            ),
            const SizedBox(height: 16),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: weeklyLogs.length,
              itemBuilder: (context, index) {
                final log = weeklyLogs[index];
                return _buildDailyLogCard(log);
              },
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: GoogleFonts.cairo(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          textAlign: TextAlign.center,
          style: GoogleFonts.cairo(color: Colors.white70, fontSize: 12),
        ),
      ],
    );
  }

  Widget _buildDailyLogCard(DailyLog log) {
    Color indicatorColor;
    if (log.percentage >= 80) {
      indicatorColor = const Color(0xFF4CAF50); // Green
    } else if (log.percentage >= 40) {
      indicatorColor = const Color(0xFFFFA000); // Orange
    } else {
      indicatorColor = const Color(0xFFF44336); // Red
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 2)),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        title: Text(
          log.dayName,
          style: GoogleFonts.cairo(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: const Color(0xFF1B4332),
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${log.percentage}%',
              style: GoogleFonts.cairo(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: Colors.black87,
              ),
            ),
            const SizedBox(width: 12),
            Container(
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                color: indicatorColor,
                shape: BoxShape.circle,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
