import 'package:flutter/material.dart';

import '../models/air_quality.dart';

class HomeDashboard extends StatefulWidget {
  const HomeDashboard({
    super.key,
    this.onSearchCity,
    this.onRefresh,
    this.onOpenDetails,
    this.airQuality,
    this.isLoading = false,
    this.errorMessage,
    this.lastCity,
  });

  final Future<void> Function(String city)? onSearchCity;
  final Future<void> Function()? onRefresh;
  final VoidCallback? onOpenDetails;

  final AirQuality? airQuality;
  final bool isLoading;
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

  final _searchController = TextEditingController();

  bool _searching = false;
  bool _refreshing = false;
  int _tab = 0;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _message(String value) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(value)));
  }

  Future<void> _search() async {
    final city = _searchController.text.trim();

    if (city.isEmpty) {
      _message('Masukkan nama kota terlebih dahulu.');
      return;
    }

    if (widget.onSearchCity == null) {
      _message('Pencarian kota belum dihubungkan ke API.');
      return;
    }

    setState(() => _searching = true);

    try {
      await widget.onSearchCity!(city);
    } catch (_) {
      if (mounted) {
        _message('Gagal mencari kota. Periksa koneksi internet dan nama kota.');
      }
    } finally {
      if (mounted) {
        setState(() => _searching = false);
      }
    }
  }

  Future<void> _refresh() async {
    if (widget.onRefresh == null) {
      _message('Refresh belum dihubungkan ke API.');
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: sky,
      body: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(child: _header()),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 112),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      _greeting(),
                      const SizedBox(height: 18),
                      _searchBar(),
                      if (widget.isLoading || widget.errorMessage != null) ...[
                        const SizedBox(height: 12),
                        _requestStatus(),
                      ],
                      const SizedBox(height: 18),
                      _heroCard(),
                      const SizedBox(height: 18),
                      _highlights(),
                      const SizedBox(height: 22),
                      _pollutants(),
                      const SizedBox(height: 22),
                      _recentCity(),
                    ]),
                  ),
                ),
              ],
            ),
            _bottomNavigation(),
          ],
        ),
      ),
    );
  }

  Widget _requestStatus() {
    if (widget.errorMessage != null) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF1F2),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFFECACA)),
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
                widget.errorMessage!,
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
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Mengambil data kualitas udara...',
            style: TextStyle(color: muted, fontSize: 11),
          ),
          const SizedBox(height: 7),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: const LinearProgressIndicator(
              minHeight: 4,
              backgroundColor: Color(0xFFD5E8FA),
              color: primary,
            ),
          ),
        ],
      );
    }

    return const SizedBox.shrink();
  }

  Widget _header() => Container(
    padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
    decoration: BoxDecoration(
      color: sky.withValues(alpha: .96),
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
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.cloud_rounded, color: primary, size: 25),
        ),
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
        const Spacer(),
        IconButton(
          tooltip: 'Notifikasi',
          onPressed: () => _message('Belum ada notifikasi.'),
          icon: const Icon(Icons.notifications_none_rounded, color: muted),
        ),
        const CircleAvatar(
          radius: 17,
          backgroundColor: primary,
          child: Icon(Icons.person_outline, color: white, size: 20),
        ),
      ],
    ),
  );

  Widget _greeting() => Row(
    children: [
      const Expanded(
        child: Column(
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
              style: TextStyle(color: muted, fontSize: 13, height: 1.45),
            ),
          ],
        ),
      ),
      const SizedBox(width: 12),
      Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: primary.withValues(alpha: .10),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: const Icon(Icons.eco_rounded, color: primary, size: 26),
      ),
    ],
  );

  Widget _searchBar() => Container(
    height: 54,
    padding: const EdgeInsets.only(left: 16, right: 7),
    decoration: BoxDecoration(
      color: white,
      borderRadius: BorderRadius.circular(30),
      boxShadow: [
        BoxShadow(
          color: primary.withValues(alpha: .08),
          blurRadius: 22,
          offset: const Offset(0, 7),
        ),
      ],
    ),
    child: Row(
      children: [
        const Icon(Icons.search_rounded, color: Color(0xFF94A3B8), size: 23),
        const SizedBox(width: 9),
        Expanded(
          child: TextField(
            controller: _searchController,
            textInputAction: TextInputAction.search,
            onSubmitted: (_) => _search(),
            decoration: const InputDecoration(
              hintText: 'Cari kota, misalnya Makassar...',
              hintStyle: TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
              border: InputBorder.none,
              isDense: true,
            ),
          ),
        ),
        SizedBox(
          width: 40,
          height: 40,
          child: ElevatedButton(
            onPressed: _searching ? null : _search,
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
                : const Icon(Icons.arrow_forward_rounded, size: 20),
          ),
        ),
      ],
    ),
  );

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
      2 => 'Kualitas udara cukup. Sebagian kecil orang yang sensitif mungkin perlu memperhatikan kondisi tubuh.',
      3 => 'Kelompok sensitif sebaiknya membatasi aktivitas luar ruangan yang terlalu lama.',
      4 => 'Kurangi aktivitas luar ruangan. Gunakan masker jika harus beraktivitas di luar.',
      5 => 'Hindari aktivitas luar ruangan dan tetap berada di dalam ruangan jika memungkinkan.',
      _ => 'Cari kota untuk melihat informasi kualitas udara terkini.',
    };

    return Container(
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: primary.withValues(alpha: .10),
            blurRadius: 28,
            offset: const Offset(0, 10),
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
                      colors: [Color(0xFFD8EAFB), Color(0xFFB9D9F7)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: CustomPaint(painter: _SkylinePainter()),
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
                  child: _pill(
                    const Icon(
                      Icons.my_location_rounded,
                      color: muted,
                      size: 17,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(17, 12, 17, 16),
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
                                Icons.location_on,
                                color: primary,
                                size: 18,
                              ),
                              const SizedBox(width: 3),
                              Expanded(
                                child: Text(
                                  data == null
                                      ? 'Menunggu data kota'
                                      : '${data.city}, ${data.country}',
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: navy,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const Padding(
                            padding: EdgeInsets.only(left: 21, top: 3),
                            child: Text(
                              'Data kualitas udara Open-Meteo',
                              style: TextStyle(color: muted, fontSize: 10),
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
                            horizontal: 12,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: statusColor.withValues(alpha: .10),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(
                                  text: aqi?.toString() ?? '-',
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
                          'Status: $status',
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
                                height: 1.45,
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
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        data == null
                            ? 'Menunggu pembaruan data'
                            : 'Pembaruan: ${data.updatedAt.toLocal()}',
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
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.refresh_rounded, size: 15),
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

  Widget _pill(Widget child) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
    decoration: BoxDecoration(
      color: white.withValues(alpha: .92),
      borderRadius: BorderRadius.circular(30),
      boxShadow: [BoxShadow(color: navy.withValues(alpha: .06), blurRadius: 8)],
    ),
    child: child,
  );

  Widget _highlights() {
    final data = widget.airQuality;
    final pm25 = data?.pm25;
    final temperature = data?.temperature;
    final humidity = data?.humidity;
    final windSpeed = data?.windSpeed;

    return _card(
      padding: const EdgeInsets.all(15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: _weatherTile(
                  Icons.thermostat_rounded,
                  temperature != null
                      ? '${temperature.toStringAsFixed(1)}°C'
                      : '--',
                  'Suhu',
                  const Color(0xFFF59E0B),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _weatherTile(
                  Icons.water_drop_outlined,
                  humidity != null ? '${humidity.toStringAsFixed(0)}%' : '--',
                  'Lembap',
                  const Color(0xFF3988E8),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _weatherTile(
                  Icons.air_rounded,
                  windSpeed != null ? windSpeed.toStringAsFixed(1) : '--',
                  'Angin km/j',
                  const Color(0xFF0891B2),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: pm25?.toStringAsFixed(1) ?? '--',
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
                  style: TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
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
          const SizedBox(height: 6),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Pedoman WHO: 15 µg/m³ (rata-rata 24 jam)',
                  style: TextStyle(color: Color(0xFF94A3B8), fontSize: 9),
                ),
              ),
              Text(
                'PM2.5',
                style: TextStyle(
                  color: muted,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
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
  ) => _card(
    padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 5),
    child: Column(
      children: [
        Icon(icon, color: iconColor, size: 21),
        const SizedBox(height: 5),
        Text(
          value,
          style: const TextStyle(
            color: navy,
            fontSize: 15,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(color: muted, fontSize: 10)),
      ],
    ),
  );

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
      _Pollutant('O₃', data?.o3?.toStringAsFixed(1) ?? '--', 'Ozon permukaan'),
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
        Row(
          children: [
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Detail Polutan Utama',
                    style: TextStyle(
                      color: navy,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(height: 3),
                  Text(
                    'Konsentrasi polutan dari Open-Meteo',
                    style: TextStyle(color: muted, fontSize: 11),
                  ),
                ],
              ),
            ),
            const Icon(Icons.info_outline_rounded, color: primary, size: 16),
            const SizedBox(width: 4),
            const Text(
              'µg/m³',
              style: TextStyle(
                color: primary,
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 11),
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
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF5FF),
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
                  style: TextStyle(color: Color(0xFF94A3B8), fontSize: 9),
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
            style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 9),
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
        Row(
          children: [
            const Icon(Icons.history_rounded, color: muted, size: 20),
            const SizedBox(width: 7),
            const Expanded(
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
                color: muted.withValues(alpha: .75),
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
                  color: const Color(0xFFEAF5FF),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Center(
                  child: Icon(
                    Icons.location_city_rounded,
                    color: primary,
                    size: 22,
                  ),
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
                onPressed: hasCity
                    ? () {
                        _searchController.text = city;
                        _search();
                      }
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
                    Icon(Icons.chevron_right_rounded, size: 15),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _card({required Widget child, required EdgeInsets padding}) =>
      Container(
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

  Widget _bottomNavigation() => Positioned(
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
            color: white.withValues(alpha: .96),
            borderRadius: BorderRadius.circular(40),
            boxShadow: [
              BoxShadow(
                color: navy.withValues(alpha: .12),
                blurRadius: 28,
                offset: const Offset(0, 9),
              ),
            ],
          ),
          child: Row(
            children: [
              _navItem(0, Icons.home_rounded, 'Beranda'),
              _navItem(1, Icons.analytics_outlined, 'Detail'),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _navItem(int index, IconData icon, String label) {
    final selected = _tab == index;

    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(30),
        onTap: () {
          setState(() => _tab = index);

          if (index == 1) {
            widget.onOpenDetails?.call();

            if (widget.onOpenDetails == null) {
              _message('Halaman detail akan dihubungkan berikutnya.');
            }
          }
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          height: 46,
          decoration: BoxDecoration(
            color: selected ? primary : Colors.transparent,
            borderRadius: BorderRadius.circular(30),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: primary.withValues(alpha: .22),
                      blurRadius: 14,
                      offset: const Offset(0, 5),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: selected ? white : muted),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  color: selected ? white : muted,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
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
  Widget build(BuildContext context) => Expanded(
    child: ColoredBox(color: color, child: const SizedBox(height: 7)),
  );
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
        RRect.fromRectAndRadius(buildings[i], const Radius.circular(3)),
        i.isEven ? paintA : paintB,
      );
    }

    canvas.drawCircle(
      Offset(size.width * .84, size.height * .25),
      17,
      Paint()..color = const Color(0xFFFFD27A).withValues(alpha: .85),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
