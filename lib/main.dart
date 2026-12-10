
import 'package:flutter/material.dart';

import 'models/air_quality_model.dart';
import 'services/waqi_service.dart';

void main() {
  runApp(const AirCheckApp());
}

class AirCheckApp extends StatelessWidget {
  const AirCheckApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'AirCheck',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF16A085),
        ),
        scaffoldBackgroundColor: const Color(0xFFF5F7FA),
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final WaqiService _service = WaqiService();
  final TextEditingController _controller = TextEditingController();

  String city = '';
  Future<AirQualityModel>? airQualityFuture;

  // Mencari kualitas udara berdasarkan nama kota
  void searchCity() {
    final input = _controller.text.trim();

    if (input.isEmpty) return;

    FocusScope.of(context).unfocus();

    setState(() {
      city = input;
      airQualityFuture = _service.getAirQuality(city);
    });
  }

  // Membersihkan controller ketika halaman ditutup
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Row(
          children: [
            Icon(
              Icons.air,
              color: Color(0xFF16A085),
            ),
            SizedBox(width: 8),
            Text(
              'AirCheck',
              style: TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),

      body: Column(
        children: [
          // HEADER DAN SEARCH
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Pantau Kualitas Udara',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  'Cari kualitas udara berdasarkan kota.',
                  style: TextStyle(
                    color: Colors.grey,
                  ),
                ),

                const SizedBox(height: 20),

                TextField(
                  controller: _controller,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => searchCity(),
                  decoration: InputDecoration(
                    hintText: 'Masukkan nama kota...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: IconButton(
                      onPressed: searchCity,
                      icon: const Icon(Icons.arrow_forward),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // AREA HASIL PENCARIAN
          Expanded(
            child: airQualityFuture == null
                ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.location_city,
                      size: 64,
                      color: Color(0xFF16A085),
                    ),
                    SizedBox(height: 16),
                    Text(
                      'Selamat datang di AirCheck!',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Masukkan nama kota untuk melihat informasi kualitas udara.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
            )
                : FutureBuilder<AirQualityModel>(
              future: airQualityFuture,
              builder: (context, snapshot) {
                // LOADING
                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 16),
                        Text(
                          'Mengambil data kualitas udara...',
                        ),
                      ],
                    ),
                  );
                }

                // ERROR
                if (snapshot.hasError) {
                  return buildError(
                    snapshot.error.toString(),
                  );
                }

                // SUCCESS
                if (snapshot.hasData) {
                  return buildDashboard(snapshot.data!);
                }

                return const Center(
                  child: Text('Tidak ada data tersedia.'),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // TAMPILAN ERROR
  Widget buildError(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.cloud_off,
              size: 64,
              color: Colors.redAccent,
            ),

            const SizedBox(height: 16),

            const Text(
              'Gagal Mengambil Data',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              message,
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: () {
                setState(() {
                  airQualityFuture = _service.getAirQuality(city);
                });
              },
              child: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }

  // TAMPILAN DASHBOARD
  Widget buildDashboard(AirQualityModel data) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // NAMA KOTA
          Row(
            children: [
              const Icon(
                Icons.location_on,
                color: Color(0xFF16A085),
              ),

              const SizedBox(width: 8),

              Expanded(
                child: Text(
                  data.city,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // AQI CARD
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  Color(0xFF16A085),
                  Color(0xFF2ECC71),
                ],
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              children: [
                const Text(
                  'Indeks Kualitas Udara (AQI)',
                  style: TextStyle(
                    color: Colors.white,
                  ),
                ),

                const SizedBox(height: 16),

                Text(
                  '${data.aqi}',
                  style: const TextStyle(
                    fontSize: 64,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),

                Text(
                  data.category.toUpperCase(),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),

                const SizedBox(height: 12),

                Text(
                  'Polutan dominan: ${data.dominantPollutant.toUpperCase()}',
                  style: const TextStyle(
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // INFORMASI POLUTAN
          const Text(
            'Informasi Polutan',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 16),

          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.5,
            children: [
              pollutantCard('PM2.5', data.pm25),
              pollutantCard('PM10', data.pm10),
              pollutantCard('CO', data.co),
              pollutantCard('NO₂', data.no2),
              pollutantCard('SO₂', data.so2),
              pollutantCard('O₃', data.o3),
            ],
          ),

          const SizedBox(height: 24),

          // REKOMENDASI KESEHATAN
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFFE8F5E9),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(
                      Icons.health_and_safety,
                      color: Color(0xFF16A085),
                    ),

                    SizedBox(width: 8),

                    Text(
                      'Rekomendasi Kesehatan',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                Text(data.healthRecommendation),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // WAKTU PEMBARUAN
          Text(
            'Pembaruan data: ${data.updateTime}',
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 12,
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'Sumber data: World Air Quality Index (WAQI)',
            style: TextStyle(
              color: Colors.grey,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  // KARTU INFORMASI POLUTAN
  Widget pollutantCard(String name, double? value) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            name,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            value != null ? value.toString() : 'Tidak tersedia',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),

          if (value != null)
            const Text(
              'Nilai indeks (IAQI)',
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey,
              ),
            ),
        ],
      ),
    );
  }
}
