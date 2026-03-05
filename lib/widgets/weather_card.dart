import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:animated_text_kit/animated_text_kit.dart';
import '../models/weather_model.dart';
import '../providers/weather_provider.dart';
import '../utils/constants.dart';
import 'animated_weather_icon.dart';

class WeatherCard extends StatelessWidget {
  final WeatherModel weather;

  const WeatherCard({super.key, required this.weather});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(
                color: Colors.white.withOpacity(0.3),
                width: 1.5,
              ),
            ),
            child: Column(
              children: [
                _buildHeader(context),
                const SizedBox(height: 20),
                _buildMainWeather(),
                const SizedBox(height: 20),
                _buildCondition(),
                const SizedBox(height: 20),
                _buildDetails(),
              ],
            ),
          ),
        ),
      ),
    ).animate().fadeIn(
      duration: 600.ms,
      curve: Curves.easeOut,
    ).scale(
      begin: const Offset(0.9, 0.9),
      end: const Offset(1, 1),
      duration: 500.ms,
      curve: Curves.elasticOut,
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.location_on, color: Colors.white, size: 20),
                const SizedBox(width: 8),
                Text(
                  weather.cityName,
                  style: GoogleFonts.poppins(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ).animate().shake(
                  duration: 500.ms,
                  hz: 5,
                  curve: Curves.easeInOut,
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              _formatTime(weather.lastUpdated),
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: Colors.white70,
              ),
            ).animate().fadeIn(delay: 300.ms),
          ],
        ),
        Consumer<WeatherProvider>(
          builder: (context, provider, child) {
            final isFavorite = provider.favoriteCities.contains(weather.cityName);
            return GestureDetector(
              onTap: () {
                if (isFavorite) {
                  provider.removeFromFavorites(weather.cityName);
                  _showSnackBar(context, 'Removed from favorites');
                } else {
                  provider.addToFavorites(weather.cityName);
                  _showSnackBar(context, 'Added to favorites');
                }
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                curve: Curves.elasticOut,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: (isFavorite ? Colors.red : Colors.grey).withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: isFavorite ? Colors.red : Colors.white,
                  size: 24,
                ),
              ).animate().scale(
                duration: 300.ms,
                curve: Curves.elasticOut,
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildMainWeather() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Animated Weather Icon
        SizedBox(
          width: 120,
          height: 120,
          child: AnimatedWeatherIcon(
            condition: weather.condition,
            iconCode: weather.iconCode,
            size: 120,
          ),
        ),
        const SizedBox(width: 20),
        // Temperature
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  weather.temperature.toStringAsFixed(1),
                  style: GoogleFonts.poppins(
                    fontSize: 64,
                    fontWeight: FontWeight.w300,
                    color: Colors.white,
                  ),
                ).animate().scale(
                  duration: 600.ms,
                  curve: Curves.elasticOut,
                ),
                Text(
                  '°',
                  style: GoogleFonts.poppins(
                    fontSize: 32,
                    fontWeight: FontWeight.w300,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
            AnimatedTextKit(
              animatedTexts: [
                TyperAnimatedText(
                  'Celsius',
                  textStyle: GoogleFonts.poppins(
                    fontSize: 14,
                    color: Colors.white70,
                  ),
                  speed: const Duration(milliseconds: 100),
                ),
              ],
              isRepeatingAnimation: false,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCondition() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.white.withOpacity(0.2),
            Colors.white.withOpacity(0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: Colors.white.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Text(
        weather.condition.toUpperCase(),
        style: GoogleFonts.poppins(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
    ).animate().shimmer(
      duration: 2.seconds,
      colors: [
        Colors.white,
        Colors.white.withOpacity(0.5),
        Colors.white,
      ],
    );
  }

  Widget _buildDetails() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildDetailItem(
            icon: Icons.water_drop,
            label: 'Humidity',
            value: '${weather.humidity}%',
            color: AppColors.primaryBlue,
          ),
          Container(
            height: 30,
            width: 1,
            color: Colors.white.withOpacity(0.3),
          ),
          _buildDetailItem(
            icon: Icons.air,
            label: 'Wind',
            value: '${weather.windSpeed} m/s',
            color: Colors.green.shade300,
          ),
        ],
      ),
    ).animate().fadeIn(delay: 200.ms);
  }

  Widget _buildDetailItem({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 8),
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 12,
            color: Colors.white70,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  void _showSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.green),
            const SizedBox(width: 10),
            Text(message, style: GoogleFonts.poppins()),
          ],
        ),
        duration: const Duration(seconds: 1),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        backgroundColor: Colors.white,
      ),
    );
  }

  String _formatTime(DateTime time) {
    return 'Updated at ${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }
}