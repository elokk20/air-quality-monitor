
import 'package:flutter/material.dart';

import 'models/air_quality.dart';
import 'screens/home_dashboard.dart';
import 'screens/onboarding_screen.dart';
import 'services/local_storage_service.dart';
import 'services/openweather_service.dart';

void main() {
  runApp(const AetherApp());
}

class AetherApp extends StatelessWidget {
  const AetherApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'AETHER - Air Quality Monitor',
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Roboto',
        scaffoldBackgroundColor: const Color(0xFFEAF5FF),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF3988E8),
          primary: const Color(0xFF3988E8),
        ),
      ),
      home: const OnboardingPage(),
    );
  }
}

class OnboardingPage extends StatelessWidget {
  const OnboardingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return OnboardingScreen(
      onGetStarted: () {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => const DashboardPage(),
          ),
        );
      },
    );
  }
}

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  late final OpenWeatherService _weatherService;
  final LocalStorageService _storageService = LocalStorageService();

  AirQuality? _airQuality;
  String? _lastCity;
  String? _errorMessage;

  bool _isLoading = true;

  @override
  void initState() {
    super.initState();

    _weatherService = OpenWeatherService();

    _initializeDashboard();
  }

  Future<void> _initializeDashboard() async {
    final savedCity = await _storageService.getLastCity();

    if (!mounted) return;

    final city = savedCity ?? 'Makassar';

    _lastCity = savedCity;

    await _searchCity(city, saveCity: false);
  }

  Future<void> _searchCity(
    String city, {
    bool saveCity = true,
  }) async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final result = await _weatherService.fetchAirQuality(city);

      if (!mounted) return;

      setState(() {
        _airQuality = result;
        _isLoading = false;
        _errorMessage = null;
      });

      if (saveCity) {
        await _storageService.saveLastCity(city);

        if (!mounted) return;

        setState(() {
          _lastCity = city;
        });
      }
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _errorMessage = error
            .toString()
            .replaceFirst('Exception: ', '');
      });

      rethrow;
    }
  }

  Future<void> _refreshData() async {
    if (_airQuality == null) {
      throw Exception('Belum ada data untuk diperbarui.');
    }

    await _searchCity(
      _airQuality!.city,
      saveCity: false,
    );
  }

  @override
  void dispose() {
    _weatherService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return HomeDashboard(
      airQuality: _airQuality,
      isLoading: _isLoading,
      errorMessage: _errorMessage,
      lastCity: _lastCity,
      onSearchCity: _searchCity,
      onRefresh: _refreshData,
    );
  }
}
