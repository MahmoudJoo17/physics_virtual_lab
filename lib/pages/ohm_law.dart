import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class OhmsLawPage extends StatefulWidget {
  const OhmsLawPage({super.key});

  @override
  State<OhmsLawPage> createState() => _OhmsLawPageState();
}

class _OhmsLawPageState extends State<OhmsLawPage> {
  double resistance = 10; // المقاومة بالأوم
  List<FlSpot> dataPoints = [];

  void _generateData() {
    dataPoints = [];
    for (double v = 0; v <= 10; v += 1) {
      double i = v / resistance;
      dataPoints.add(FlSpot(v, i));
    }
    setState(() {});
  }

  @override
  void initState() {
    super.initState();
    _generateData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Ohm's Law Experiment")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Text(
              "V = I × R",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text("Resistance (R): ${resistance.toStringAsFixed(1)} Ω"),
            Slider(
              value: resistance,
              min: 1,
              max: 20,
              divisions: 19,
              label: resistance.toStringAsFixed(1),
              onChanged: (val) {
                setState(() {
                  resistance = val;
                  _generateData();
                });
              },
            ),
            const SizedBox(height: 20),
            Expanded(
              child: LineChart(
                LineChartData(
                  borderData: FlBorderData(show: true),
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 40,
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 30,
                      ),
                    ),
                  ),
                  lineBarsData: [
                    LineChartBarData(
                      spots: dataPoints,
                      isCurved: true,
                      color: Colors.blue,
                      barWidth: 3,
                      dotData: FlDotData(show: true),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
