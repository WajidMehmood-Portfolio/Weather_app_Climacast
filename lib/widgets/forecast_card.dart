import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/weather_model.dart';
import '../utils/constants.dart';

class ForecastCard extends StatelessWidget {
  final List<ForecastDay> forecast;

  const ForecastCard({super.key, required this.forecast});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primaryBlue.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.calendar_today,
                    size: 16, color: AppColors.primaryBlue),
              ),
              const SizedBox(width: 12),
              Text(
                '7-Day Forecast',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Forecast List
          SizedBox(
            height: 110,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: forecast.length,
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: _buildForecastItem(forecast[index], index),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildForecastItem(ForecastDay day, int index) {
    return Container(
      width: 75,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        gradient: index == 0
            ? LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.warmYellow.withOpacity(0.15),
                  Colors.transparent,
                ],
              )
            : null,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Day label
          Text(
            index == 0 ? 'Now' : DateFormat('E').format(day.date),
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: index == 0 ? FontWeight.w600 : FontWeight.normal,
              color: index == 0 ? AppColors.warmYellow : Colors.grey[700],
            ),
          ),
          const SizedBox(height: 6),

          // Weather icon
          Image.network(
            'https://openweathermap.org/img/wn/${day.iconCode}.png',
            width: 32,
            height: 32,
            fit: BoxFit.contain,
          ),
          const SizedBox(height: 6),

          // Temperatures
          Text(
            '${day.maxTemp.toStringAsFixed(0)}°',
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            '${day.minTemp.toStringAsFixed(0)}°',
            style: GoogleFonts.poppins(
              fontSize: 10,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }
}
