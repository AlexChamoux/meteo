import 'package:weather_icons/weather_icons.dart';
import 'package:flutter/material.dart';

Widget cloudIcon(int clouds) {
  if (clouds < 10) return const BoxedIcon(WeatherIcons.day_sunny);
  if (clouds < 30) return const BoxedIcon(WeatherIcons.day_sunny_overcast);
  if (clouds < 50) return const BoxedIcon(WeatherIcons.day_cloudy);
  if (clouds < 70) return const BoxedIcon(WeatherIcons.cloud);
  if (clouds < 90) return const BoxedIcon(WeatherIcons.cloudy);
  return const BoxedIcon(WeatherIcons.day_snow);
}
