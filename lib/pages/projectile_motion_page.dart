import 'package:flutter/material.dart';
import 'dart:math';
import 'dart:async';

class ProjectileMotionPage extends StatefulWidget {
  const ProjectileMotionPage({super.key});

  @override
  State<ProjectileMotionPage> createState() => _ProjectileMotionPageState();
}

class _ProjectileMotionPageState extends State<ProjectileMotionPage>
    with SingleTickerProviderStateMixin {
  final TextEditingController velocityController = TextEditingController();
  final TextEditingController angleController = TextEditingController();

  double? v, angle, timeOfFlight, maxHeight, range;
  double t = 0; // الوقت الحالي للحركة
  Timer? timer;
  bool isRunning = false;

  // حساب النتائج
  void calculateMotion() {
    final velocity = double.tryParse(velocityController.text);
    final ang = double.tryParse(angleController.text);

    if (velocity == null || ang == null) return;

    const g = 9.8;
    final rad = ang * pi / 180;

    final tFlight = (2 * velocity * sin(rad)) / g;
    final h = (velocity * velocity * pow(sin(rad), 2)) / (2 * g);
    final r = (velocity * velocity * sin(2 * rad)) / g;

    setState(() {
      v = velocity;
      angle = rad;
      timeOfFlight = tFlight;
      maxHeight = h;
      range = r;
      t = 0;
      isRunning = false;
    });
  }

  void startAnimation() {
    if (v == null || angle == null || timeOfFlight == null) return;

    setState(() => isRunning = true);

    timer?.cancel();
    timer = Timer.periodic(const Duration(milliseconds: 30), (Timer tmr) {
      setState(() {
        t += 0.05;
        if (t > timeOfFlight!) {
          tmr.cancel();
          isRunning = false;
        }
      });
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const g = 9.8;
    final double? x = v != null ? v! * cos(angle!) * t : 0;
    final double? y = v != null ? (v! * sin(angle!) * t - 0.5 * g * t * t) : 0;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Projectile Motion"),
        backgroundColor: Colors.deepPurple,
        centerTitle: true,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF1f1c2c), Color(0xFF928DAB)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          children: [
            const SizedBox(height: 20),
            const Text(
              "Projectile Motion Experiment",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  TextField(
                    controller: velocityController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: "Initial Velocity (m/s)",
                      filled: true,
                      fillColor: Colors.white24,
                      border: OutlineInputBorder(),
                      labelStyle: TextStyle(color: Colors.white),
                    ),
                    style: const TextStyle(color: Colors.white),
                  ),
                  const SizedBox(height: 15),
                  TextField(
                    controller: angleController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: "Angle (degrees)",
                      filled: true,
                      fillColor: Colors.white24,
                      border: OutlineInputBorder(),
                      labelStyle: TextStyle(color: Colors.white),
                    ),
                    style: const TextStyle(color: Colors.white),
                  ),
                  const SizedBox(height: 15),
                  ElevatedButton(
                    onPressed: () {
                      calculateMotion();
                      startAnimation();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.tealAccent[700],
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 14,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: const Text("Run Experiment"),
                  ),
                  const SizedBox(height: 10),
                  if (maxHeight != null)
                    Column(
                      children: [
                        Text(
                          "Max Height: ${maxHeight!.toStringAsFixed(2)} m",
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          "Range: ${range!.toStringAsFixed(2)} m",
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          "Time of Flight: ${timeOfFlight!.toStringAsFixed(2)} s",
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
            const SizedBox(height: 30),
            Expanded(
              child: CustomPaint(
                painter: ProjectilePainter(
                  v: v,
                  angle: angle,
                  timeOfFlight: timeOfFlight,
                  currentX: x ?? 0,
                  currentY: y ?? 0,
                ),
                child: Container(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ProjectilePainter extends CustomPainter {
  final double? v, angle, timeOfFlight;
  final double currentX, currentY;

  ProjectilePainter({
    required this.v,
    required this.angle,
    required this.timeOfFlight,
    required this.currentX,
    required this.currentY,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paintAxis = Paint()
      ..color = Colors.white
      ..strokeWidth = 1.5;

    final paintPath = Paint()
      ..color = Colors.orangeAccent
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final paintBall = Paint()..color = Colors.redAccent;

    // ارسم المحاور
    canvas.drawLine(
      Offset(40, size.height - 40),
      Offset(size.width, size.height - 40),
      paintAxis,
    );
    canvas.drawLine(Offset(40, size.height - 40), Offset(40, 0), paintAxis);

    if (v == null || angle == null || timeOfFlight == null) return;

    const g = 9.8;
    final path = Path();
    bool started = false;

    for (double t = 0; t <= timeOfFlight!; t += 0.1) {
      final x = v! * cos(angle!) * t;
      final y = v! * sin(angle!) * t - 0.5 * g * t * t;

      final px = 40 + x * 10; // تكبير المحور
      final py = size.height - 40 - y * 10;

      if (!started) {
        path.moveTo(px, py);
        started = true;
      } else {
        path.lineTo(px, py);
      }
    }

    canvas.drawPath(path, paintPath);

    // ارسم الكرة المتحركة
    final bx = 40 + currentX * 10;
    final by = size.height - 40 - currentY * 10;
    canvas.drawCircle(Offset(bx, by), 8, paintBall);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => true;
}
