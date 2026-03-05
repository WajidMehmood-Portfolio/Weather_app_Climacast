class WeatherModel {
  final String cityName;
  final double temperature;
  final String condition;
  final String iconCode;
  final int humidity;
  final double windSpeed;
  final DateTime lastUpdated;
  List<ForecastDay> forecast;

  WeatherModel({
    required this.cityName,
    required this.temperature,
    required this.condition,
    required this.iconCode,
    required this.humidity,
    required this.windSpeed,
    required this.lastUpdated,
    required this.forecast,
  });

  factory WeatherModel.fromJson(Map<String, dynamic> json) {
    return WeatherModel(
      cityName: json['name'],
      temperature: (json['main']['temp'] as num) - 273.15, // Kelvin to Celsius
      condition: json['weather'][0]['description'],
      iconCode: json['weather'][0]['icon'],
      humidity: json['main']['humidity'],
      windSpeed: json['wind']['speed'],
      lastUpdated: DateTime.now(),
      forecast: [], // Will be populated separately
    );
  }

  Map<String, dynamic> toJson() => {
    'cityName': cityName,
    'temperature': temperature,
    'condition': condition,
    'iconCode': iconCode,
    'humidity': humidity,
    'windSpeed': windSpeed,
    'lastUpdated': lastUpdated.toIso8601String(),
  };
}

class ForecastDay {
  final DateTime date;
  final double maxTemp;
  final double minTemp;
  final String condition;
  final String iconCode;

  ForecastDay({
    required this.date,
    required this.maxTemp,
    required this.minTemp,
    required this.condition,
    required this.iconCode,
  });

  factory ForecastDay.fromJson(Map<String, dynamic> json) {
    return ForecastDay(
      date: DateTime.fromMillisecondsSinceEpoch(json['dt'] * 1000),
      maxTemp: (json['temp']['max'] as num) - 273.15,
      minTemp: (json['temp']['min'] as num) - 273.15,
      condition: json['weather'][0]['description'],
      iconCode: json['weather'][0]['icon'],
    );
  }
}