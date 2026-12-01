
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

import 'models/air_quality.dart';
import 'screens/detail_screen.dart';
import 'screens/home_dashboard.dart';
import 'screens/splash_screen.dart';
import 'services/local_storage_service.dart';
import 'services/openweather_service.dart';

void main() {
  runApp(const AetherApp());
}

final GlobalKey<NavigatorState> _appNavigatorKey =
    GlobalKey<NavigatorState>();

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
      navigatorKey: _appNavigatorKey,
      home: SplashScreen(
        onFinished: () {
          final navigator = _appNavigatorKey.currentState;

          if (navigator == null) return;

          navigator.pushReplacement(
            _smoothRoute(const DashboardPage()),
          );
        },
      ),
    );
  }
}

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  static const primary = Color(0xFF3988E8);
  static const sky = Color(0xFFEAF5FF);
  static const navy = Color(0xFF20334A);
  static const muted = Color(0xFF64748B);
  static const white = Colors.white;

  late final OpenWeatherService _weatherService;
  Geocoding? _geocoding;

  final LocalStorageService _storageService = LocalStorageService();

  AirQuality? _airQuality;
  String? _lastCity;

  double? _currentLatitude;
  double? _currentLongitude;

  bool _isLocating = false;

  late Future<AirQuality> _airQualityFuture;

  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();

    _weatherService = OpenWeatherService();

    if (!kIsWeb) {
      _geocoding = Geocoding(
        locale: const Locale('id', 'ID'),
      );
    }

    _airQualityFuture = _initializeDashboard();
  }

  Future<AirQuality> _initializeDashboard() async {
    final savedCity = await _storageService.getLastCity();

    if (!mounted) {
      throw Exception('Halaman sudah tidak tersedia.');
    }

    final city = savedCity ?? 'Makassar';

    setState(() {
      _lastCity = savedCity;
    });

    final result = await _weatherService.fetchAirQuality(city);

    if (mounted) {
      setState(() {
        _airQuality = result;
      });
    }

    return result;
  }

  Future<void> _searchCity(
    String city, {
    bool saveCity = true,
  }) async {
    final resultFuture = _weatherService.fetchAirQuality(city);

    setState(() {
      _airQualityFuture = resultFuture;
    });

    final result = await resultFuture;

    if (!mounted) return;

    setState(() {
      _airQuality = result;
      _currentLatitude = null;
      _currentLongitude = null;
    });

    if (saveCity) {
      await _storageService.saveLastCity(result.city);

      if (!mounted) return;

      setState(() {
        _lastCity = result.city;
      });
    }
  }

  Future<Map<String, String>> _getLocationName(
    double latitude,
    double longitude,
  ) async {
    if (kIsWeb) {
      final uri = Uri.https(
        'api.bigdatacloud.net',
        '/data/reverse-geocode-client',
        {
          'latitude': latitude.toString(),
          'longitude': longitude.toString(),
          'localityLanguage': 'id',
        },
      );

      final response = await http.get(uri).timeout(
        const Duration(seconds: 15),
      );

      if (response.statusCode != 200) {
        throw Exception(
          'Gagal mendapatkan nama lokasi dari layanan geocoding.',
        );
      }

      final data = jsonDecode(response.body) as Map<String, dynamic>;

      final city = [
        data['city'],
        data['locality'],
        data['principalSubdivision'],
      ].whereType<String>()
          .map((value) => value.trim())
          .firstWhere(
            (value) => value.isNotEmpty,
            orElse: () => 'Lokasi Saya',
          );

      return {
        'city': city,
        'country': data['countryName'] as String? ?? '',
      };
    }

    final placemarks =
        await _geocoding!.placemarkFromCoordinates(
      latitude,
      longitude,
    );

    if (placemarks.isEmpty) {
      return {
        'city': 'Lokasi Saya',
        'country': '',
      };
    }

    final place = placemarks.first;

    final city = [
      place.locality,
      place.subAdministrativeArea,
      place.administrativeArea,
      place.name,
    ].whereType<String>()
        .map((value) => value.trim())
        .firstWhere(
          (value) => value.isNotEmpty,
          orElse: () => 'Lokasi Saya',
        );

    return {
      'city': city,
      'country': place.country ?? '',
    };
  }

  Future<void> _useCurrentLocation() async {
    if (_isLocating) return;

    setState(() {
      _isLocating = true;
    });

    try {
      final serviceEnabled =
          await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        throw Exception(
          'Layanan lokasi belum aktif. Aktifkan GPS perangkat terlebih dahulu.',
        );
      }

      LocationPermission permission =
          await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied) {
        throw Exception(
          'Izin lokasi ditolak. Izinkan AETHER mengakses lokasi perangkat.',
        );
      }

      if (permission == LocationPermission.deniedForever) {
        throw Exception(
          'Izin lokasi ditolak permanen. Aktifkan izin lokasi melalui pengaturan perangkat atau browser.',
        );
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 25),
        ),
      );

      if (!mounted) return;

      // Mendapatkan nama kota dan negara sesuai platform.
      Map<String, String> location;

      try {
        location = await _getLocationName(
          position.latitude,
          position.longitude,
        );
      } catch (_) {
        location = {
          'city': 'Lokasi Saya',
          'country': '',
        };
      }

      if (!mounted) return;

      final cityName = location['city'] ?? 'Lokasi Saya';
      final country = location['country'] ?? '';

      final resultFuture =
          _weatherService.fetchAirQualityByCoordinates(
        latitude: position.latitude,
        longitude: position.longitude,
        cityName: cityName,
        country: country,
      );

      setState(() {
        _airQualityFuture = resultFuture;
      });

      final result = await resultFuture;

      if (!mounted) return;

      await _storageService.saveLastCity(result.city);

      if (!mounted) return;

      setState(() {
        _airQuality = result;
        _lastCity = result.city;
        _currentLatitude = position.latitude;
        _currentLongitude = position.longitude;
      });

      _showMessage('Lokasi ditemukan: ${result.city}');
    } catch (error) {
      if (!mounted) return;

      final message = error
          .toString()
          .replaceFirst('Exception: ', '')
          .replaceFirst('PlatformException(', '');

      _showMessage(message);
    } finally {
      if (mounted) {
        setState(() {
          _isLocating = false;
        });
      }
    }
  }

  Future<void> _refreshData() async {
    if (_airQuality == null) {
      throw Exception('Belum ada data untuk diperbarui.');
    }

    final latitude = _currentLatitude;
    final longitude = _currentLongitude;

    if (latitude != null && longitude != null) {
      final future =
          _weatherService.fetchAirQualityByCoordinates(
        latitude: latitude,
        longitude: longitude,
        cityName: _airQuality!.city,
        country: _airQuality!.country,
      );

      setState(() {
        _airQualityFuture = future;
      });

      final result = await future;

      if (!mounted) return;

      setState(() {
        _airQuality = result;
      });

      return;
    }

    await _searchCity(
      _airQuality!.city,
      saveCity: false,
    );
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          backgroundColor: navy,
          duration: const Duration(seconds: 3),
        ),
      );
  }

  void _openDetails() {
    if (_airQuality == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Data kualitas udara belum tersedia.'),
        ),
      );
      return;
    }

    if (_selectedIndex != 1) {
      setState(() {
        _selectedIndex = 1;
      });
    }
  }

  void _openDashboard() {
    if (_selectedIndex != 0) {
      setState(() {
        _selectedIndex = 0;
      });
    }
  }

  Widget _buildCurrentPage({
    required AirQuality? airQuality,
    required bool isLoading,
    required String? errorMessage,
  }) {
    if (_selectedIndex == 0) {
      return HomeDashboard(
        key: const ValueKey('dashboard'),
        airQuality: airQuality,
        isLoading: isLoading,
        errorMessage: errorMessage,
        lastCity: _lastCity,
        isLocating: _isLocating,
        onSearchCity: _searchCity,
        onRefresh: _refreshData,
        onUseCurrentLocation: _useCurrentLocation,
        onOpenDetails: _openDetails,
      );
    }

    if (airQuality == null) {
      return HomeDashboard(
        key: const ValueKey('dashboard'),
        airQuality: null,
        isLoading: isLoading,
        errorMessage: errorMessage,
        lastCity: _lastCity,
        isLocating: _isLocating,
        onSearchCity: _searchCity,
        onRefresh: _refreshData,
        onUseCurrentLocation: _useCurrentLocation,
        onOpenDetails: _openDetails,
      );
    }

    return DetailScreen(
      key: const ValueKey('detail'),
      airQuality: airQuality,
      onBack: _openDashboard,
      onRefresh: _refreshData,
    );
  }

  Widget _pageTransition(
    Widget child,
    Animation<double> animation,
  ) {
    final curved = CurvedAnimation(
      parent: animation,
      curve: Curves.easeInOutCubic,
      reverseCurve: Curves.easeInOutCubic,
    );

    final fade = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(curved);

    final slide = Tween<Offset>(
      begin: const Offset(0.035, 0),
      end: Offset.zero,
    ).animate(curved);

    return FadeTransition(
      opacity: fade,
      child: SlideTransition(
        position: slide,
        child: child,
      ),
    );
  }

  Widget _sharedNavigation() {
    return Positioned(
      left: 0,
      right: 0,
      bottom: 18,
      child: SafeArea(
        top: false,
        child: Center(
          child: Container(
            width: 260,
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: white.withValues(alpha: .98),
              borderRadius: BorderRadius.circular(40),
              border: Border.all(
                color: primary.withValues(alpha: .08),
              ),
              boxShadow: [
                BoxShadow(
                  color: navy.withValues(alpha: .13),
                  blurRadius: 25,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                AnimatedAlign(
                  alignment: _selectedIndex == 0
                      ? Alignment.centerLeft
                      : Alignment.centerRight,
                  duration: const Duration(milliseconds: 320),
                  curve: Curves.easeInOutCubic,
                  child: FractionallySizedBox(
                    widthFactor: .5,
                    child: Container(
                      height: 46,
                      decoration: BoxDecoration(
                        color: primary,
                        borderRadius: BorderRadius.circular(30),
                        boxShadow: [
                          BoxShadow(
                            color: primary.withValues(alpha: .23),
                            blurRadius: 13,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Row(
                  children: [
                    _navigationItem(
                      0,
                      Icons.home_rounded,
                      'Beranda',
                    ),
                    _navigationItem(
                      1,
                      Icons.analytics_rounded,
                      'Detail',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _navigationItem(
    int index,
    IconData icon,
    String label,
  ) {
    final selected = _selectedIndex == index;

    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(30),
          onTap: () {
            if (index == 0) {
              _openDashboard();
            } else {
              _openDetails();
            }
          },
          child: SizedBox(
            height: 46,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  transitionBuilder: (child, animation) {
                    return ScaleTransition(
                      scale: animation,
                      child: FadeTransition(
                        opacity: animation,
                        child: child,
                      ),
                    );
                  },
                  child: Icon(
                    icon,
                    key: ValueKey('$index-$selected'),
                    color: selected ? white : muted,
                    size: 19,
                  ),
                ),
                const SizedBox(width: 6),
                AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeInOut,
                  style: TextStyle(
                    color: selected ? white : muted,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                  child: Text(label),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _weatherService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: sky,
      body: Stack(
        children: [
          Positioned.fill(
            child: FutureBuilder<AirQuality>(
              future: _airQualityFuture,
              builder: (context, snapshot) {
                final airQuality = snapshot.data ?? _airQuality;

                final isLoading =
                    snapshot.connectionState ==
                        ConnectionState.waiting;

                final errorMessage = snapshot.hasError
                    ? snapshot.error
                        .toString()
                        .replaceFirst('Exception: ', '')
                    : null;

                return AnimatedSwitcher(
                  duration: const Duration(milliseconds: 360),
                  reverseDuration: const Duration(milliseconds: 300),
                  switchInCurve: Curves.easeInOutCubic,
                  switchOutCurve: Curves.easeInOutCubic,
                  layoutBuilder: (
                    currentChild,
                    previousChildren,
                  ) {
                    return Stack(
                      fit: StackFit.expand,
                      children: [
                        ...previousChildren,
                        if (currentChild != null) currentChild,
                      ],
                    );
                  },
                  transitionBuilder: _pageTransition,
                  child: _buildCurrentPage(
                    airQuality: airQuality,
                    isLoading: isLoading,
                    errorMessage: errorMessage,
                  ),
                );
              },
            ),
          ),
          _sharedNavigation(),
        ],
      ),
    );
  }
}

PageRouteBuilder<T> _smoothRoute<T>(Widget page) {
  return PageRouteBuilder<T>(
    transitionDuration: const Duration(milliseconds: 380),
    reverseTransitionDuration: const Duration(milliseconds: 320),
    pageBuilder: (context, animation, secondaryAnimation) => page,
    transitionsBuilder: (
      context,
      animation,
      secondaryAnimation,
      child,
    ) {
      final curvedAnimation = CurvedAnimation(
        parent: animation,
        curve: Curves.easeInOutCubic,
        reverseCurve: Curves.easeInOutCubic,
      );

      final fade = Tween<double>(
        begin: 0,
        end: 1,
      ).animate(curvedAnimation);

      final slide = Tween<Offset>(
        begin: const Offset(0.035, 0),
        end: Offset.zero,
      ).animate(curvedAnimation);

      return FadeTransition(
        opacity: fade,
        child: SlideTransition(
          position: slide,
          child: child,
        ),
      );
    },
  );
}
