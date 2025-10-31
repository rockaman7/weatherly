String weatherIdToEmoji(int id) {
  // OpenWeatherMap weather condition codes mapping (approx).
  if (id >= 200 && id < 300) return '⛈️'; // thunderstorm
  if (id >= 300 && id < 500) return '🌦️'; // drizzle
  if (id >= 500 && id < 600) return '🌧️'; // rain
  if (id >= 600 && id < 700) return '❄️'; // snow
  if (id >= 700 && id < 800) return '🌫️'; // atmosphere (mist etc.)
  if (id == 800) return '☀️'; // clear
  if (id == 801) return '🌤️'; // few clouds
  if (id == 802) return '⛅'; // scattered
  if (id == 803 || id == 804) return '☁️'; // broken/overcast
  return '🌈';
}
