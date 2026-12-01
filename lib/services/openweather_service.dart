
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/air_quality.dart';

class OpenWeatherService {
  final http.Client _client;

  OpenWeatherService({http.Client? client})
      : _client = client ?? http.Client();

  Future<AirQuality> fetchAirQuality(String city) async {
    final trimmedCity = city.trim();

    if (trimmedCity.isEmpty) {
      throw Exception('Nama kota tidak boleh kosong.');
    }

    final geocodingUri = Uri.https(
      'geocoding-api.open-meteo.com',
      '/v1/search',
      {
        'name': trimmedCity,
        'count': '1',
        'language': 'id',
        'format': 'json',
      },
    );

    final geocodingResponse = await _client
        .get(geocodingUri)
        .timeout(const Duration(seconds: 15));

    if (geocodingResponse.statusCode != 200) {
      throw Exception('Gagal mencari lokasi kota.');
    }

    final geocodingJson =
        jsonDecode(geocodingResponse.body) as Map<String, dynamic>;

    final results = geocodingJson['results'] as List<dynamic>?;

    if (results == null || results.isEmpty) {
      throw Exception('Kota "$trimmedCity" tidak ditemukan.');
    }

    final location = results.first as Map<String, dynamic>;

    return fetchAirQualityByCoordinates(
      latitude: (location['latitude'] as num).toDouble(),
      longitude: (location['longitude'] as num).toDouble(),
      cityName: location['name'] as String? ?? trimmedCity,
      country: location['country'] as String? ?? '',
    );
  }

  Future<AirQuality> fetchAirQualityByCoordinates({
    required double latitude,
    required double longitude,
    required String cityName,
    required String country,
  }) async {
    if (!latitude.isFinite ||
        !longitude.isFinite ||
        latitude < -90 ||
        latitude > 90 ||
        longitude < -180 ||
        longitude > 180) {
      throw Exception('Koordinat lokasi tidak valid.');
    }

    final airQualityUri = Uri.https(
      'air-quality-api.open-meteo.com',
      '/v1/air-quality',
      {
        'latitude': latitude.toString(),
        'longitude': longitude.toString(),
        'current':
            'pm2_5,pm10,carbon_monoxide,nitrogen_dioxide,ozone,sulphur_dioxide,ammonia,us_aqi',
        'timezone': 'GMT',
      },
    );

    final airQualityResponse = await _client
        .get(airQualityUri)
        .timeout(const Duration(seconds: 15));

    if (airQualityResponse.statusCode != 200) {
      throw Exception('Gagal mengambil data kualitas udara.');
    }

    final airQualityJson =
        jsonDecode(airQualityResponse.body) as Map<String, dynamic>;

    final airCurrent =
        airQualityJson['current'] as Map<String, dynamic>?;

    if (airCurrent == null) {
      throw Exception('Data kualitas udara belum tersedia.');
    }

    final weatherUri = Uri.https(
      'api.open-meteo.com',
      '/v1/forecast',
      {
        'latitude': latitude.toString(),
        'longitude': longitude.toString(),
        'current':
            'temperature_2m,relative_humidity_2m,wind_speed_10m',
        'timezone': 'GMT',
      },
    );

    final weatherResponse = await _client
        .get(weatherUri)
        .timeout(const Duration(seconds: 15));

    if (weatherResponse.statusCode != 200) {
      throw Exception('Gagal mengambil data cuaca.');
    }

    final weatherJson =
        jsonDecode(weatherResponse.body) as Map<String, dynamic>;

    final weatherCurrent =
        weatherJson['current'] as Map<String, dynamic>?;

    if (weatherCurrent == null) {
      throw Exception('Data cuaca belum tersedia.');
    }

    final usAqi = (airCurrent['us_aqi'] as num?)?.toDouble();

    if (usAqi == null) {
      throw Exception('Indeks kualitas udara belum tersedia.');
    }

    final int aqi;

    if (usAqi <= 50) {
      aqi = 1;
    } else if (usAqi <= 100) {
      aqi = 2;
    } else if (usAqi <= 150) {
      aqi = 3;
    } else if (usAqi <= 200) {
      aqi = 4;
    } else {
      aqi = 5;
    }

    final currentTime = airCurrent['time'] as String?;

    final updatedAt = currentTime != null
        ? DateTime.parse(
            currentTime.endsWith('Z')
                ? currentTime
                : '${currentTime}Z',
          ).toUtc()
        : DateTime.now().toUtc();

    final convertedJson = {
      'list': [
        {
          'main': {
            'aqi': aqi,
          },
          'dt': updatedAt.millisecondsSinceEpoch ~/ 1000,
          'components': {
            'pm2_5': airCurrent['pm2_5'],
            'pm10': airCurrent['pm10'],
            'co': airCurrent['carbon_monoxide'],
            'no': null,
            'no2': airCurrent['nitrogen_dioxide'],
            'o3': airCurrent['ozone'],
            'so2': airCurrent['sulphur_dioxide'],
            'nh3': airCurrent['ammonia'],
          },
          'temperature': weatherCurrent['temperature_2m'],
          'humidity': weatherCurrent['relative_humidity_2m'],
          'wind_speed': weatherCurrent['wind_speed_10m'],
        }
      ],
    };

    return AirQuality.fromJson(
      city: cityName,
      country: country,
      json: convertedJson,
    );
  }

  void dispose() {
    _client.close();
  }
}
