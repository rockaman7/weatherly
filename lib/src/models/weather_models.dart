class WeatherResponse {
  final Current current;
  final List<Hourly> hourly;
  final List<Daily> daily;
  final String timezone;

  WeatherResponse({required this.current, required this.hourly, required this.daily, required this.timezone});

  /// Parse from deprecated One Call API format (for backward compatibility)
  factory WeatherResponse.fromJson(Map<String, dynamic> json) {
    final current = Current.fromJson(json['current'] as Map<String, dynamic>);
    final hourlyList = (json['hourly'] as List<dynamic>).map((e) => Hourly.fromJson(e as Map<String, dynamic>)).toList();
    final dailyList = (json['daily'] as List<dynamic>).map((e) => Daily.fromJson(e as Map<String, dynamic>)).toList();
    return WeatherResponse(current: current, hourly: hourlyList, daily: dailyList, timezone: json['timezone'] ?? '');
  }

  /// Parse from combined Current Weather API + Forecast API responses
  factory WeatherResponse.fromCombinedJson(
    Map<String, dynamic> currentJson,
    Map<String, dynamic> forecastJson,
  ) {
    // Parse current weather
    final current = Current.fromCurrentWeatherJson(currentJson);

    // Parse timezone from forecast (city.timezone) or current (timezone offset)
    final timezoneOffset = currentJson['timezone'] as int? ?? 0;
    final cityTimezone = forecastJson['city']?['timezone'] as int? ?? timezoneOffset;
    final timezoneName = forecastJson['city']?['name'] as String? ?? '';

    // Parse forecast list (3-hour intervals)
    final forecastList = forecastJson['list'] as List<dynamic>;
    
    // Extract hourly data (next 24 hours = 8 forecasts at 3-hour intervals)
    final hourlyList = forecastList.take(8).map((e) {
      return Hourly.fromForecastJson(e as Map<String, dynamic>);
    }).toList();

    // Group forecasts by day and extract daily data
    final dailyList = <Daily>[];
    final Map<String, List<Map<String, dynamic>>> dayGroups = {};
    
    for (var item in forecastList) {
      final itemMap = item as Map<String, dynamic>;
      final dt = itemMap['dt'] as int;
      final date = DateTime.fromMillisecondsSinceEpoch(dt * 1000, isUtc: true);
      final dayKey = '${date.year}-${date.month}-${date.day}';
      
      if (!dayGroups.containsKey(dayKey)) {
        dayGroups[dayKey] = [];
      }
      dayGroups[dayKey]!.add(itemMap);
    }

    // Create daily forecasts (next 7 days)
    final sortedDays = dayGroups.keys.toList()..sort();
    for (var dayKey in sortedDays.take(7)) {
      final dayItems = dayGroups[dayKey]!;
      if (dayItems.isNotEmpty) {
        // Use the middle item of the day as representative, or first if only one
        final representative = dayItems[dayItems.length ~/ 2];
        dailyList.add(Daily.fromForecastJson(representative, dayItems));
      }
    }

    return WeatherResponse(
      current: current,
      hourly: hourlyList,
      daily: dailyList,
      timezone: timezoneName.isNotEmpty ? timezoneName : 'UTC${cityTimezone >= 0 ? '+' : ''}${cityTimezone ~/ 3600}',
    );
  }
}

class Current {
  final double temp;
  final int humidity;
  final double windSpeed;
  final int clouds;
  final int weatherId;
  final String weatherMain;
  final String weatherDesc;

  Current({
    required this.temp,
    required this.humidity,
    required this.windSpeed,
    required this.clouds,
    required this.weatherId,
    required this.weatherMain,
    required this.weatherDesc,
  });

  factory Current.fromJson(Map<String, dynamic> json) {
    final w = (json['weather'] as List<dynamic>).first as Map<String, dynamic>;
    return Current(
      temp: (json['temp'] as num).toDouble(),
      humidity: (json['humidity'] as num).toInt(),
      windSpeed: (json['wind_speed'] as num).toDouble(),
      clouds: (json['clouds'] as num).toInt(),
      weatherId: (w['id'] as num).toInt(),
      weatherMain: w['main'] ?? '',
      weatherDesc: w['description'] ?? '',
    );
  }

