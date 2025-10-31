import 'dart:convert';
import 'dart:developer' as developer;
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/weather_models.dart';

class WeatherService {
  // OpenWeatherMap API key - Load from environment or config
  static String get _apiKey {
    // Try to get from environment variable first (recommended for production)
    const envKey = String.fromEnvironment('WEATHER_API_KEY');
    if (envKey.isNotEmpty) {
      return envKey;
    }
    // Fallback: Replace with your own API key from https://openweathermap.org/api
    const apiKey = 'YOUR_API_KEY_HERE';
    if (apiKey == 'YOUR_API_KEY_HERE') {
      throw StateError(
        'API key not configured. Please set WEATHER_API_KEY environment variable '
        'or replace YOUR_API_KEY_HERE in weather_service.dart with your actual key. '
        'Get your key from: https://openweathermap.org/api',
      );
    }
    return apiKey;
  }

  /// Fetches weather data using free OpenWeatherMap APIs:
  /// - Current Weather API
  /// - 5 Day / 3 Hour Forecast API
  Future<WeatherResponse?> fetchWeather(double lat, double lon) async {
    try {
      // Fetch current weather
      final currentUrl = Uri.parse(
        'https://api.openweathermap.org/data/2.5/weather'
        '?lat=$lat&lon=$lon&units=metric&appid=$_apiKey',
      );

      developer.log(
        'Fetching current weather from: ${currentUrl.toString().replaceAll(_apiKey, '***')}',
        name: 'WeatherService',
      );
      final currentRes = await http.get(currentUrl).timeout(const Duration(seconds: 10));
      developer.log(
        'Current weather response status: ${currentRes.statusCode}',
        name: 'WeatherService',
      );

      if (currentRes.statusCode != 200) {
        debugPrint('[WeatherService] Current weather error: ${currentRes.body}');
        // Try to parse error message from response
        try {
          final errorJson = jsonDecode(currentRes.body) as Map<String, dynamic>?;
          final errorMsg = errorJson?['message'] as String?;
          if (errorMsg != null) {
            developer.log(
              'API error message',
              name: 'WeatherService',
              error: errorMsg,
            );
          }
        } catch (_) {
          // Ignore parsing errors
        }
        return null;
      }

      // Fetch forecast
      final forecastUrl = Uri.parse(
        'https://api.openweathermap.org/data/2.5/forecast'
        '?lat=$lat&lon=$lon&units=metric&appid=$_apiKey',
      );

      developer.log(
        'Fetching forecast from: ${forecastUrl.toString().replaceAll(_apiKey, '***')}',
        name: 'WeatherService',
      );
      final forecastRes = await http.get(forecastUrl).timeout(const Duration(seconds: 10));
      developer.log(
        'Forecast response status: ${forecastRes.statusCode}',
        name: 'WeatherService',
      );

      if (forecastRes.statusCode != 200) {
        debugPrint('[WeatherService] Forecast error: ${forecastRes.body}');
        // Try to parse error message from response
        try {
          final errorJson = jsonDecode(forecastRes.body) as Map<String, dynamic>?;
          final errorMsg = errorJson?['message'] as String?;
          if (errorMsg != null) {
            developer.log(
              'API error message',
              name: 'WeatherService',
              error: errorMsg,
            );
          }
        } catch (_) {
          // Ignore parsing errors
        }
        return null;
      }

      final Map<String, dynamic> currentJson = jsonDecode(currentRes.body) as Map<String, dynamic>;
      final Map<String, dynamic> forecastJson = jsonDecode(forecastRes.body) as Map<String, dynamic>;

      return WeatherResponse.fromCombinedJson(currentJson, forecastJson);
    } catch (e, st) {
      developer.log(
        'Exception occurred',
        name: 'WeatherService',
        error: e,
        stackTrace: st,
      );
      return null;
    }
  }
}
