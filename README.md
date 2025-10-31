# Weatherly ☀️

A beautiful Flutter weather application that provides real-time weather updates using OpenWeatherMap API.

## Features

- 🌡️ Real-time weather information
- 📍 Automatic location detection
- ⏰ Hourly forecasts (next 24 hours)
- 📅 Daily forecasts (next 7 days)
- 🔄 Pull-to-refresh functionality
- 📊 Detailed weather metrics (humidity, wind speed, cloud cover)
- 🎨 Modern, clean UI with smooth animations

## Setup Instructions

### 1. Get Your API Key

1. Visit [OpenWeatherMap](https://openweathermap.org/api)
2. Sign up for a free account
3. Navigate to API keys section
4. Copy your API key

### 2. Configure API Key

**Option A: Using Environment Variable (Recommended)**
```bash
# For development, run with:
flutter run --dart-define=WEATHER_API_KEY=your_api_key_here
```

**Option B: Direct Configuration**
Edit `lib/src/services/weather_service.dart` and replace the fallback API key with your own.

⚠️ **Important**: Never commit your actual API key to version control!

### 3. Install Dependencies

```bash
flutter pub get
```

### 4. Run the App

```bash
flutter run
```

## Project Structure

```
lib/
├── main.dart                 # App entry point
├── src/
│   ├── app.dart             # Main app widget
│   ├── models/              # Data models
│   ├── providers/           # State management (Provider)
│   ├── screens/              # UI screens
│   ├── services/             # API services
│   └── utils/                # Utility functions
```

## Technologies Used

- **Flutter** - UI framework
- **Provider** - State management
- **HTTP** - API calls
- **Geolocator** - Location services
- **Geocoding** - Reverse geocoding
- **OpenWeatherMap API** - Weather data

## Building for Production

```bash
# Android
flutter build apk --release

# iOS
flutter build ios --release
```

## License

This project is open source and available for personal and educational use.

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.
