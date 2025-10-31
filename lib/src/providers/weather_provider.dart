// lib/src/providers/weather_provider.dart
import 'package:flutter/material.dart';
import '../services/weather_service.dart';
import '../models/weather_models.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

class WeatherProvider extends ChangeNotifier {
  WeatherResponse? data;
  bool loading = false;
  String locationName = '';
  String lastError = '';

  final WeatherService _service = WeatherService();

  Future<void> loadForCurrentLocation() async {
    loading = true;
    lastError = '';
    notifyListeners();

    try {
      // get device location
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        lastError = 'Location services are disabled. Please enable location on your device.';
        loading = false;
        notifyListeners();
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          lastError = 'Location permission denied. Please grant permission to continue.';
          loading = false;
          notifyListeners();
          return;
        }
      }
      if (permission == LocationPermission.deniedForever) {
        lastError = 'Location permission permanently denied. Please enable it from settings.';
        loading = false;
        notifyListeners();
        return;
      }

      Position pos = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
      debugPrint('[WeatherProvider] Got position: ${pos.latitude}, ${pos.longitude}');
      
      final WeatherResponse? result = await _service.fetchWeather(pos.latitude, pos.longitude);

      if (result == null) {
        lastError = 'Failed to fetch weather data. Please check your internet connection and try again.';
        data = null;
      } else {
        data = result;
        lastError = ''; // Clear any previous errors
      }

      // reverse geocode to human-readable name (best-effort)
      try {
        final places = await placemarkFromCoordinates(pos.latitude, pos.longitude);
        if (places.isNotEmpty) {
          final p = places.first;
          locationName =
              '${p.locality ?? p.subAdministrativeArea ?? p.administrativeArea ?? ''}, ${p.country ?? ''}';
        } else {
          locationName = data?.timezone ?? '';
        }
      } catch (e) {
        // don't overwrite lastError from API; only set locationName fallback
        locationName = data?.timezone ?? '';
      }
    } catch (e, st) {
      lastError = 'Exception while loading weather: $e';
      // helpful for debugging in console
      debugPrint('WeatherProvider exception: $e\n$st');
      data = null;
    } finally {
      loading = false;
      notifyListeners();
    }
  }
}
