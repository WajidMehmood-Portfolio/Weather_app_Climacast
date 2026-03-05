import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/weather_model.dart';

class WeatherService {
  // Direct API key instead of from .env
  final String _apiKey = '5b4072e5d6777503de4f30f0b141b125';
  final String _baseUrl = 'https://api.openweathermap.org/data/2.5';

  Future<WeatherModel> getCurrentWeather(String cityName) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/weather?q=$cityName&appid=$_apiKey'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return WeatherModel.fromJson(data);
      } else {
        throw Exception('Failed to load weather data: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching weather: $e');
    }
  }

  Future<List<ForecastDay>> get7DayForecast(String cityName) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/forecast?q=$cityName&cnt=40&appid=$_apiKey'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List<dynamic> list = data['list'];
        
        // Group by day and get min/max temps
        Map<String, List<dynamic>> dailyData = {};
        for (var item in list) {
          final date = DateTime.fromMillisecondsSinceEpoch(item['dt'] * 1000);
          final dayKey = '${date.year}-${date.month}-${date.day}';
          
          if (!dailyData.containsKey(dayKey)) {
            dailyData[dayKey] = [];
          }
          dailyData[dayKey]!.add(item);
        }

        // Convert to ForecastDay list
        List<ForecastDay> forecast = [];
        dailyData.forEach((key, values) {
          if (values.isNotEmpty) {
            final first = values.first;
            final date = DateTime.fromMillisecondsSinceEpoch(first['dt'] * 1000);
            
            // Calculate min/max temps for the day
            double minTemp = double.infinity;
            double maxTemp = double.negativeInfinity;
            
            for (var item in values) {
              final temp = (item['main']['temp'] as num) - 273.15;
              if (temp < minTemp) minTemp = temp;
              if (temp > maxTemp) maxTemp = temp;
            }
            
            forecast.add(ForecastDay(
              date: date,
              maxTemp: maxTemp,
              minTemp: minTemp,
              condition: first['weather'][0]['description'],
              iconCode: first['weather'][0]['icon'],
            ));
          }
        });

        // Return first 7 days
        return forecast.take(7).toList();
      } else {
        throw Exception('Failed to load forecast data');
      }
    } catch (e) {
      throw Exception('Error fetching forecast: $e');
    }
  }

  Future<WeatherModel> getWeatherByLocation(double lat, double lon) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/weather?lat=$lat&lon=$lon&appid=$_apiKey'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return WeatherModel.fromJson(data);
      } else {
        throw Exception('Failed to load weather data');
      }
    } catch (e) {
      throw Exception('Error fetching weather: $e');
    }
  }
}