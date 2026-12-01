import 'dart:async';

import 'package:flutter/material.dart';

import '../models/air_quality.dart';
import '../widgets/aether_logo.dart';

class DetailScreen extends StatefulWidget {
  const DetailScreen({
    super.key,
    required this.airQuality,
    this.onBack,
    this.onRefresh,
  });

  final AirQuality airQuality;
  final VoidCallback? onBack;
  final Future<void> Function()? onRefresh;

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  static const primary = Color(0xFF004AC6);
  static const secondary = Color(0xFF0060AC);
  static const background = Color(0xFFEBF3FC);
  static const navy = Color(0xFF0F172A);
  static const muted = Color(0xFF64748B);
  static const white = Colors.white;
  static const subtle = Color(0xFFF8FAFC);
  static const border = Color(0xFFE2E8F0);

  bool _refreshing = false;

  @override
  void dispose() {
    _clockTimer?.cancel();
    super.dispose();
  }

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

  Color get _aqiColor {
    switch (widget.airQuality.aqi) {
      case 1:
        return const Color(0xFF10B981);
      case 2:
        return const Color(0xFF84CC16);
      case 3:
        return const Color(0xFFF59E0B);
      case 4:
        return const Color(0xFFF97316);
      case 5:
        return const Color(0xFFEF4444);
      default:
        return muted;
    }
  }

  Color get _aqiBackground {
    switch (widget.airQuality.aqi) {
      case 1:
        return const Color(0xFFECFDF5);
      case 2:
        return const Color(0xFFF7FEE7);
      case 3:
        return const Color(0xFFFFFBEB);
      case 4:
        return const Color(0xFFFFF7ED);
      case 5:
        return const Color(0xFFFEF2F2);
      default:
        return const Color(0xFFF1F5F9);
    }
  }

  Color get _aqiTextColor {
    switch (widget.airQuality.aqi) {
      case 1:
        return const Color(0xFF065F46);
      case 2:
        return const Color(0xFF3F6212);
      case 3:
        return const Color(0xFF92400E);
      case 4:
        return const Color(0xFF9A3412);
      case 5:
        return const Color(0xFF991B1B);
      default:
        return muted;
    }
  }

  String get _aqiDescription {
    switch (widget.airQuality.aqi) {
      case 1:
        return 'Kualitas udara tergolong baik. Kondisi ini umumnya mendukung aktivitas di luar ruangan.';
      case 2:
        return 'Kualitas udara cukup baik dan dapat diterima oleh sebagian besar masyarakat.';
      case 3:
        return 'Kelompok sensitif disarankan memperhatikan kondisi tubuh dan membatasi aktivitas berat di luar ruangan.';
      case 4:
        return 'Kualitas udara buruk. Pertimbangkan mengurangi aktivitas luar ruangan.';
      case 5:
        return 'Kualitas udara sangat buruk. Sebaiknya hindari aktivitas luar ruangan jika memungkinkan.';
      default:
        return 'Informasi kualitas udara belum dapat ditentukan.';
    }
  }

  String get _formattedDate {
  final date = _currentTime;

  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');
  final year = date.year.toString();
  final hour = date.hour.toString().padLeft(2, '0');
  final minute = date.minute.toString().padLeft(2, '0');

  final offset = date.timeZoneOffset;

  final zone = switch (offset.inMinutes) {
    420 => 'WIB',
    480 => 'WITA',
    540 => 'WIT',
    _ => 'UTC${offset.isNegative ? '-' : '+'}'
        '${offset.inHours.abs().toString().padLeft(2, '0')}:'
        '${(offset.inMinutes.abs() % 60).toString().padLeft(2, '0')}',
  };

  return '$day/$month/$year • $hour:$minute $zone';
}

  String _formatValue(double? value) {
    return value == null ? '--' : value.toStringAsFixed(2);
  }

