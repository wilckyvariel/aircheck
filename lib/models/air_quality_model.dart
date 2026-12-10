class AirQualityModel {
  final int aqi;
  final String city;
  final String dominantPollutant;
  final String updateTime;

  final double? pm25;
  final double? pm10;
  final double? co;
  final double? no2;
  final double? so2;
  final double? o3;

  AirQualityModel({
    required this.aqi,
    required this.city,
    required this.dominantPollutant,
    required this.updateTime,
    this.pm25,
    this.pm10,
    this.co,
    this.no2,
    this.so2,
    this.o3,
  });

  factory AirQualityModel.fromJson(Map<String, dynamic> json) {
    final iaqi = json['iaqi'] ?? {};

    double? getValue(String key) {
      final value = iaqi[key]?['v'];

      if (value == null) return null;

      return double.tryParse(value.toString());
    }

    return AirQualityModel(
      aqi: int.tryParse(json['aqi'].toString()) ?? 0,
      city: json['city']?['name'] ?? 'Tidak diketahui',
      dominantPollutant: json['dominentpol'] ?? '-',
      updateTime: json['time']?['s'] ?? '-',

      pm25: getValue('pm25'),
      pm10: getValue('pm10'),
      co: getValue('co'),
      no2: getValue('no2'),
      so2: getValue('so2'),
      o3: getValue('o3'),
    );
  }

  String get category {
    if (aqi <= 50) return 'Baik';
    if (aqi <= 100) return 'Sedang';
    if (aqi <= 150) return 'Tidak Sehat untuk Kelompok Sensitif';
    if (aqi <= 200) return 'Tidak Sehat';
    if (aqi <= 300) return 'Sangat Tidak Sehat';
    return 'Berbahaya';
  }

  String get healthRecommendation {
    if (aqi <= 50) {
      return 'Kualitas udara baik. Aktivitas luar ruangan umumnya dapat dilakukan.';
    } else if (aqi <= 100) {
      return 'Kualitas udara cukup baik. Kelompok sensitif sebaiknya memperhatikan kondisi tubuh.';
    } else if (aqi <= 150) {
      return 'Kelompok sensitif disarankan mengurangi aktivitas berat di luar ruangan.';
    } else if (aqi <= 200) {
      return 'Batasi aktivitas luar ruangan dan pertimbangkan menggunakan masker yang sesuai.';
    } else if (aqi <= 300) {
      return 'Hindari aktivitas luar ruangan jika memungkinkan.';
    } else {
      return 'Hindari aktivitas di luar ruangan dan ikuti informasi kesehatan setempat.';
    }
  }
}