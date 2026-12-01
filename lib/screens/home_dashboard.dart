import 'package:flutter/material.dart';

import '../models/air_quality.dart';
import '../widgets/aether_logo.dart';
import 'dart:async';

class HomeDashboard extends StatefulWidget {
  const HomeDashboard({
    super.key,
    this.onSearchCity,
    this.onRefresh,
    this.onOpenDetails,
    this.onUseCurrentLocation,
    this.airQuality,
    this.isLoading = false,
    this.isLocating = false,
    this.errorMessage,
    this.lastCity,
  });

  final Future<void> Function(String city)? onSearchCity;
  final Future<void> Function()? onRefresh;
  final VoidCallback? onOpenDetails;
  final Future<void> Function()? onUseCurrentLocation;

  final AirQuality? airQuality;
  final bool isLoading;
  final bool isLocating;
  final String? errorMessage;
  final String? lastCity;

  @override
  State<HomeDashboard> createState() => _HomeDashboardState();
}

class _HomeDashboardState extends State<HomeDashboard> {
  static const primary = Color(0xFF3988E8);
  static const sky = Color(0xFFEAF5FF);
  static const navy = Color(0xFF20334A);
  static const muted = Color(0xFF64748B);
  static const white = Colors.white;

  final TextEditingController _searchController = TextEditingController();

  bool _searching = false;
  bool _refreshing = false;

  late DateTime _currentTime;
Timer? _clockTimer;

@override
void initState() {
  super.initState();

  _currentTime = DateTime.now();

  _clockTimer = Timer.periodic(
    const Duration(seconds: 1),
    (_) {
      if (mounted) {
        setState(() {
          _currentTime = DateTime.now();
        });
      }
    },
  );
}

