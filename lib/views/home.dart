
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../main.dart';
import '../services/weather_service.dart';
import '../widgets/weather_icon.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  final WeatherService _weatherService = WeatherService(
    baseUrl: 'https://api.openweathermap.org/data/2.5/forecast',
    apiKey: '5aa6c40803fbb300fe98c6728bdafce7',
  );
  dynamic _weatherData;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchWeatherData();
  }

  Future<void> _fetchWeatherData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final data = await _weatherService.getWeatherData('Duluth');
      setState(() {
        _weatherData = data;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  String _getWeatherIconAsset(String iconCode) {
    String iconName;
    switch (iconCode) {
      case '01d':
        iconName = 'clear-day';
        break;
      case '01n':
        iconName = 'clear-night';
        break;
      case '02d':
        iconName = 'partly-cloudy-day';
        break;
      case '02n':
        iconName = 'partly-cloudy-night';
        break;
      case '03d':
      case '03n':
      case '04d':
      case '04n':
        iconName = 'cloudy';
        break;
      case '09d':
      case '09n':
        iconName = 'drizzle';
        break;
      case '10d':
      case '10n':
        iconName = 'rain';
        break;
      case '11d':
      case '11n':
        iconName = 'thunderstorm';
        break;
      case '13d':
      case '13n':
        iconName = 'snow';
        break;
      case '50d':
      case '50n':
        iconName = 'fog';
        break;
      default:
        iconName = 'clear-day';
    }
    return 'assets/images/$iconName.png';
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Weatherly'),
        actions: [
          IconButton(
            icon: Icon(themeProvider.themeMode == ThemeMode.dark ? Icons.light_mode : Icons.dark_mode),
            onPressed: () => themeProvider.toggleTheme(),
            tooltip: 'Toggle Theme',
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, color: Colors.red, size: 60),
              const SizedBox(height: 20),
              Text(
                'Failed to load weather data',
                style: Theme.of(context).textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              Text(
                _errorMessage!,
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              ElevatedButton(onPressed: _fetchWeatherData, child: const Text('Try Again')),
            ],
          ),
        ),
      );
    }

    if (_weatherData == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.cloud_off, size: 60),
            const SizedBox(height: 20),
            Text('No weather data available', style: Theme.of(context).textTheme.titleLarge),
          ],
        ),
      );
    }

    final currentWeatherData = _weatherData['list'][0];
    final hourlyForecasts = _weatherData['list'].sublist(0, 8);

    return RefreshIndicator(
      onRefresh: _fetchWeatherData,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildCurrentWeatherCard(currentWeatherData),
            const SizedBox(height: 24),
            Text('Hourly Forecast (Next 24h)', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 12),
            _buildHourlyForecast(hourlyForecasts),
          ],
        ),
      ),
    );
  }

  Widget _buildCurrentWeatherCard(dynamic currentWeatherData) {
    return Card(
      elevation: 4.0,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text(
              _weatherData['city']['name'],
              style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 36),
            ),
            Text(
              DateFormat.yMMMMEEEEd().format(DateTime.now()),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                WeatherIcon(
                  assetPath: _getWeatherIconAsset(currentWeatherData['weather'][0]['icon']),
                  size: 100,
                ),
                const SizedBox(width: 20),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      '${currentWeatherData['main']['temp'].round()}°F',
                      style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 64),
                    ),
                    Text(
                      currentWeatherData['weather'][0]['description'],
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHourlyForecast(List<dynamic> hourlyForecasts) {
    return SizedBox(
      height: 150,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: hourlyForecasts.length,
        itemBuilder: (context, index) {
          final forecast = hourlyForecasts[index];
          final time = DateFormat.j().format(DateTime.fromMillisecondsSinceEpoch(forecast['dt'] * 1000));
          return Card(
            margin: const EdgeInsets.only(right: 8.0),
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(time, style: Theme.of(context).textTheme.bodyMedium),
                  const SizedBox(height: 8),
                  WeatherIcon(
                    assetPath: _getWeatherIconAsset(forecast['weather'][0]['icon']),
                    size: 40,
                  ),
                  const SizedBox(height: 8),
                  Text('${forecast['main']['temp'].round()}°F', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 18)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
