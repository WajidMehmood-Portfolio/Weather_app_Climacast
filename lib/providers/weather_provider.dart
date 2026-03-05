import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/weather_model.dart';
import '../services/weather_service.dart';
import '../utils/constants.dart';

class WeatherProvider extends ChangeNotifier {
  WeatherModel? _currentWeather;
  List<String> _favoriteCities = [];
  bool _isLoading = false;
  bool _isLocationLoading = false; // Separate loading for location
  String? _error;
  bool _isDarkMode = false;

  final WeatherService _weatherService = WeatherService();

  WeatherModel? get currentWeather => _currentWeather;
  List<String> get favoriteCities => _favoriteCities;
  bool get isLoading => _isLoading;
  bool get isLocationLoading => _isLocationLoading;
  String? get error => _error;
  bool get isDarkMode => _isDarkMode;

  WeatherProvider() {
    loadFavoriteCities();
    loadLastWeatherData();
  }

  Future<void> getWeatherForCity(String cityName) async {
    _setLoading(true);
    _clearError();

    try {
      _currentWeather = await _weatherService.getCurrentWeather(cityName);
      final forecast = await _weatherService.get7DayForecast(cityName);
      _currentWeather?.forecast = forecast;
      _saveLastWeatherData();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> getWeatherForCurrentLocation() async {
    _setLocationLoading(true);
    _clearError();

    try {
      // Check if location services are enabled
      bool isLocationServiceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!isLocationServiceEnabled) {
        throw Exception('Location services are disabled. Please enable them.');
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          throw Exception('Location permissions are denied');
        }
      }

      if (permission == LocationPermission.deniedForever) {
        throw Exception('Location permissions are permanently denied. Please enable them in settings.');
      }

      // Get location with better accuracy settings
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.best,
        timeLimit: const Duration(seconds: 10),
      ).timeout(
        const Duration(seconds: 15),
        onTimeout: () {
          throw Exception('Location request timed out. Please try again.');
        },
      );

      _currentWeather = await _weatherService.getWeatherByLocation(
        position.latitude,
        position.longitude,
      );
      
      final forecast = await _weatherService.get7DayForecast(_currentWeather!.cityName);
      _currentWeather?.forecast = forecast;
      _saveLastWeatherData();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLocationLoading(false);
    }
  }

  Future<void> addToFavorites(String cityName) async {
    if (!_favoriteCities.contains(cityName)) {
      _favoriteCities.add(cityName);
      await _saveFavoriteCities();
      notifyListeners();
    }
  }

  Future<void> removeFromFavorites(String cityName) async {
    _favoriteCities.remove(cityName);
    await _saveFavoriteCities();
    notifyListeners();
  }

  Future<void> _saveFavoriteCities() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(StorageKeys.favoriteCities, _favoriteCities);
  }

  Future<void> loadFavoriteCities() async {
    final prefs = await SharedPreferences.getInstance();
    _favoriteCities = prefs.getStringList(StorageKeys.favoriteCities) ?? [];
    notifyListeners();
  }

  Future<void> loadLastWeatherData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? data = prefs.getString(StorageKeys.lastWeatherData);
      if (data != null) {
        final Map<String, dynamic> decodedJson = json.decode(data);
        _currentWeather = WeatherModel(
          cityName: decodedJson['cityName'],
          temperature: decodedJson['temperature'],
          condition: decodedJson['condition'],
          iconCode: decodedJson['iconCode'],
          humidity: decodedJson['humidity'],
          windSpeed: decodedJson['windSpeed'],
          lastUpdated: DateTime.parse(decodedJson['lastUpdated']),
          forecast: [],
        );
        notifyListeners();
      }
    } catch (e) {
      print('Error loading last weather data: $e');
    }
  }

  Future<void> _saveLastWeatherData() async {
    if (_currentWeather != null) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        StorageKeys.lastWeatherData,
        json.encode(_currentWeather!.toJson()),
      );
    }
  }

  void toggleDarkMode() {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setLocationLoading(bool value) {
    _isLocationLoading = value;
    notifyListeners();
  }

  void _clearError() {
    _error = null;
    notifyListeners();
  }
}