  Future<void> _refresh() async {
    if (widget.onRefresh == null || _refreshing) return;

    setState(() => _refreshing = true);

    try {
      await widget.onRefresh!();
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal memperbarui data kualitas udara.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _refreshing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(child: _header()),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 35),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  _navigationRow(),
                  const SizedBox(height: 18),
                  _heroCard(),
                  const SizedBox(height: 20),
                  _recommendationSection(),
                  const SizedBox(height: 23),
                  _pollutantSection(),
                  const SizedBox(height: 20),
                  _trendSection(),
                  const SizedBox(height: 20),
                  _aqiScaleSection(),
                  const SizedBox(height: 16),
                  _sourceInformation(),
                  const SizedBox(height: 90),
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
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
      decoration: BoxDecoration(
        color: background.withValues(alpha: .96),
        boxShadow: [
          BoxShadow(
            color: navy.withValues(alpha: .04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          const AetherLogo(size: 36),
          const SizedBox(width: 9),
          const Text(
            'AETHER',
            style: TextStyle(
              color: navy,
              fontSize: 19,
              fontWeight: FontWeight.w800,
              letterSpacing: .5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _navigationRow() {
    return Row(
      children: [
        _roundButton(
          icon: Icons.arrow_back_rounded,
          onPressed: widget.onBack ?? () => Navigator.of(context).pop(),
          tooltip: 'Kembali ke Beranda',
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            children: [
              const Text(
                'Detail Kualitas Udara',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: navy,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                '${widget.airQuality.city} City Data',
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: muted,
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        _roundButton(
          icon: Icons.refresh_rounded,
          onPressed: _refreshing ? null : _refresh,
          tooltip: 'Segarkan Data',
          isLoading: _refreshing,
        ),
      ],
    );
  }

  Widget _roundButton({
    required IconData icon,
    required VoidCallback? onPressed,
    required String tooltip,
    bool isLoading = false,
  }) {
    return Material(
      color: white,
      borderRadius: BorderRadius.circular(15),
      elevation: 1,
      shadowColor: navy.withValues(alpha: .07),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(15),
        child: Tooltip(
          message: tooltip,
          child: SizedBox(
            width: 42,
            height: 42,
            child: Center(
              child: isLoading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: primary,
                      ),
                    )
                  : Icon(
                      icon,
                      color: navy,
                      size: 20,
                    ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _heroCard() {
    final data = widget.airQuality;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: navy.withValues(alpha: .07),
            blurRadius: 18,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 130,
            child: Stack(
              fit: StackFit.expand,
              children: [
                const CustomPaint(
                  painter: _DetailSkylinePainter(),
                ),
                Positioned(
                  top: 12,
                  left: 12,
                  child: _bannerBadge(
                    Icons.location_on_rounded,
                    '${data.city}, ${data.country}',
                  ),
                ),
                Positioned(
                  top: 12,
                  right: 12,
                  child: _liveBadge(),
                ),
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  height: 45,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          white.withValues(alpha: 0),
                          white.withValues(alpha: .92),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 17),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${data.city}, ${data.country}',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: navy,
                              fontSize: 20,
                              height: 1.25,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -.4,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Row(
                            children: [
                              const Icon(
                                Icons.schedule_rounded,
                                size: 13,
                                color: muted,
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  'Waktu sekarang: $_formattedDate',
                                  style: const TextStyle(
                                    color: muted,
                                    fontSize: 10,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEAF1FF),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'OPEN-METEO',
                        style: TextStyle(
                          color: primary,
                          fontSize: 8,
                          fontWeight: FontWeight.w800,
                          letterSpacing: .4,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 15),
                _aqiSummaryBox(),
                const SizedBox(height: 12),
                _environmentConditions(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _bannerBadge(IconData icon, String label) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 220),
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: white.withValues(alpha: .88),
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: navy.withValues(alpha: .05),
            blurRadius: 8,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: primary, size: 14),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: navy,
                fontSize: 9,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _liveBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: white.withValues(alpha: .9),
        borderRadius: BorderRadius.circular(30),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.circle,
            color: Color(0xFF10B981),
            size: 7,
          ),
          SizedBox(width: 5),
          Text(
            'DATA TERSEDIA',
            style: TextStyle(
              color: navy,
              fontSize: 8,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  Widget _aqiSummaryBox() {
    final aqi = widget.airQuality.aqi;

    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: _aqiBackground,
        borderRadius: BorderRadius.circular(17),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: _aqiColor,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'AQI $aqi • ${widget.airQuality.aqiLabel}',
                    style: const TextStyle(
                      color: white,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(height: 9),
                Text(
                  _aqiDescription,
                  style: TextStyle(
                    color: _aqiTextColor,
                    fontSize: 10,
                    height: 1.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Container(
            width: 78,
            height: 78,
            decoration: BoxDecoration(
              color: white,
              borderRadius: BorderRadius.circular(17),
              boxShadow: [
                BoxShadow(
                  color: navy.withValues(alpha: .06),
                  blurRadius: 9,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '$aqi',
                  style: TextStyle(
                    color: _aqiColor,
                    fontSize: 36,
                    height: 1,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'SKALA AQI',
                  style: TextStyle(
                    color: muted,
                    fontSize: 8,
                    fontWeight: FontWeight.w800,
                    letterSpacing: .5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _environmentConditions() {
    final data = widget.airQuality;

    return Row(
      children: [
        Expanded(
          child: _conditionItem(
            Icons.thermostat_rounded,
            'Suhu',
            data.temperature == null
                ? '--'
                : '${data.temperature!.toStringAsFixed(1)}°C',
          ),
        ),
        const SizedBox(width: 7),
        Expanded(
          child: _conditionItem(
            Icons.water_drop_outlined,
            'Kelembapan',
            data.humidity == null
                ? '--'
                : '${data.humidity!.toStringAsFixed(0)}%',
          ),
        ),
        const SizedBox(width: 7),
        Expanded(
          child: _conditionItem(
            Icons.air_rounded,
            'Angin',
            data.windSpeed == null
                ? '--'
                : '${data.windSpeed!.toStringAsFixed(1)} km/j',
          ),
        ),
      ],
    );
  }

  Widget _conditionItem(
    IconData icon,
    String label,
    String value,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 7,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: subtle,
        borderRadius: BorderRadius.circular(13),
      ),
      child: Column(
        children: [
          Icon(icon, color: primary, size: 19),
          const SizedBox(height: 5),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: muted,
              fontSize: 9,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: navy,
              fontSize: 10,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  Widget _recommendationSection() {
    final aqi = widget.airQuality.aqi;

    final recommendations = [
      _Recommendation(
        Icons.masks_rounded,
        'Masker',
        aqi >= 4
            ? 'Gunakan saat di luar.'
            : aqi == 3
                ? 'Disarankan bagi kelompok sensitif.'
                : 'Tidak wajib berdasarkan AQI.',
        primary,
      ),
      _Recommendation(
        Icons.window_rounded,
        'Jendela',
        aqi >= 4
            ? 'Kurangi udara luar masuk.'
            : 'Atur ventilasi berkala.',
        const Color(0xFF0891B2),
      ),
      _Recommendation(
        Icons.air_rounded,
        'Purifier',
        aqi >= 3
            ? 'Pertimbangkan untuk diaktifkan.'
            : 'Jaga kebersihan filter.',
        const Color(0xFF8B5CF6),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Rekomendasi Lingkungan',
          style: TextStyle(
            color: navy,
            fontSize: 17,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Saran praktis berdasarkan kategori kualitas udara.',
          style: TextStyle(
            color: muted,
            fontSize: 11,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < recommendations.length; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(
                child: _recommendationCard(recommendations[i]),
              ),
            ],
          ],
        ),
      ],
    );
  }

  Widget _recommendationCard(_Recommendation item) {
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 12, 8, 11),
      decoration: BoxDecoration(
        color: subtle,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: item.color.withValues(alpha: .1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              item.icon,
              color: item.color,
              size: 19,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            item.title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: navy,
              fontSize: 10,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            item.description,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: muted,
              fontSize: 9,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _pollutantSection() {
    final data = widget.airQuality;

    final pollutants = [
      _Pollutant('PM2.5', data.pm25, 'Partikel diameter < 2.5 µm'),
      _Pollutant('PM10', data.pm10, 'Partikel diameter < 10 µm'),
      _Pollutant('CO', data.co, 'Karbon monoksida'),
      _Pollutant('NO', data.no, 'Nitrogen monoksida'),
      _Pollutant('NO₂', data.no2, 'Nitrogen dioksida'),
      _Pollutant('O₃', data.o3, 'Ozon permukaan tanah'),
      _Pollutant('SO₂', data.so2, 'Sulfur dioksida'),
      _Pollutant('NH₃', data.nh3, 'Amonia'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Konsentrasi Polutan',
                    style: TextStyle(
                      color: navy,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Data konsentrasi partikel dari Open-Meteo.',
                    style: TextStyle(
                      color: muted,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 9,
                vertical: 6,
              ),
              decoration: BoxDecoration(
                color: white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                'µg/m³',
                style: TextStyle(
                  color: muted,
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: pollutants.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            mainAxisExtent: 119,
          ),
          itemBuilder: (context, index) {
            return _pollutantCard(pollutants[index]);
          },
        ),
      ],
    );
  }

  Widget _pollutantCard(_Pollutant item) {
    final hasValue = item.value != null;

    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: border.withValues(alpha: .65)),
        boxShadow: [
          BoxShadow(
            color: navy.withValues(alpha: .025),
            blurRadius: 9,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  item.name,
                  style: const TextStyle(
                    color: navy,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Container(
                width: 9,
                height: 9,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: hasValue ? _aqiColor : const Color(0xFFCBD5E1),
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            item.description,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: muted,
              fontSize: 9,
            ),
          ),
          const Spacer(),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Text(
                  _formatValue(item.value),
                  style: const TextStyle(
                    color: navy,
                    fontSize: 21,
                    height: 1.1,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -.5,
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.only(bottom: 2),
                child: Text(
                  'µg/m³',
                  style: TextStyle(
                    color: muted,
                    fontSize: 8,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: hasValue ? 1 : 0,
              minHeight: 4,
              backgroundColor: const Color(0xFFE2E8F0),
              valueColor: AlwaysStoppedAnimation<Color>(
                hasValue ? _aqiColor : const Color(0xFFCBD5E1),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _trendSection() {
    return _whiteCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tren AQI Hari Ini',
                      style: TextStyle(
                        color: navy,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Riwayat perubahan kualitas udara',
                      style: TextStyle(
                        color: muted,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: _aqiBackground,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'AQI ${widget.airQuality.aqi}',
                  style: TextStyle(
                    color: _aqiTextColor,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: subtle,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.show_chart_rounded,
                  color: primary,
                  size: 23,
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Data historis per jam belum tersedia. '
                    'Grafik tren akan ditampilkan setelah data historis '
                    'diintegrasikan.',
                    style: TextStyle(
                      color: muted,
                      fontSize: 10,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _aqiScaleSection() {
    final levels = [
      _AqiLevel(
        1,
        'Baik',
        'Kualitas udara baik dan risiko kesehatan relatif rendah.',
        const Color(0xFF10B981),
        const Color(0xFFECFDF5),
        const Color(0xFF065F46),
        'Ideal',
      ),
      _AqiLevel(
        2,
        'Cukup',
        'Kualitas udara dapat diterima oleh sebagian besar masyarakat.',
        const Color(0xFF84CC16),
        const Color(0xFFF7FEE7),
        const Color(0xFF3F6212),
        'Aman',
      ),
      _AqiLevel(
        3,
        'Sedang',
        'Kelompok sensitif perlu memperhatikan kondisi kualitas udara.',
        const Color(0xFFF59E0B),
        const Color(0xFFFFFBEB),
        const Color(0xFF92400E),
        'Waspada',
      ),
      _AqiLevel(
        4,
        'Buruk',
        'Kelompok sensitif sebaiknya mengurangi aktivitas luar ruangan.',
        const Color(0xFFF97316),
        const Color(0xFFFFF7ED),
        const Color(0xFF9A3412),
        'Kurangi aktivitas',
      ),
      _AqiLevel(
        5,
        'Sangat Buruk',
        'Kualitas udara sangat buruk dan perlu diwaspadai seluruh masyarakat.',
        const Color(0xFFEF4444),
        const Color(0xFFFEF2F2),
        const Color(0xFF991B1B),
        'Bahaya',
      ),
    ];

    return _whiteCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: primary.withValues(alpha: .09),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.info_outline_rounded,
                  color: secondary,
                  size: 19,
                ),
              ),
              const SizedBox(width: 9),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Panduan Skala AQI',
                      style: TextStyle(
                        color: navy,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Klasifikasi indeks kualitas udara 1–5',
                      style: TextStyle(
                        color: muted,
                        fontSize: 9,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          ...levels.map(_aqiLevelItem),
        ],
      ),
    );
  }

  Widget _aqiLevelItem(_AqiLevel level) {
    final isCurrent = widget.airQuality.aqi == level.number;

    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: level.background,
        borderRadius: BorderRadius.circular(14),
        border: isCurrent
            ? Border.all(
                color: level.color.withValues(alpha: .65),
                width: 1.5,
              )
            : null,
      ),
      child: Row(
        children: [
          Container(
            width: 31,
            height: 31,
            decoration: BoxDecoration(
              color: level.color,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Text(
                '${level.number}',
                style: const TextStyle(
                  color: white,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        level.label,
                        style: TextStyle(
                          color: level.textColor,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    if (isCurrent) ...[
                      const SizedBox(width: 5),
                      Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: level.color,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  level.description,
                  style: TextStyle(
                    color: level.textColor,
                    fontSize: 9,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 7,
              vertical: 5,
            ),
            decoration: BoxDecoration(
              color: white.withValues(alpha: .8),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              isCurrent ? 'Saat ini' : level.tag,
              style: TextStyle(
                color: level.textColor,
                fontSize: 8,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sourceInformation() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFE2EEFB),
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline_rounded,
            color: muted,
            size: 19,
          ),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Data kualitas udara dan cuaca diperoleh melalui '
              'Open-Meteo REST API. Kategori AQI pada aplikasi '
              'menggunakan penyederhanaan skala 1–5 berdasarkan nilai '
              'US AQI. Nilai polutan yang tidak tersedia dari API '
              'ditampilkan sebagai --.',
              style: TextStyle(
                color: Color(0xFF475569),
                fontSize: 10,
                height: 1.55,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _whiteCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(19),
        boxShadow: [
          BoxShadow(
            color: navy.withValues(alpha: .045),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _Pollutant {
  const _Pollutant(
    this.name,
    this.value,
    this.description,
  );

  final String name;
  final double? value;
  final String description;
}

class _Recommendation {
  const _Recommendation(
    this.icon,
    this.title,
    this.description,
    this.color,
  );

  final IconData icon;
  final String title;
  final String description;
  final Color color;
}

class _AqiLevel {
  const _AqiLevel(
    this.number,
    this.label,
    this.description,
    this.color,
    this.background,
    this.textColor,
    this.tag,
  );

  final int number;
  final String label;
  final String description;
  final Color color;
  final Color background;
  final Color textColor;
  final String tag;
}

class _DetailSkylinePainter extends CustomPainter {
  const _DetailSkylinePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    final backgroundPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFFDCEEFF),
          Color(0xFFB9D9F7),
          Color(0xFFFCE6C4),
        ],
      ).createShader(rect);

    canvas.drawRect(rect, backgroundPaint);

    final sunPaint = Paint()
      ..color = const Color(0xFFFFD27A).withValues(alpha: .9);

    canvas.drawCircle(
      Offset(size.width * .82, size.height * .32),
      22,
      sunPaint,
    );

    final cloudPaint = Paint()
      ..color = Colors.white.withValues(alpha: .4);

    canvas.drawCircle(
      Offset(size.width * .25, size.height * .27),
      15,
      cloudPaint,
    );

    canvas.drawCircle(
      Offset(size.width * .29, size.height * .23),
      19,
      cloudPaint,
    );

    canvas.drawCircle(
      Offset(size.width * .34, size.height * .28),
      13,
      cloudPaint,
    );

    final buildingPaintA = Paint()
      ..color = const Color(0xFF83ACD2).withValues(alpha: .75);

    final buildingPaintB = Paint()
      ..color = const Color(0xFF5D91C2).withValues(alpha: .55);

    final buildings = <Rect>[
      Rect.fromLTWH(
        size.width * .02,
        size.height * .56,
        size.width * .11,
        size.height * .44,
      ),
      Rect.fromLTWH(
        size.width * .15,
        size.height * .35,
        size.width * .10,
        size.height * .65,
      ),
      Rect.fromLTWH(
        size.width * .27,
        size.height * .52,
        size.width * .12,
        size.height * .48,
      ),
      Rect.fromLTWH(
        size.width * .42,
        size.height * .39,
        size.width * .12,
        size.height * .61,
      ),
      Rect.fromLTWH(
        size.width * .57,
        size.height * .25,
        size.width * .10,
        size.height * .75,
      ),
      Rect.fromLTWH(
        size.width * .70,
        size.height * .46,
        size.width * .13,
        size.height * .54,
      ),
      Rect.fromLTWH(
        size.width * .86,
        size.height * .52,
        size.width * .12,
        size.height * .48,
      ),
    ];

    for (var i = 0; i < buildings.length; i++) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          buildings[i],
          const Radius.circular(3),
        ),
        i.isEven ? buildingPaintA : buildingPaintB,
      );
    }

    final groundPaint = Paint()
      ..color = const Color(0xFF6F9FC8).withValues(alpha: .55);

    canvas.drawRect(
      Rect.fromLTWH(
        0,
        size.height * .94,
        size.width,
        size.height * .06,
      ),
      groundPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
