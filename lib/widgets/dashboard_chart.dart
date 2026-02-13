import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class DashboardChart extends StatefulWidget {
  const DashboardChart({super.key});

  @override
  State<DashboardChart> createState() => _DashboardChartState();
}

class _DashboardChartState extends State<DashboardChart> {
  List<Map<String, dynamic>> loanStats = [];
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    fetchLoanStats();
  }

  Future<void> fetchLoanStats() async {
    final url = Uri.parse(
      'http://192.168.100.26:8000/api/dashboard/statistics',
    );

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data is List) {
          // pastikan selalu 7 hari
          final today = DateTime.now();
          List<Map<String, dynamic>> stats7Days = List.generate(7, (i) {
            final day = today.subtract(Duration(days: 6 - i));
            final dayStr =
                "${day.year.toString().padLeft(4, '0')}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}";
            final match = data.firstWhere(
              (item) => item['date'] == dayStr,
              orElse: () => {'count': 0, 'date': dayStr},
            );
            return {
              'date': match['date'],
              'count': (match['count'] as num).toDouble(),
            };
          });

          setState(() {
            loanStats = stats7Days;
            isLoading = false;
          });
        } else {
          setState(() {
            isLoading = false;
            errorMessage = "Data tidak sesuai format API.";
          });
        }
      } else {
        setState(() {
          isLoading = false;
          errorMessage = "Status code: ${response.statusCode}";
        });
      }
    } catch (e) {
      setState(() {
        isLoading = false;
        errorMessage = "Gagal fetch data: $e";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (errorMessage != null) {
      return Center(
        child: Text(
          errorMessage!,
          style: const TextStyle(fontSize: 16, color: Colors.redAccent),
        ),
      );
    }

    if (loanStats.isEmpty) {
      return const Center(
        child: Text(
          "Belum ada data grafik.",
          style: TextStyle(fontSize: 16, color: Colors.black54),
        ),
      );
    }

    final maxY =
        loanStats
            .map((e) => e['count'] as double)
            .reduce((a, b) => a > b ? a : b) +
        2;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 24),
        const Text(
          '📈 Grafik Peminjaman Buku (7 Hari)',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Color(0xFF0D47A1),
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 250,
          child: LineChart(
            LineChartData(
              minY: 0,
              maxY: maxY,
              lineBarsData: [
                LineChartBarData(
                  spots: List.generate(
                    loanStats.length,
                    (i) => FlSpot(i.toDouble(), loanStats[i]['count']),
                  ),
                  isCurved: true,
                  color: Colors.blue.shade700,
                  barWidth: 3,
                  belowBarData: BarAreaData(
                    show: true,
                    color: Colors.blue.shade200.withOpacity(0.3),
                  ),
                  dotData: FlDotData(show: true),
                ),
              ],
              titlesData: FlTitlesData(
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    getTitlesWidget: (value, _) {
                      int index = value.toInt();
                      if (index < 0 || index >= loanStats.length) {
                        return const SizedBox();
                      }
                      // MM-DD
                      String date = loanStats[index]['date'].substring(5);
                      return Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(date, style: const TextStyle(fontSize: 10)),
                      );
                    },
                  ),
                ),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(showTitles: true),
                ),
                rightTitles: AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                topTitles: AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
              ),
              gridData: FlGridData(
                show: true,
                drawHorizontalLine: true,
                horizontalInterval: 1,
                getDrawingHorizontalLine:
                    (value) =>
                        FlLine(color: Colors.grey.shade300, strokeWidth: 1),
              ),
              borderData: FlBorderData(
                show: true,
                border: Border(
                  left: BorderSide(color: Colors.black12),
                  bottom: BorderSide(color: Colors.black12),
                  top: BorderSide.none,
                  right: BorderSide.none,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
