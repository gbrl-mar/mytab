import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'database_helper.dart';

class GrafikPengeluaran extends StatefulWidget {
  @override
  _GrafikPengeluaranState createState() => _GrafikPengeluaranState();
}

class _GrafikPengeluaranState extends State<GrafikPengeluaran> {
  final DatabaseHelper dbHelper = DatabaseHelper();
  List<FlSpot> dataPoints = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    List<Map<String, dynamic>> transaksi = await dbHelper.getTransaksi();
    List<FlSpot> points = [];

    for (int i = 0; i < transaksi.length; i++) {
      points.add(FlSpot(i.toDouble(), transaksi[i]['harga'].toDouble()));
    }

    setState(() {
      dataPoints = points;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Grafik Pengeluaran")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: dataPoints.isEmpty
            ? Center(child: Text("Belum ada data pengeluaran"))
            : LineChart(
                LineChartData(
                  gridData: FlGridData(show: true), // Tampilkan grid
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 40,
                        getTitlesWidget: (value, meta) {
                          return Text('Rp ${value.toInt()}',
                              style: TextStyle(fontSize: 12));
                        },
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 22,
                        getTitlesWidget: (value, meta) {
                          return Text('T${value.toInt()}',
                              style: TextStyle(fontSize: 12));
                        },
                      ),
                    ),
                  ),
                  borderData: FlBorderData(
                    show: true,
                    border: Border.all(color: Colors.black, width: 1),
                  ),
                  lineBarsData: [
                    LineChartBarData(
                      spots: dataPoints,
                      isCurved: true,
                      color: Colors.blue,
                      barWidth: 3,
                      isStrokeCapRound: true,
                      belowBarData: BarAreaData(show: true, color: Colors.blue.withOpacity(0.3)),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
