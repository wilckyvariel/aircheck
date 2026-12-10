import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/air_quality_model.dart';

class WaqiService {
  Future<AirQualityModel> getAirQuality(String city) async {
    final url = Uri.parse(
      '${ApiConfig.baseUrl}/feed/${Uri.encodeComponent(city)}/?token=${ApiConfig.token}',
    );

    final http.Response response;

    try {
      response = await http.get(url).timeout(
        const Duration(seconds: 20),
      );
    } on TimeoutException {
      throw Exception('Koneksi terlalu lama. Silakan coba lagi.');
    } catch (e) {
      throw Exception('Gagal menghubungi WAQI. Periksa koneksi internet.');
    }

    if (response.statusCode != 200) {
      throw Exception('Server mengalami masalah: ${response.statusCode}');
    }

    final result = jsonDecode(response.body);

    if (result['status'] == 'ok') {
      return AirQualityModel.fromJson(result['data']);
    }

    if (result['data'] == 'Unknown station') {
      throw Exception(
        'Belum ada stasiun pemantau WAQI untuk kota "$city".',
      );
    }

    throw Exception(
      result['data']?.toString() ?? 'Data kualitas udara tidak ditemukan.',
    );
  }
}