  /// Parse from Current Weather API response
  factory Current.fromCurrentWeatherJson(Map<String, dynamic> json) {
    final w = (json['weather'] as List<dynamic>).first as Map<String, dynamic>;
    final main = json['main'] as Map<String, dynamic>;
    final wind = json['wind'] as Map<String, dynamic>? ?? {};
    final clouds = json['clouds'] as Map<String, dynamic>? ?? {};
    
    return Current(
      temp: (main['temp'] as num).toDouble(),
      humidity: (main['humidity'] as num).toInt(),
      windSpeed: (wind['speed'] as num?)?.toDouble() ?? 0.0,
      clouds: (clouds['all'] as num?)?.toInt() ?? 0,
      weatherId: (w['id'] as num).toInt(),
      weatherMain: w['main'] ?? '',
      weatherDesc: w['description'] ?? '',
    );
  }
}

class Hourly {
  final int dt;
  final double temp;
  final int weatherId;

  Hourly({required this.dt, required this.temp, required this.weatherId});

  String get hourLabel {
    final d = DateTime.fromMillisecondsSinceEpoch(dt * 1000, isUtc: true).toLocal();
    final h = d.hour;
    final suffix = h >= 12 ? 'PM' : 'AM';
    final hour12 = h % 12 == 0 ? 12 : h % 12;
    return '$hour12 $suffix';
  }

  factory Hourly.fromJson(Map<String, dynamic> json) {
    final w = (json['weather'] as List<dynamic>).first as Map<String, dynamic>;
    return Hourly(
      dt: (json['dt'] as num).toInt(),
      temp: (json['temp'] as num).toDouble(),
      weatherId: (w['id'] as num).toInt(),
    );
  }

  /// Parse from Forecast API response (3-hour forecast)
  factory Hourly.fromForecastJson(Map<String, dynamic> json) {
    final w = (json['weather'] as List<dynamic>).first as Map<String, dynamic>;
    final main = json['main'] as Map<String, dynamic>;
    return Hourly(
      dt: (json['dt'] as num).toInt(),
      temp: (main['temp'] as num).toDouble(),
      weatherId: (w['id'] as num).toInt(),
    );
  }
}

class Daily {
  final int dt;
  final double min;
  final double max;
  final int weatherId;

  Daily({required this.dt, required this.min, required this.max, required this.weatherId});

  String get dayLabel {
    final d = DateTime.fromMillisecondsSinceEpoch(dt * 1000, isUtc: true).toLocal();
    final weekdays = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
    return weekdays[d.weekday % 7];
  }

  factory Daily.fromJson(Map<String, dynamic> json) {
    final w = (json['weather'] as List<dynamic>).first as Map<String, dynamic>;
    return Daily(
      dt: (json['dt'] as num).toInt(),
      min: (json['temp']['min'] as num).toDouble(),
      max: (json['temp']['max'] as num).toDouble(),
      weatherId: (w['id'] as num).toInt(),
    );
  }

  /// Parse from Forecast API response, grouping by day
  factory Daily.fromForecastJson(Map<String, dynamic> representative, List<Map<String, dynamic>> dayItems) {
    final w = (representative['weather'] as List<dynamic>).first as Map<String, dynamic>;
    
    // Find min and max temps across all forecasts for this day
    double minTemp = double.infinity;
    double maxTemp = double.negativeInfinity;
    
    for (var item in dayItems) {
      final main = item['main'] as Map<String, dynamic>;
      final temp = (main['temp'] as num).toDouble();
      final tempMin = (main['temp_min'] as num?)?.toDouble() ?? temp;
      final tempMax = (main['temp_max'] as num?)?.toDouble() ?? temp;
      
      if (tempMin < minTemp) minTemp = tempMin;
      if (tempMax > maxTemp) maxTemp = tempMax;
    }
    
    // Fallback if min/max couldn't be determined
    final representativeMain = representative['main'] as Map<String, dynamic>?;
    final fallbackMin = (representativeMain?['temp_min'] as num?)?.toDouble() ?? 
                       (representativeMain?['temp'] as num?)?.toDouble() ?? 0.0;
    final fallbackMax = (representativeMain?['temp_max'] as num?)?.toDouble() ?? 
                       (representativeMain?['temp'] as num?)?.toDouble() ?? 0.0;
    
    return Daily(
      dt: (representative['dt'] as num).toInt(),
      min: minTemp != double.infinity ? minTemp : fallbackMin,
      max: maxTemp != double.negativeInfinity ? maxTemp : fallbackMax,
      weatherId: (w['id'] as num).toInt(),
    );
  }
}
