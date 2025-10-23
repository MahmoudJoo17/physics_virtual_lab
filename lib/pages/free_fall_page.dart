import 'package:flutter/material.dart';
import 'dart:math';
import 'package:fl_chart/fl_chart.dart'; // مكتبة الرسم البياني

class FreeFallPage extends StatefulWidget {
  const FreeFallPage({super.key});

  @override
  State<FreeFallPage> createState() => _FreeFallPageState();
}

class _FreeFallPageState extends State<FreeFallPage>
    with SingleTickerProviderStateMixin {
  final TextEditingController _timeController = TextEditingController();
  double? height;
  late AnimationController _controller;
  late Animation<double> _animation;
  List<FlSpot> graphPoints = [];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );

    _animation = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  void calculateHeight() {
    double g = 9.8;
    double? t = double.tryParse(_timeController.text);
    if (t != null) {
      setState(() {
        height = 0.5 * g * pow(t, 2);
        _controller.reset();
        _controller.forward();

        // توليد نقاط للرسم البياني
        graphPoints = [];
        for (double i = 0; i <= t; i += t / 10) {
          double h = 0.5 * g * pow(i, 2);
          graphPoints.add(FlSpot(i, h));
        }
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _timeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0F2027), Color(0xFF203A43), Color(0xFF2C5364)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white.withOpacity(0.3)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Free Fall Experiment',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Enter time (seconds):',
                    style: TextStyle(fontSize: 18, color: Colors.white70),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _timeController,
                    keyboardType: TextInputType.number,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.white.withOpacity(0.15),
                      hintText: 'Enter time in seconds',
                      hintStyle: const TextStyle(color: Colors.white54),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: calculateHeight,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blueAccent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 40,
                        vertical: 14,
                      ),
                    ),
                    child: const Text(
                      'Run Experiment',
                      style: TextStyle(fontSize: 16, color: Colors.white),
                    ),
                  ),
                  const SizedBox(height: 30),
                  if (height != null)
                    Column(
                      children: [
                        // الكرة المتساقطة
                        SizedBox(
                          height: 150,
                          child: AnimatedBuilder(
                            animation: _animation,
                            builder: (context, child) {
                              double fallY = _animation.value * 100;
                              return Transform.translate(
                                offset: Offset(0, fallY),
                                child: const Icon(
                                  Icons.circle,
                                  size: 40,
                                  color: Colors.yellow,
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Height = ${height!.toStringAsFixed(2)} meters',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.lightGreenAccent,
                          ),
                        ),
                        const SizedBox(height: 30),
                        if (graphPoints.isNotEmpty)
                          SizedBox(
                            height: 250,
                            child: LineChart(
                              LineChartData(
                                backgroundColor: Colors.transparent,
                                gridData: FlGridData(show: true),
                                borderData: FlBorderData(show: true),
                                titlesData: FlTitlesData(
                                  leftTitles: AxisTitles(
                                    sideTitles: SideTitles(showTitles: true),
                                  ),
                                  bottomTitles: AxisTitles(
                                    sideTitles: SideTitles(showTitles: true),
                                  ),
                                ),
                                lineBarsData: [
                                  LineChartBarData(
                                    isCurved: true,
                                    color: Colors.lightBlueAccent,
                                    barWidth: 3,
                                    dotData: FlDotData(show: true),
                                    spots: graphPoints,
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