  @override
  void dispose() {
    _clockTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _message(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          backgroundColor: navy,
        ),
      );
  }

  Future<void> _search() async {
    final city = _searchController.text.trim();

    if (city.isEmpty) {
      _message('Masukkan nama kota terlebih dahulu.');
      return;
    }

    if (widget.onSearchCity == null) {
      _message('Pencarian kota belum tersedia.');
      return;
    }

    setState(() => _searching = true);

    try {
      await widget.onSearchCity!(city);
    } catch (_) {
      if (mounted) {
        _message(
          'Gagal mencari kota. Periksa koneksi internet dan nama kota.',
        );
      }
    } finally {
      if (mounted) {
        setState(() => _searching = false);
      }
    }
  }

  Future<void> _searchPopularCity(String city) async {
    _searchController.text = city;
    await _search();
  }

  Future<void> _useCurrentLocation() async {
    if (widget.onUseCurrentLocation == null || widget.isLocating) {
      return;
    }

    FocusScope.of(context).unfocus();
    await widget.onUseCurrentLocation!();
  }

  Future<void> _refresh() async {
    if (widget.onRefresh == null) {
      _message('Refresh belum tersedia.');
      return;
    }

    setState(() => _refreshing = true);

    try {
      await widget.onRefresh!();
    } catch (_) {
      if (mounted) {
        _message('Gagal memperbarui data.');
      }
    } finally {
      if (mounted) {
        setState(() => _refreshing = false);
      }
    }
  }

  Future<void> _retry() async {
    if (widget.airQuality != null) {
      await _refresh();
      return;
    }

    _searchController.text = widget.lastCity ?? 'Makassar';
    await _search();
  }

  bool get _hasError =>
      widget.errorMessage != null && widget.errorMessage!.isNotEmpty;

  bool get _showLoadingState =>
      widget.isLoading && widget.airQuality == null;

  bool get _showErrorState =>
      _hasError && widget.airQuality == null && !widget.isLoading;

  bool get _showEmptyState =>
      widget.airQuality == null &&
      !_showLoadingState &&
      !_showErrorState;

  String _formatCurrentTime(DateTime dateTime) {
  final hour = dateTime.hour.toString().padLeft(2, '0');
  final minute = dateTime.minute.toString().padLeft(2, '0');

  final offset = dateTime.timeZoneOffset;

  final zone = switch (offset.inMinutes) {
    420 => 'WIB',
    480 => 'WITA',
    540 => 'WIT',
    _ => 'UTC${offset.isNegative ? '-' : '+'}'
        '${offset.inHours.abs().toString().padLeft(2, '0')}:'
        '${(offset.inMinutes.abs() % 60).toString().padLeft(2, '0')}',
  };

  return '$hour.$minute $zone';
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: sky,
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(child: _header()),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 112),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  _greeting(),
                  const SizedBox(height: 18),
                  _searchBar(),
                  if (_showLoadingState) ...[
                    const SizedBox(height: 20),
                    _loadingState(),
                  ] else if (_showErrorState) ...[
                    const SizedBox(height: 20),
                    _errorState(),
                  ] else if (_showEmptyState) ...[
                    const SizedBox(height: 20),
                    _emptyState(),
                  ] else ...[
                    if (widget.isLoading || _hasError) ...[
                      const SizedBox(height: 12),
                      _requestStatus(),
                    ],
                    const SizedBox(height: 18),
                    _heroCard(),
                    const SizedBox(height: 18),
                    _highlights(),
                    const SizedBox(height: 23),
                    _pollutants(),
                    const SizedBox(height: 23),
                    _recentCity(),
                  ],
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _header() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 13),
      decoration: BoxDecoration(
        color: sky,
        boxShadow: [
          BoxShadow(
            color: navy.withValues(alpha: .04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: const Row(
        children: [
          AetherLogo(size: 42),
          SizedBox(width: 9),
          Text(
            'AETHER',
            style: TextStyle(
              color: navy,
              fontSize: 19,
              fontWeight: FontWeight.w800,
              letterSpacing: .5,
            ),
          ),
          Spacer(),
          Text(
            'AIR QUALITY MONITOR',
            style: TextStyle(
              color: muted,
              fontSize: 9,
              fontWeight: FontWeight.w700,
              letterSpacing: .8,
            ),
          ),
        ],
      ),
    );
  }

  Widget _greeting() {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Halo, selamat datang!',
          style: TextStyle(
            color: navy,
            fontSize: 23,
            height: 1.25,
            fontWeight: FontWeight.w800,
            letterSpacing: -.5,
          ),
        ),
        SizedBox(height: 5),
        Text(
          'Pantau kualitas udara hari ini untuk hidup lebih sehat.',
          style: TextStyle(
            color: muted,
            fontSize: 13,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _searchBar() {
    return Container(
      height: 55,
      padding: const EdgeInsets.only(left: 16, right: 7),
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: primary.withValues(alpha: .08),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          const Icon(
            Icons.search_rounded,
            color: Color(0xFF94A3B8),
            size: 23,
          ),
          const SizedBox(width: 9),
          Expanded(
            child: TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _search(),
              decoration: const InputDecoration(
                hintText: 'Cari kota, misalnya Makassar...',
                hintStyle: TextStyle(
                  color: Color(0xFF94A3B8),
                  fontSize: 12,
                ),
                border: InputBorder.none,
                isDense: true,
              ),
            ),
          ),
          SizedBox(
            width: 41,
            height: 41,
            child: ElevatedButton(
              onPressed: _searching || widget.isLocating ? null : _search,
              style: ElevatedButton.styleFrom(
                backgroundColor: primary,
                foregroundColor: white,
                padding: EdgeInsets.zero,
                shape: const CircleBorder(),
                elevation: 2,
              ),
              child: _searching
                  ? const SizedBox(
                      width: 17,
                      height: 17,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: white,
                      ),
                    )
                  : const Icon(
                      Icons.arrow_forward_rounded,
                      size: 20,
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _locationButton() {
    return Material(
      color: white.withValues(alpha: .95),
      borderRadius: BorderRadius.circular(30),
      child: InkWell(
        onTap: widget.isLocating ? null : _useCurrentLocation,
        borderRadius: BorderRadius.circular(30),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 11,
            vertical: 8,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30),
            border: Border.all(
              color: primary.withValues(alpha: .12),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.isLocating)
                const SizedBox(
                  width: 15,
                  height: 15,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: primary,
                  ),
                )
              else
                const Icon(
                  Icons.my_location_rounded,
                  color: primary,
                  size: 16,
                ),
              const SizedBox(width: 6),
              Text(
                widget.isLocating ? 'Mencari...' : 'Lokasi Saya',
                style: const TextStyle(
                  color: primary,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _heroCard() {
    final data = widget.airQuality;
    final aqi = data?.aqi;
    final status = data?.aqiLabel ?? 'Belum tersedia';

    final statusColor = switch (aqi) {
      1 => const Color(0xFF059669),
      2 => const Color(0xFF65A30D),
      3 => const Color(0xFFF59E0B),
      4 => const Color(0xFFF97316),
      5 => const Color(0xFFDC2626),
      _ => muted,
    };

    final recommendation = switch (aqi) {
      1 => 'Kualitas udara baik. Aktivitas di luar ruangan umumnya aman.',
      2 => 'Kualitas udara cukup. Orang yang sensitif perlu memperhatikan kondisi tubuh.',
      3 => 'Kelompok sensitif sebaiknya membatasi aktivitas luar ruangan yang terlalu lama.',
      4 => 'Kurangi aktivitas luar ruangan. Gunakan masker jika harus keluar.',
      5 => 'Hindari aktivitas luar ruangan jika memungkinkan.',
      _ => 'Cari kota untuk melihat informasi kualitas udara.',
    };

    return Container(
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: primary.withValues(alpha: .10),
            blurRadius: 26,
            offset: const Offset(0, 9),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 112,
            child: Stack(
              fit: StackFit.expand,
              children: [
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Color(0xFFD8EAFB),
                        Color(0xFFB9D9F7),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: CustomPaint(
                    painter: _SkylinePainter(),
                  ),
                ),
                Positioned(
                  top: 12,
                  left: 12,
                  child: _pill(
                    const Text(
                      'KUALITAS UDARA TERKINI',
                      style: TextStyle(
                        color: navy,
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        letterSpacing: .6,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 10,
                  right: 12,
                  child: _locationButton(),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(17, 14, 17, 16),
            child: Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.location_on_rounded,
                                color: primary,
                                size: 18,
                              ),
                              const SizedBox(width: 3),
                              Expanded(
                                child: Text(
                                  '${data?.city ?? '--'}, ${data?.country ?? '--'}',
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: navy,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const Padding(
                            padding: EdgeInsets.only(left: 21, top: 4),
                            child: Text(
                              'Data kualitas udara Open-Meteo',
                              style: TextStyle(
                                color: muted,
                                fontSize: 10,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 11,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: statusColor.withValues(alpha: .10),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(
                                  text: aqi?.toString() ?? '--',
                                  style: TextStyle(
                                    color: statusColor,
                                    fontSize: 27,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const TextSpan(
                                  text: ' / 5 AQI',
                                  style: TextStyle(
                                    color: navy,
                                    fontSize: 9,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          status,
                          style: TextStyle(
                            color: statusColor,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 15),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: .08),
                    borderRadius: BorderRadius.circular(17),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        radius: 16,
                        backgroundColor: white,
                        child: Icon(
                          Icons.health_and_safety_rounded,
                          color: statusColor,
                          size: 19,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Rekomendasi Kesehatan',
                              style: TextStyle(
                                color: navy,
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              recommendation,
                              style: const TextStyle(
                                color: muted,
                                fontSize: 11,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(
                      Icons.schedule_rounded,
                      color: Color(0xFF94A3B8),
                      size: 14,
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        'Waktu sekarang: ${_formatCurrentTime(_currentTime)}',
                        style: const TextStyle(
                          color: Color(0xFF94A3B8),
                          fontSize: 9,
                        ),
                      ),
                    ),
                    TextButton.icon(
                      onPressed: _refreshing ? null : _refresh,
                      style: TextButton.styleFrom(
                        foregroundColor: primary,
                        padding: EdgeInsets.zero,
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      icon: _refreshing
                          ? const SizedBox(
                              width: 13,
                              height: 13,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                              ),
                            )
                          : const Icon(
                              Icons.refresh_rounded,
                              size: 15,
                            ),
                      label: const Text(
                        'Segarkan',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _pill(Widget child) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: white.withValues(alpha: .92),
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: navy.withValues(alpha: .06),
            blurRadius: 8,
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _highlights() {
    final data = widget.airQuality;

    return _card(
      padding: const EdgeInsets.all(15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Kondisi Cuaca',
            style: TextStyle(
              color: navy,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _weatherTile(
                  Icons.thermostat_rounded,
                  data?.temperature != null
                      ? '${data!.temperature!.toStringAsFixed(1)}°C'
                      : '--',
                  'Suhu',
                  const Color(0xFFF59E0B),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _weatherTile(
                  Icons.water_drop_outlined,
                  data?.humidity != null
                      ? '${data!.humidity!.toStringAsFixed(0)}%'
                      : '--',
                  'Lembap',
                  primary,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _weatherTile(
                  Icons.air_rounded,
                  data?.windSpeed != null
                      ? data!.windSpeed!.toStringAsFixed(1)
                      : '--',
                  'Angin km/j',
                  const Color(0xFF0891B2),
                ),
              ),
            ],
          ),
          const SizedBox(height: 19),
          const Divider(color: Color(0xFFEAF0F6)),
          const SizedBox(height: 12),
          const Text(
            'Konsentrasi PM2.5',
            style: TextStyle(
              color: muted,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 5),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: data?.pm25?.toStringAsFixed(1) ?? '--',
                  style: const TextStyle(
                    color: navy,
                    fontSize: 34,
                    height: 1.1,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -1,
                  ),
                ),
                const TextSpan(
                  text: '  µg/m³',
                  style: TextStyle(
                    color: Color(0xFF94A3B8),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 11),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: const Row(
              children: [
                _BarSegment(Color(0xFF10B981)),
                _BarSegment(Color(0xFF84CC16)),
                _BarSegment(Color(0xFFF59E0B)),
                _BarSegment(Color(0xFFF97316)),
                _BarSegment(Color(0xFFEF4444)),
              ],
            ),
          ),
          const SizedBox(height: 7),
          const Text(
            'Pedoman WHO: 15 µg/m³ (rata-rata 24 jam)',
            style: TextStyle(
              color: Color(0xFF94A3B8),
              fontSize: 9,
            ),
          ),
        ],
      ),
    );
  }

  Widget _weatherTile(
    IconData icon,
    String value,
    String label,
    Color iconColor,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: 13,
        horizontal: 4,
      ),
      decoration: BoxDecoration(
        color: sky.withValues(alpha: .75),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        children: [
          Icon(icon, color: iconColor, size: 21),
          const SizedBox(height: 6),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: navy,
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: const TextStyle(
              color: muted,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }

  Widget _pollutants() {
    final data = widget.airQuality;

    final items = [
      _Pollutant(
        'PM10',
        data?.pm10?.toStringAsFixed(1) ?? '--',
        'Partikel debu kasar',
      ),
      _Pollutant(
        'CO',
        data?.co?.toStringAsFixed(1) ?? '--',
        'Karbon monoksida',
      ),
      _Pollutant(
        'NO',
        data?.no?.toStringAsFixed(1) ?? '--',
        'Nitrogen monoksida',
      ),
      _Pollutant(
        'NO₂',
        data?.no2?.toStringAsFixed(1) ?? '--',
        'Nitrogen dioksida',
      ),
      _Pollutant(
        'O₃',
        data?.o3?.toStringAsFixed(1) ?? '--',
        'Ozon permukaan',
      ),
      _Pollutant(
        'SO₂',
        data?.so2?.toStringAsFixed(1) ?? '--',
        'Sulfur dioksida',
      ),
      _Pollutant(
        'NH₃',
        data?.nh3?.toStringAsFixed(1) ?? '--',
        'Amonia lingkungan',
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Detail Polutan Utama',
          style: TextStyle(
            color: navy,
            fontSize: 17,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Konsentrasi polutan dari Open-Meteo',
          style: TextStyle(
            color: muted,
            fontSize: 11,
          ),
        ),
        const SizedBox(height: 12),
        GridView.builder(
          itemCount: items.length,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 9,
            mainAxisSpacing: 9,
            mainAxisExtent: 116,
          ),
          itemBuilder: (context, index) {
            return _pollutantCard(items[index]);
          },
        ),
      ],
    );
  }

  Widget _pollutantCard(_Pollutant item) {
    return _card(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  item.name,
                  style: const TextStyle(
                    color: muted,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 7,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: sky,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'Aktual',
                  style: TextStyle(
                    color: primary,
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const Spacer(),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: item.value,
                  style: const TextStyle(
                    color: navy,
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -.5,
                  ),
                ),
                const TextSpan(
                  text: ' µg/m³',
                  style: TextStyle(
                    color: Color(0xFF94A3B8),
                    fontSize: 9,
                  ),
                ),
              ],
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 3),
          Text(
            item.description,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Color(0xFF94A3B8),
              fontSize: 9,
            ),
          ),
        ],
      ),
    );
  }

  Widget _recentCity() {
    final city = widget.lastCity;
    final data = widget.airQuality;
    final hasCity = city != null && city.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            Icon(
              Icons.history_rounded,
              color: muted,
              size: 20,
            ),
            SizedBox(width: 7),
            Expanded(
              child: Text(
                'Kota Terakhir Dicari',
                style: TextStyle(
                  color: navy,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            Text(
              'Tersimpan lokal',
              style: TextStyle(
                color: muted,
                fontSize: 9,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        _card(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: sky,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.location_city_rounded,
                  color: primary,
                  size: 22,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      hasCity ? city : 'Belum ada kota tersimpan',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: navy,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      data != null && hasCity
                          ? 'AQI ${data.aqi} • ${data.aqiLabel}'
                          : 'Cari kota untuk menyimpan pencarian',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF94A3B8),
                        fontSize: 9,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 7),
              TextButton(
                onPressed: hasCity && data != null
                    ? widget.onOpenDetails
                    : null,
                style: TextButton.styleFrom(
                  backgroundColor: primary.withValues(alpha: .09),
                  foregroundColor: primary,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 7,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Row(
                  children: [
                    Text(
                      'Buka',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 15,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _loadingState() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _card(
          padding: const EdgeInsets.all(16),
          child: const Row(
            children: [
              SizedBox(
                width: 36,
                height: 36,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: primary,
                ),
              ),
              SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Memuat kualitas udara...',
                      style: TextStyle(
                        color: navy,
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Mengambil data cuaca dan polutan kota.',
                      style: TextStyle(
                        color: muted,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 15),
        _loadingSkeleton(),
        const SizedBox(height: 14),
        const Row(
          children: [
            Icon(
              Icons.cloud_sync_rounded,
              color: primary,
              size: 16,
            ),
            SizedBox(width: 7),
            Text(
              'Menghubungkan ke layanan Open-Meteo',
              style: TextStyle(
                color: muted,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _loadingSkeleton() {
    return _card(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _shimmer(width: 125, height: 17),
                    const SizedBox(height: 9),
                    _shimmer(width: 85, height: 11),
                  ],
                ),
              ),
              _shimmer(width: 55, height: 55, radius: 16),
            ],
          ),
          const SizedBox(height: 22),
          _shimmer(height: 65),
          const SizedBox(height: 17),
          Row(
            children: [
              Expanded(child: _shimmer(height: 70)),
              const SizedBox(width: 9),
              Expanded(child: _shimmer(height: 70)),
            ],
          ),
          const SizedBox(height: 19),
          _shimmer(width: 145, height: 13),
          const SizedBox(height: 12),
          GridView.builder(
            itemCount: 4,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 9,
              mainAxisSpacing: 9,
              mainAxisExtent: 76,
            ),
            itemBuilder: (context, index) {
              return _shimmer(height: 76, radius: 15);
            },
          ),
        ],
      ),
    );
  }

  Widget _shimmer({
    double width = double.infinity,
    double height = 14,
    double radius = 8,
  }) {
    return _ShimmerBlock(
      width: width,
      height: height,
      radius: radius,
    );
  }

  Widget _errorState() {
    return _card(
      padding: const EdgeInsets.all(22),
      child: Column(
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: const BoxDecoration(
              color: Color(0xFFFFF1E8),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.cloud_off_rounded,
              size: 49,
              color: Color(0xFFF97316),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Data belum dapat dimuat',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: navy,
              fontSize: 19,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 9),
          Text(
            widget.errorMessage ??
                'Terjadi gangguan saat mengambil data kualitas udara.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: muted,
              fontSize: 12,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              onPressed: _searching || _refreshing ? null : _retry,
              icon: const Icon(Icons.refresh_rounded, size: 19),
              label: const Text(
                'Coba Lagi',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: primary,
                foregroundColor: white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
            ),
          ),
          const SizedBox(height: 13),
          const Text(
            'Sumber data: Open-Meteo',
            style: TextStyle(
              color: muted,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyState() {
    const cities = ['Makassar', 'Jakarta', 'Bandung', 'Surabaya'];

    return _card(
      padding: const EdgeInsets.fromLTRB(19, 23, 19, 22),
      child: Column(
        children: [
          Container(
            width: 105,
            height: 105,
            decoration: const BoxDecoration(
              color: sky,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.travel_explore_rounded,
              color: primary,
              size: 52,
            ),
          ),
          const SizedBox(height: 19),
          const Text(
            'Cari kota untuk melihat kualitas udaranya',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: navy,
              fontSize: 17,
              height: 1.4,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 9),
          const Text(
            'Masukkan nama kota pada kolom pencarian atau pilih salah satu kota populer di bawah ini.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: muted,
              fontSize: 12,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 23),
          const Text(
            'KOTA POPULER DI INDONESIA',
            style: TextStyle(
              color: muted,
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: .8,
            ),
          ),
          const SizedBox(height: 13),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 9,
            runSpacing: 10,
            children: cities.map((city) {
              return InkWell(
                onTap: _searching ? null : () => _searchPopularCity(city),
                borderRadius: BorderRadius.circular(30),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: sky,
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(
                      color: primary.withValues(alpha: .12),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.location_on_rounded,
                        color: primary,
                        size: 15,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        city,
                        style: const TextStyle(
                          color: primary,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _requestStatus() {
    if (_hasError) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF1F2),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: const Color(0xFFFECACA),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              color: Color(0xFFDC2626),
              size: 19,
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Text(
                'Pembaruan gagal: ${widget.errorMessage}',
                style: const TextStyle(
                  color: Color(0xFF991B1B),
                  fontSize: 11,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (widget.isLoading) {
      return const Row(
        children: [
          SizedBox(
            width: 13,
            height: 13,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: primary,
            ),
          ),
          SizedBox(width: 9),
          Text(
            'Memperbarui data kualitas udara...',
            style: TextStyle(
              color: muted,
              fontSize: 11,
            ),
          ),
        ],
      );
    }

    return const SizedBox.shrink();
  }

  Widget _card({
    required Widget child,
    required EdgeInsets padding,
  }) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(19),
        boxShadow: [
          BoxShadow(
            color: primary.withValues(alpha: .055),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _ShimmerBlock extends StatefulWidget {
  const _ShimmerBlock({
    required this.width,
    required this.height,
    required this.radius,
  });

  final double width;
  final double height;
  final double radius;

  @override
  State<_ShimmerBlock> createState() => _ShimmerBlockState();
}

class _ShimmerBlockState extends State<_ShimmerBlock>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.radius),
            gradient: LinearGradient(
              begin: Alignment(-1.5 + _controller.value * 3, 0),
              end: Alignment(-.5 + _controller.value * 3, 0),
              colors: const [
                Color(0xFFE5EDF6),
                Color(0xFFF5F9FD),
                Color(0xFFE5EDF6),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Pollutant {
  const _Pollutant(this.name, this.value, this.description);

  final String name;
  final String value;
  final String description;
}

class _BarSegment extends StatelessWidget {
  const _BarSegment(this.color);

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: ColoredBox(
        color: color,
        child: const SizedBox(height: 7),
      ),
    );
  }
}

class _SkylinePainter extends CustomPainter {
  const _SkylinePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paintA = Paint()
      ..color = const Color(0xFF91BCE4).withValues(alpha: .48);

    final paintB = Paint()
      ..color = const Color(0xFFB1D0ED).withValues(alpha: .7);

    final buildings = <Rect>[
      Rect.fromLTWH(
        size.width * .04,
        size.height * .48,
        size.width * .12,
        size.height * .52,
      ),
      Rect.fromLTWH(
        size.width * .18,
        size.height * .30,
        size.width * .10,
        size.height * .70,
      ),
      Rect.fromLTWH(
        size.width * .31,
        size.height * .52,
        size.width * .13,
        size.height * .48,
      ),
      Rect.fromLTWH(
        size.width * .48,
        size.height * .38,
        size.width * .12,
        size.height * .62,
      ),
      Rect.fromLTWH(
        size.width * .64,
        size.height * .22,
        size.width * .10,
        size.height * .78,
      ),
      Rect.fromLTWH(
        size.width * .78,
        size.height * .43,
        size.width * .15,
        size.height * .57,
      ),
      Rect.fromLTWH(
        size.width * .93,
        size.height * .55,
        size.width * .10,
        size.height * .45,
      ),
    ];

    for (var i = 0; i < buildings.length; i++) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          buildings[i],
          const Radius.circular(3),
        ),
        i.isEven ? paintA : paintB,
      );
    }

    canvas.drawCircle(
      Offset(size.width * .84, size.height * .25),
      17,
      Paint()
        ..color = const Color(0xFFFFD27A).withValues(alpha: .85),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
