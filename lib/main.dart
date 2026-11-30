
import 'package:flutter/material.dart';

import 'models/air_quality.dart';
import 'screens/detail_screen.dart';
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
          _smoothRoute(const DashboardPage()),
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
  static const primary = Color(0xFF3988E8);
  static const sky = Color(0xFFEAF5FF);
  static const navy = Color(0xFF20334A);
  static const muted = Color(0xFF64748B);
  static const white = Colors.white;

  late final OpenWeatherService _weatherService;
  final LocalStorageService _storageService = LocalStorageService();

  AirQuality? _airQuality;
  String? _lastCity;
  String? _errorMessage;

  bool _isLoading = true;
  int _selectedIndex = 0;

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

  Widget _buildCurrentPage() {
    if (_selectedIndex == 0) {
      return HomeDashboard(
        key: const ValueKey('dashboard'),
        airQuality: _airQuality,
        isLoading: _isLoading,
        errorMessage: _errorMessage,
        lastCity: _lastCity,
        onSearchCity: _searchCity,
        onRefresh: _refreshData,
        onOpenDetails: _openDetails,
      );
    }

    return DetailScreen(
      key: const ValueKey('detail'),
      airQuality: _airQuality!,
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
            child: LayoutBuilder(
              builder: (context, constraints) {
                return Stack(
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
                );
              },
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
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 360),
              reverseDuration: const Duration(milliseconds: 300),
              switchInCurve: Curves.easeInOutCubic,
              switchOutCurve: Curves.easeInOutCubic,
              layoutBuilder: (currentChild, previousChildren) {
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    ...previousChildren,
                    if (currentChild != null) currentChild,
                  ],
                );
              },
              transitionBuilder: _pageTransition,
              child: _buildCurrentPage(),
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
