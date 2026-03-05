import 'package:flutter/material.dart';
import '../utils/constants.dart';

class AnimatedBackground extends StatelessWidget {
  final Widget child;
  final String weatherCondition;

  const AnimatedBackground({
    super.key,
    required this.child,
    required this.weatherCondition,
  });

  @override
  Widget build(BuildContext context) {
    String condition = weatherCondition.toLowerCase();
    
    // Choose gradient based on weather
    Gradient getGradient() {
      if (condition.contains('clear') || condition.contains('sun')) {
        return LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.orange.shade300,
            AppColors.primaryBlue,
            AppColors.deepNavy,
          ],
          stops: const [0.0, 0.5, 1.0],
        );
      } else if (condition.contains('cloud')) {
        return LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.grey.shade300,
            Colors.grey.shade600,
            AppColors.deepNavy,
          ],
        );
      } else if (condition.contains('rain')) {
        return LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.blueGrey.shade300,
            Colors.blueGrey.shade600,
            AppColors.deepNavy,
          ],
        );
      } else if (condition.contains('snow')) {
        return LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white70,
            Colors.blueGrey.shade100,
            Colors.blueGrey.shade300,
          ],
        );
      } else {
        return const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.primaryBlue,
            AppColors.deepNavy,
          ],
        );
      }
    }

    return AnimatedContainer(
      duration: const Duration(seconds: 2),
      curve: Curves.easeInOut,
      decoration: BoxDecoration(
        gradient: getGradient(),
      ),
      child: Stack(
        children: [
          // Floating particles based on weather
          if (condition.contains('rain')) _buildRainParticles(),
          if (condition.contains('snow')) _buildSnowParticles(),
          if (condition.contains('cloud')) _buildCloudParticles(),
          if (condition.contains('clear') || condition.contains('sun'))
            _buildSunParticles(),
          
          // Main content
          child,
        ],
      ),
    );
  }

  Widget _buildRainParticles() {
    return Positioned.fill(
      child: CustomPaint(
        painter: RainPainter(),
      ),
    );
  }

  Widget _buildSnowParticles() {
    return Positioned.fill(
      child: CustomPaint(
        painter: SnowPainter(),
      ),
    );
  }

  Widget _buildCloudParticles() {
    return Positioned.fill(
      child: CustomPaint(
        painter: CloudPainter(),
      ),
    );
  }

  Widget _buildSunParticles() {
    return Positioned.fill(
      child: CustomPaint(
        painter: SunPainter(),
      ),
    );
  }
}

// Custom Painters for particles
class RainPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.3)
      ..strokeWidth = 2;

    for (int i = 0; i < 50; i++) {
      double x = (i * 37.0) % size.width;
      double y = (DateTime.now().millisecondsSinceEpoch / 10 % size.height);
      
      canvas.drawLine(
        Offset(x, y),
        Offset(x - 5, y + 15),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class SnowPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.6)
      ..style = PaintingStyle.fill;

    for (int i = 0; i < 30; i++) {
      double x = (i * 47.0 + DateTime.now().millisecondsSinceEpoch / 20) % size.width;
      double y = (i * 33.0) % size.height;
      
      canvas.drawCircle(Offset(x, y), 3, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class CloudPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.1)
      ..style = PaintingStyle.fill;

    for (int i = 0; i < 5; i++) {
      double x = (i * 150.0 + DateTime.now().millisecondsSinceEpoch / 50) % (size.width + 200) - 100;
      double y = (i * 80.0) % size.height;
      
      canvas.drawCircle(Offset(x, y), 40, paint);
      canvas.drawCircle(Offset(x + 30, y - 10), 35, paint);
      canvas.drawCircle(Offset(x - 30, y - 10), 35, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class SunPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.yellow.withOpacity(0.1)
      ..style = PaintingStyle.fill;

    double centerX = size.width * 0.8;
    double centerY = size.height * 0.2;
    
    for (int i = 0; i < 12; i++) {
      double angle = i * 30.0 * (3.14159 / 180.0) + 
          (DateTime.now().millisecondsSinceEpoch / 1000);
      
      double x = centerX + 80 * (angle > 0 ? 1 : 1);
      double y = centerY + 80 * (angle > 0 ? 1 : 1);
      
      canvas.drawCircle(Offset(x, y), 15, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}