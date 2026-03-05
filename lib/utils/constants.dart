import 'package:flutter/material.dart';

class AppColors {
  static const Color primaryBlue = Color(0xFF4A90E2);
  static const Color warmYellow = Color(0xFFF5A623);
  static const Color deepNavy = Color(0xFF1C1C3C);
}

class ApiConstants {
  static const String baseUrl = 'https://api.openweathermap.org/data/2.5';
  static const String iconUrl = 'https://openweathermap.org/img/wn';
}

class StorageKeys {
  static const String favoriteCities = 'favorite_cities';
  static const String lastWeatherData = 'last_weather_data';
}