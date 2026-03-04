import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

class WeatherView extends StatefulWidget {
  const WeatherView({super.key});

  @override
  State<WeatherView> createState() => _WeatherViewState();
}

class _WeatherViewState extends State<WeatherView> {
  Map<String, dynamic>? _weather;
  bool _loading = true;
  String? _error;

  static const double _lat = 18.4861;
  static const double _lon = -69.9312;

  @override
  void initState() {
    super.initState();
    _fetchWeather();
  }

  Future<void> _fetchWeather() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final response = await http.get(
        Uri.parse(
          'https://api.open-meteo.com/v1/forecast?latitude=$_lat&longitude=$_lon'
          '&current=temperature_2m,relative_humidity_2m,apparent_temperature,'
          'weather_code,wind_speed_10m,wind_direction_10m'
          '&daily=weather_code,temperature_2m_max,temperature_2m_min,'
          'precipitation_sum,wind_speed_10m_max'
          '&timezone=America/Santo_Domingo&forecast_days=5',
        ),
      );

      if (response.statusCode == 200) {
        setState(() {
          _weather = json.decode(response.body);
          _loading = false;
        });
      } else {
        setState(() {
          _error = 'Error al obtener el clima';
          _loading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Error de conexión: $e';
        _loading = false;
      });
    }
  }

  String _weatherDescription(int code) {
    final Map<int, String> descriptions = {
      0: 'Cielo despejado',
      1: 'Principalmente despejado',
      2: 'Parcialmente nublado',
      3: 'Nublado',
      45: 'Niebla',
      48: 'Niebla con escarcha',
      51: 'Llovizna ligera',
      53: 'Llovizna moderada',
      55: 'Llovizna intensa',
      61: 'Lluvia ligera',
      63: 'Lluvia moderada',
      65: 'Lluvia intensa',
      71: 'Nieve ligera',
      73: 'Nieve moderada',
      75: 'Nieve intensa',
      80: 'Chubascos ligeros',
      81: 'Chubascos moderados',
      82: 'Chubascos intensos',
      95: 'Tormenta',
      96: 'Tormenta con granizo ligero',
      99: 'Tormenta con granizo fuerte',
    };
    return descriptions[code] ?? 'Desconocido';
  }

  IconData _weatherIcon(int code) {
    if (code == 0 || code == 1) return Icons.wb_sunny;
    if (code == 2) return Icons.cloud_queue;
    if (code == 3) return Icons.cloud;
    if (code == 45 || code == 48) return Icons.foggy;
    if (code >= 51 && code <= 55) return Icons.grain;
    if (code >= 61 && code <= 65) return Icons.umbrella;
    if (code >= 71 && code <= 75) return Icons.ac_unit;
    if (code >= 80 && code <= 82) return Icons.beach_access;
    if (code >= 95) return Icons.flash_on;
    return Icons.help_outline;
  }

  Color _weatherColor(int code) {
    if (code == 0 || code == 1) return Colors.orange;
    if (code == 2) return Colors.lightBlue;
    if (code == 3) return Colors.grey;
    if (code >= 51 && code <= 65) return Colors.blue;
    if (code >= 80 && code <= 82) return Colors.indigo;
    if (code >= 95) return Colors.deepPurple;
    return Colors.blueGrey;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Clima en República Dominicana'),
        backgroundColor: Colors.lightBlue,
        foregroundColor: Colors.white,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error, size: 60, color: Colors.red),
                      const SizedBox(height: 12),
                      Text(_error!),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: _fetchWeather,
                        child: const Text('Reintentar'),
                      ),
                    ],
                  ),
                )
              : _buildWeatherContent(),
    );
  }

  Widget _buildWeatherContent() {
    if (_weather == null) return const SizedBox();

    final current = _weather!['current'];
    final daily = _weather!['daily'];

    final temp = current['temperature_2m'];
    final apparentTemp = current['apparent_temperature'];
    final humidity = current['relative_humidity_2m'];
    final windSpeed = current['wind_speed_10m'];
    final weatherCode = current['weather_code'] as int;

    return RefreshIndicator(
      onRefresh: _fetchWeather,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(30),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    _weatherColor(weatherCode),
                    _weatherColor(weatherCode).withAlpha(150),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: Column(
                children: [
                  const Text(
                    '📍 Santo Domingo, RD',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.white70,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Icon(
                    _weatherIcon(weatherCode),
                    size: 80,
                    color: Colors.white,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '${temp}°C',
                    style: const TextStyle(
                      fontSize: 56,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    _weatherDescription(weatherCode),
                    style: const TextStyle(fontSize: 20, color: Colors.white),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _weatherStat(Icons.thermostat, 'Sensación', '${apparentTemp}°C'),
                      _weatherStat(Icons.water_drop, 'Humedad', '$humidity%'),
                      _weatherStat(Icons.air, 'Viento', '${windSpeed} km/h'),
                    ],
                  ),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Pronóstico de 5 días',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),
            if (daily != null) ...[
              for (int i = 0; i < (daily['time'] as List).length; i++)
                _buildDayForecast(
                  daily['time'][i],
                  daily['weather_code'][i] as int,
                  daily['temperature_2m_max'][i],
                  daily['temperature_2m_min'][i],
                  daily['precipitation_sum'][i],
                ),
            ],
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _weatherStat(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, color: Colors.white70, size: 24),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
      ],
    );
  }

  Widget _buildDayForecast(String date, int code, num maxTemp, num minTemp, num precip) {
    final dt = DateTime.parse(date);
    final dayName = DateFormat('EEEE', 'es').format(dt);
    final dateStr = DateFormat('dd/MM').format(dt);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        leading: Icon(
          _weatherIcon(code),
          size: 36,
          color: _weatherColor(code),
        ),
        title: Text(
          '${dayName[0].toUpperCase()}${dayName.substring(1)}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text('$dateStr • ${_weatherDescription(code)}'),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '${maxTemp}°',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            Text(
              '${minTemp}°',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}
