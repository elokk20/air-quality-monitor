
class AirQuality {
  final String city;
  final String country;
  final int aqi;
  final DateTime updatedAt;

  final double? pm25;
  final double? pm10;
  final double? co;
  final double? no;
  final double? no2;
  final double? o3;
  final double? so2;
  final double? nh3;

  // Data cuaca
  final double? temperature;
  final double? humidity;
  final double? windSpeed;

  const AirQuality({
    required this.city,
    required this.country,
    required this.aqi,
    required this.updatedAt,
    required this.pm25,
    required this.pm10,
    required this.co,
    required this.no,
    required this.no2,
    required this.o3,
    required this.so2,
    required this.nh3,
    this.temperature,
    this.humidity,
    this.windSpeed,
  });

  factory AirQuality.fromJson({
    required String city,
    required String country,
    required Map<String, dynamic> json,
  }) {
    final list = json['list'] as List<dynamic>;

    if (list.isEmpty) {
      throw const FormatException(
        'Data kualitas udara tidak tersedia.',
      );
    }

    final data = list.first as Map<String, dynamic>;
    final main = data['main'] as Map<String, dynamic>;
    final components = data['components'] as Map<String, dynamic>;

    double? readValue(String key) {
      final value = components[key];

      if (value is num) {return value.toDouble();
      }
      return null;
    }

    double? readWeatherValue(String key) {
      final value = data[key];
      if (value is num) return value.toDouble();
      return null;
    }

    return AirQuality(
      city: city,
      country: country,
      aqi: (main['aqi'] as num).toInt(),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(
        (data['dt'] as num).toInt() * 1000,
        isUtc: true,
      ),
      pm25: readValue('pm2_5'),
      pm10: readValue('pm10'),
      co: readValue('co'),
      no: readValue('no'),
      no2: readValue('no2'),
      o3: readValue('o3'),
      so2: readValue('so2'),
      nh3: readValue('nh3'),

      // Membaca data cuaca jika tersedia
      temperature: readWeatherValue('temperature'),
      humidity: readWeatherValue('humidity'),
      windSpeed: readWeatherValue('wind_speed'),
    );
  }

  String get aqiLabel {
    switch (aqi) {
      case 1:
        return 'Baik';
      case 2:
        return 'Cukup';
      case 3:
        return 'Sedang';
      case 4:
        return 'Buruk';
      case 5:
        return 'Sangat Buruk';
      default:
        return 'Tidak diketahui';
    }
  }
}
