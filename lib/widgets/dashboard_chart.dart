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
        final List<dynamic> data = json.decode(response.body);
        setState(() {
          loanStats =
              data
                  .map((item) => {'date': item['date'], 'count': item['count']})
                  .toList();
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (loanStats.isEmpty) {
      return const Text("Tidak ada data grafik.");
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 32),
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
              titlesData: FlTitlesData(
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    getTitlesWidget: (value, _) {
                      int index = value.toInt();
                      if (index < 0 || index >= loanStats.length)
                        return const SizedBox();
                      String date = loanStats[index]['date'].substring(
                        5,
                      ); // ambil MM-DD
                      return Text(date, style: const TextStyle(fontSize: 10));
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
              borderData: FlBorderData(show: true),
              lineBarsData: [
                LineChartBarData(
                  isCurved: true,
                  color: Colors.blueAccent,
                  belowBarData: BarAreaData(
                    show: true,
                    color: Colors.lightBlueAccent.withOpacity(0.3),
                  ),
                  spots: [
                    for (int i = 0; i < loanStats.length; i++)
                      FlSpot(
                        i.toDouble(),
                        (loanStats[i]['count'] as num).toDouble(),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
