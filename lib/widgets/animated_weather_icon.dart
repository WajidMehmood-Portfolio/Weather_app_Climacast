import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../utils/constants.dart';

class AnimatedWeatherIcon extends StatelessWidget {
  final String condition;
  final String iconCode;
  final double size;

  const AnimatedWeatherIcon({
    super.key,
    required this.condition,
    required this.iconCode,
    this.size = 100,
  });

  @override
  Widget build(BuildContext context) {
    String mainCondition = condition.toLowerCase();
    
    if (mainCondition.contains('clear') || mainCondition.contains('sun')) {
      return _buildSunnyIcon();
    } else if (mainCondition.contains('cloud')) {
      return _buildCloudyIcon();
    } else if (mainCondition.contains('rain')) {
      return _buildRainyIcon();
    } else if (mainCondition.contains('snow')) {
      return _buildSnowyIcon();
    } else if (mainCondition.contains('thunder') || mainCondition.contains('storm')) {
      return _buildStormyIcon();
    } else if (mainCondition.contains('wind')) {
      return _buildWindyIcon();
    } else {
      return _buildDefaultIcon();
    }
  }

  Widget _buildSunnyIcon() {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Sun rays
        ...List.generate(8, (index) {
          double angle = index * 45.0 * (3.14159 / 180.0);
          return Transform.translate(
            offset: Offset(
              (size * 0.4) * (angle > 0 ? 1 : 1),
              (size * 0.4) * (angle > 0 ? 1 : 1),
            ),
            child: Container(
              width: size * 0.1,
              height: size * 0.3,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.warmYellow,
                    AppColors.warmYellow.withOpacity(0),
                  ],
                ),
                borderRadius: BorderRadius.circular(size * 0.05),
              ),
            ).animate().rotate(
              duration: 3.seconds,
              curve: Curves.linear,
            ),
          );
        }),
        
        // Main sun
        Container(
          width: size * 0.6,
          height: size * 0.6,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                AppColors.warmYellow,
                AppColors.warmYellow.withOpacity(0.7),
              ],
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.warmYellow.withOpacity(0.5),
                blurRadius: 30,
                spreadRadius: 10,
              ),
            ],
          ),
        ).animate().scaleXY(
          begin: 1.0,
          end: 1.1,
          duration: 2.seconds,
          curve: Curves.easeInOut,
        ).then().scaleXY(
          begin: 1.1,
          end: 1.0,
          duration: 2.seconds,
          curve: Curves.easeInOut,
        ),
      ],
    );
  }

  Widget _buildCloudyIcon() {
    return Stack(
      children: [
        // Floating clouds
        ...List.generate(3, (index) {
          return Positioned(
            left: index * size * 0.3,
            top: index * size * 0.1,
            child: Container(
              width: size * 0.8,
              height: size * 0.4,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.9),
                borderRadius: BorderRadius.circular(size * 0.4),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.3),
                    blurRadius: 10,
                    spreadRadius: 2,
                  ),
                ],
              ),
            ).animate().moveX(
              begin: -20,
              end: 20,
              duration: Duration(seconds: 5 + index),
              curve: Curves.easeInOut,
            ).then().moveX(
              begin: 20,
              end: -20,
              duration: Duration(seconds: 5 + index),
              curve: Curves.easeInOut,
            ),
          );
        }),
      ],
    );
  }

  Widget _buildRainyIcon() {
    return Stack(
      children: [
        _buildCloudyIcon(),
        // Rain drops
        ...List.generate(20, (index) {
          return Positioned(
            left: index * 20.0,
            top: size * 0.5,
            child: Container(
              width: 2,
              height: 10,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.primaryBlue,
                    AppColors.primaryBlue.withOpacity(0.3),
                  ],
                ),
              ),
            ).animate().moveY(
              begin: -10,
              end: size,
              duration: Duration(milliseconds: 500 + (index * 50)),
              curve: Curves.linear,
              delay: Duration(milliseconds: index * 100),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildSnowyIcon() {
    return Stack(
      children: [
        _buildCloudyIcon(),
        // Snow flakes
        ...List.generate(15, (index) {
          return Positioned(
            left: index * 25.0,
            top: size * 0.5,
            child: Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.white.withOpacity(0.5),
                    blurRadius: 5,
                  ),
                ],
              ),
            ).animate().moveY(
              begin: -10,
              end: size,
              duration: Duration(seconds: 2 + index),
              curve: Curves.linear,
            ).rotate(duration: 2.seconds),
          );
        }),
      ],
    );
  }

  Widget _buildStormyIcon() {
    return Stack(
      children: [
        _buildRainyIcon(),
        // Lightning effect
        Container(
          width: size,
          height: size,
          color: Colors.white.withOpacity(0.3),
        ).animate().fadeIn(
          duration: 100.ms,
          curve: Curves.easeOut,
        ).then().fadeOut(
          duration: 300.ms,
        ).then().fadeIn(
          duration: 100.ms,
        ).then().fadeOut(
          duration: 500.ms,
        ),
      ],
    );
  }

  Widget _buildWindyIcon() {
    return Stack(
      children: [
        _buildCloudyIcon(),
        // Wind lines
        ...List.generate(5, (index) {
          return Positioned(
            top: index * 15.0 + size * 0.3,
            left: 0,
            child: Container(
              width: size * 0.8,
              height: 2,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.white.withOpacity(0),
                    Colors.white,
                    Colors.white.withOpacity(0),
                  ],
                ),
              ),
            ).animate().moveX(
              begin: -size,
              end: size,
              duration: Duration(seconds: 2 + index),
              curve: Curves.easeInOut,
            ),
          );
        }),
      ],
    );
  }

  Widget _buildDefaultIcon() {
    return Image.network(
      'https://openweathermap.org/img/wn/$iconCode@4x.png',
      width: size,
      height: size,
    ).animate().scale(
      duration: 2.seconds,
      curve: Curves.elasticOut,
    );
  }
}