import 'package:flutter/material.dart';

import '../models/air_quality.dart';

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
  static const primary = Color(0xFF3988E8);
  static const sky = Color(0xFFEAF5FF);
  static const navy = Color(0xFF20334A);
  static const muted = Color(0xFF64748B);
  static const white = Colors.white;

  bool _refreshing = false;

  Color get _aqiColor {
    switch (widget.airQuality.aqi) {
      case 1:
        return const Color(0xFF059669);
      case 2:
        return const Color(0xFF84CC16);
      case 3:
        return const Color(0xFFF59E0B);
      case 4:
        return const Color(0xFFF97316);
      case 5:
        return const Color(0xFFDC2626);
      default:
        return muted;
    }
  }

  String get _aqiDescription {
    switch (widget.airQuality.aqi) {
      case 1:
        return 'Udara tergolong baik. Kondisi ini umumnya mendukung aktivitas di luar ruangan.';
      case 2:
        return 'Kualitas udara cukup baik. Orang yang sangat sensitif dapat memperhatikan kondisi tubuh.';
      case 3:
        return 'Kelompok sensitif disarankan membatasi aktivitas luar ruangan yang terlalu lama.';
      case 4:
        return 'Kualitas udara buruk. Pertimbangkan mengurangi aktivitas luar ruangan.';
      case 5:
        return 'Kualitas udara sangat buruk. Sebaiknya hindari aktivitas luar ruangan jika memungkinkan.';
      default:
        return 'Informasi kualitas udara belum dapat ditentukan.';
    }
  }

  String get _formattedDate {
    final date = widget.airQuality.updatedAt.toLocal();

    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year.toString();

    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');

    return '$day/$month/$year • $hour:$minute';
  }

  Future<void> _refresh() async {
    if (widget.onRefresh == null) return;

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
      backgroundColor: sky,
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(child: _header()),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 35),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  _titleSection(),
                  const SizedBox(height: 17),
                  _locationCard(),
                  const SizedBox(height: 17),
                  _aqiCard(),
                  const SizedBox(height: 22),
                  _recommendationSection(),
                  const SizedBox(height: 23),
                  _pollutantSection(),
                  const SizedBox(height: 23),
                  _aqiScaleSection(),
                  const SizedBox(height: 18),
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
      padding: const EdgeInsets.fromLTRB(16, 7, 16, 10),
      decoration: BoxDecoration(
        color: sky,
        boxShadow: [
          BoxShadow(
            color: navy.withValues(alpha: .04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: widget.onBack ?? () => Navigator.of(context).pop(),
            icon: const Icon(
              Icons.arrow_back_rounded,
              color: navy,
            ),
          ),
          const SizedBox(width: 5),
          const Icon(
            Icons.cloud_rounded,
            color: primary,
            size: 25,
          ),
          const SizedBox(width: 7),
          const Text(
            'AETHER',
            style: TextStyle(
              color: navy,
              fontSize: 18,
              fontWeight: FontWeight.w800,
              letterSpacing: .5,
            ),
          ),
          const Spacer(),
          IconButton(
            tooltip: 'Segarkan data',
            onPressed: _refreshing ? null : _refresh,
            icon: _refreshing
                ? const SizedBox(
                    width: 19,
                    height: 19,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: primary,
                    ),
                  )
                : const Icon(
                    Icons.refresh_rounded,
                    color: primary,
                  ),
          ),
        ],
      ),
    );
  }

  Widget _titleSection() {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Detail Kualitas Udara',
          style: TextStyle(
            color: navy,
            fontSize: 23,
            fontWeight: FontWeight.w800,
            letterSpacing: -.5,
          ),
        ),
        SizedBox(height: 5),
        Text(
          'Kenali kondisi udara dan konsentrasi polutan di kota pilihanmu.',
          style: TextStyle(
            color: muted,
            fontSize: 12,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _locationCard() {
    final data = widget.airQuality;

    return Container(
      height: 155,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          colors: [
            Color(0xFFD8EAFB),
            Color(0xFFB9D9F7),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        children: [
          const Positioned.fill(
            child: CustomPaint(
              painter: _DetailSkylinePainter(),
            ),
          ),
          Positioned(
            top: 13,
            left: 15,
            child: _smallBadge(
              Icons.location_on_rounded,
              '${data.city}, ${data.country}',
            ),
          ),
          Positioned(
            bottom: 14,
            left: 16,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'PEMANTAUAN KUALITAS UDARA',
                  style: TextStyle(
                    color: navy,
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'Diperbarui $_formattedDate',
                  style: const TextStyle(
                    color: navy,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            top: 13,
            right: 14,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 6,
              ),
              decoration: BoxDecoration(
                color: white.withValues(alpha: .9),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.circle,
                    color: Color(0xFF10B981),
                    size: 8,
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
            ),
          ),
        ],
      ),
    );
  }

  Widget _smallBadge(IconData icon, String label) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 235),
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: white.withValues(alpha: .9),
        borderRadius: BorderRadius.circular(20),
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
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _aqiCard() {
    final aqi = widget.airQuality.aqi;

    return _card(
      padding: const EdgeInsets.all(17),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Indeks Kualitas Udara',
                  style: TextStyle(
                    color: navy,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: _aqiColor.withValues(alpha: .1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  widget.airQuality.aqiLabel.toUpperCase(),
                  style: TextStyle(
                    color: _aqiColor,
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 19),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 112,
                height: 112,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _aqiColor.withValues(alpha: .08),
                  border: Border.all(
                    color: _aqiColor.withValues(alpha: .25),
                    width: 8,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '$aqi',
                      style: TextStyle(
                        color: _aqiColor,
                        fontSize: 43,
                        height: 1,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'SKALA 1–5',
                      style: TextStyle(
                        color: muted,
                        fontSize: 8,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 17),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.airQuality.aqiLabel,
                      style: TextStyle(
                        color: _aqiColor,
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      _aqiDescription,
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
          const SizedBox(height: 19),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Row(
              children: [
                _scaleSegment(const Color(0xFF10B981), aqi == 1),
                _scaleSegment(const Color(0xFF84CC16), aqi == 2),
                _scaleSegment(const Color(0xFFF59E0B), aqi == 3),
                _scaleSegment(const Color(0xFFF97316), aqi == 4),
                _scaleSegment(const Color(0xFFDC2626), aqi == 5),
              ],
            ),
          ),
          const SizedBox(height: 7),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Baik',
                style: TextStyle(color: muted, fontSize: 9),
              ),
              Text(
                'Sangat Buruk',
                style: TextStyle(color: muted, fontSize: 9),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _scaleSegment(Color color, bool selected) {
    return Expanded(
      child: Container(
        height: selected ? 11 : 7,
        margin: const EdgeInsets.symmetric(horizontal: 1),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }

  Widget _recommendationSection() {
    final aqi = widget.airQuality.aqi;

    final recommendations = [
      _Recommendation(
        Icons.masks_rounded,
        'Penggunaan Masker',
        aqi >= 4
            ? 'Pertimbangkan menggunakan masker yang sesuai saat harus beraktivitas di luar.'
            : aqi == 3
                ? 'Kelompok sensitif dapat mempertimbangkan masker saat beraktivitas di luar.'
                : 'Masker umumnya tidak diperlukan hanya berdasarkan kategori AQI ini.',
        const Color(0xFF3988E8),
      ),
      _Recommendation(
        Icons.window_rounded,
        'Ventilasi Ruangan',
        aqi >= 4
            ? 'Kurangi masuknya udara luar ketika kualitas udara sedang buruk.'
            : 'Ventilasi ruangan secara berkala sesuai kondisi udara di luar.',
        const Color(0xFF0891B2),
      ),
      _Recommendation(
        Icons.air_rounded,
        'Air Purifier',
        aqi >= 3
            ? 'Penggunaan air purifier dengan filter yang sesuai dapat membantu mengurangi partikel di dalam ruangan.'
            : 'Pastikan sirkulasi udara dan kebersihan filter perangkat tetap terjaga.',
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
          style: TextStyle(color: muted, fontSize: 11),
        ),
        const SizedBox(height: 12),
        ...recommendations.map(_recommendationCard),
      ],
    );
  }

  Widget _recommendationCard(_Recommendation item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(17),
        boxShadow: [
          BoxShadow(
            color: primary.withValues(alpha: .045),
            blurRadius: 13,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 39,
            height: 39,
            decoration: BoxDecoration(
              color: item.color.withValues(alpha: .1),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(
              item.icon,
              color: item.color,
              size: 21,
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: const TextStyle(
                    color: navy,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  item.description,
                  style: const TextStyle(
                    color: muted,
                    fontSize: 10,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _pollutantSection() {
    final data = widget.airQuality;

    final pollutants = [
      _Pollutant('PM2.5', data.pm25, 'Partikel halus'),
      _Pollutant('PM10', data.pm10, 'Partikel kasar'),
      _Pollutant('CO', data.co, 'Karbon monoksida'),
      _Pollutant('NO', data.no, 'Nitrogen monoksida'),
      _Pollutant('NO₂', data.no2, 'Nitrogen dioksida'),
      _Pollutant('O₃', data.o3, 'Ozon permukaan'),
      _Pollutant('SO₂', data.so2, 'Sulfur dioksida'),
      _Pollutant('NH₃', data.nh3, 'Amonia'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Detail Konsentrasi Polutan',
          style: TextStyle(
            color: navy,
            fontSize: 17,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Nilai konsentrasi polutan dari Open-Meteo.',
          style: TextStyle(color: muted, fontSize: 11),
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
            mainAxisExtent: 112,
          ),
          itemBuilder: (context, index) {
            return _pollutantCard(pollutants[index]);
          },
        ),
      ],
    );
  }

  Widget _pollutantCard(_Pollutant item) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(17),
        boxShadow: [
          BoxShadow(
            color: primary.withValues(alpha: .05),
            blurRadius: 14,
            offset: const Offset(0, 4),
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
              const Icon(
                Icons.air_rounded,
                color: primary,
                size: 17,
              ),
            ],
          ),
          const Spacer(),
          Text(
            item.value != null ? item.value!.toStringAsFixed(2) : '--',
            style: const TextStyle(
              color: navy,
              fontSize: 22,
              fontWeight: FontWeight.w800,
              letterSpacing: -.5,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            item.description,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: muted,
              fontSize: 9,
            ),
          ),
          const SizedBox(height: 2),
          const Text(
            'µg/m³',
            style: TextStyle(
              color: Color(0xFF94A3B8),
              fontSize: 8,
            ),
          ),
        ],
      ),
    );
  }

  Widget _aqiScaleSection() {
    final levels = [
      _AqiLevel(1, 'Baik', 'Kualitas udara baik.', const Color(0xFF10B981)),
      _AqiLevel(2, 'Cukup', 'Kualitas udara cukup baik.', const Color(0xFF84CC16)),
      _AqiLevel(3, 'Sedang', 'Kelompok sensitif perlu waspada.', const Color(0xFFF59E0B)),
      _AqiLevel(4, 'Buruk', 'Batasi aktivitas luar ruangan.', const Color(0xFFF97316)),
      _AqiLevel(5, 'Sangat Buruk', 'Hindari aktivitas luar ruangan.', const Color(0xFFDC2626)),
    ];

    return _card(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Panduan Kategori AQI',
            style: TextStyle(
              color: navy,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Skala kategori yang digunakan dalam aplikasi AETHER.',
            style: TextStyle(
              color: muted,
              fontSize: 10,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 13),
          ...levels.map(
            (level) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: level.color.withValues(alpha: .12),
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Center(
                      child: Text(
                        '${level.number}',
                        style: TextStyle(
                          color: level.color,
                          fontSize: 12,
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
                        Text(
                          level.label,
                          style: const TextStyle(
                            color: navy,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          level.description,
                          style: const TextStyle(
                            color: muted,
                            fontSize: 9,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 8,
                    height: 25,
                    decoration: BoxDecoration(
                      color: level.color,
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sourceInformation() {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: primary.withValues(alpha: .07),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: primary.withValues(alpha: .12),
        ),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline_rounded,
            color: primary,
            size: 19,
          ),
          SizedBox(width: 9),
          Expanded(
            child: Text(
              'Data kualitas udara dan cuaca diperoleh dari Open-Meteo. '
              'AQI pada aplikasi menggunakan penyederhanaan skala 1–5 '
              'berdasarkan nilai US AQI. Nilai polutan yang tidak tersedia '
              'dari API ditampilkan sebagai --.',
              style: TextStyle(
                color: muted,
                fontSize: 10,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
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
        borderRadius: BorderRadius.circular(20),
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
  );

  final int number;
  final String label;
  final String description;
  final Color color;
}

class _DetailSkylinePainter extends CustomPainter {
  const _DetailSkylinePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paintA = Paint()
      ..color = const Color(0xFF91BCE4).withValues(alpha: .48);

    final paintB = Paint()
      ..color = const Color(0xFFB1D0ED).withValues(alpha: .7);

    final buildings = <Rect>[
      Rect.fromLTWH(size.width * .03, size.height * .45, size.width * .12, size.height * .55),
      Rect.fromLTWH(size.width * .17, size.height * .27, size.width * .10, size.height * .73),
      Rect.fromLTWH(size.width * .30, size.height * .52, size.width * .13, size.height * .48),
      Rect.fromLTWH(size.width * .46, size.height * .37, size.width * .12, size.height * .63),
      Rect.fromLTWH(size.width * .62, size.height * .23, size.width * .11, size.height * .77),
      Rect.fromLTWH(size.width * .77, size.height * .43, size.width * .15, size.height * .57),
      Rect.fromLTWH(size.width * .94, size.height * .55, size.width * .10, size.height * .45),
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
      Paint()..color = const Color(0xFFFFD27A).withValues(alpha: .85),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}