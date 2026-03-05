import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'constants.dart';

class WeatherAnimations {
  // Sun animation with rotation and pulse
  static Widget sunAnimation({required Widget child}) {
    return child
        .animate()
        .rotate(duration: 20.seconds, curve: Curves.linear)
        .then()
        .scaleXY(
          begin: 1.0,
          end: 1.1,
          duration: 2.seconds,
          curve: Curves.easeInOut,
        )
        .then()
        .scaleXY(
          begin: 1.1,
          end: 1.0,
          duration: 2.seconds,
          curve: Curves.easeInOut,
        )
        .then()
        .shimmer(duration: 3.seconds, color: Colors.yellow.withOpacity(0.3));
  }

  // Cloud floating animation
  static Widget cloudAnimation({required Widget child, double offset = 20}) {
    return child
        .animate()
        .moveY(
          begin: -offset,
          end: offset,
          duration: 8.seconds,
          curve: Curves.easeInOut,
        )
        .then()
        .moveY(
          begin: offset,
          end: -offset,
          duration: 8.seconds,
          curve: Curves.easeInOut,
        );
  }

  // Rain drops animation
  static Widget rainAnimation({required Widget child}) {
    return child
        .animate()
        .moveY(
          begin: -20,
          end: 20,
          duration: 1.seconds,
          curve: Curves.linear,
        )
        .fadeOut(duration: 500.ms)
        .then()
        .fadeIn(duration: 100.ms);
  }

  // Wind flow animation
  static Widget windAnimation({required Widget child}) {
    return child
        .animate()
        .moveX(
          begin: -10,
          end: 10,
          duration: 2.seconds,
          curve: Curves.easeInOut,
        )
        .then()
        .moveX(
          begin: 10,
          end: -10,
          duration: 2.seconds,
          curve: Curves.easeInOut,
        );
  }

  // Gradient pulse animation
  static Widget gradientPulse({required Widget child}) {
    return child
        .animate()
        .shimmer(duration: 3.seconds, colors: [
          Colors.white,
          AppColors.primaryBlue.withOpacity(0.3),
          Colors.white,
        ]);
  }
}