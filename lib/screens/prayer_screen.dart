import 'package:flutter/material.dart';
import '../models/prayer_model.dart';      // ← import model
import '../services/prayer_service.dart';  // ← import service
import '../theme/app_theme.dart';

class PrayerScreen extends StatefulWidget {
  const PrayerScreen({super.key});

  @override
  State<PrayerScreen> createState() => _PrayerScreenState();
}

class _PrayerScreenState extends State<PrayerScreen> {
  // State screen hanya menyimpan hasil dari Service
  List<PrayerModel> _prayers = [];
  bool _isLoading = true;
  bool _hasError  = false;
  int  _nextIdx   = 0;

  // Ganti angka ini sesuai kota kamu
  // Cek daftar ID: https://equran.id/apidev/shalat
  static const int    _cityId   = 1301;
  static const String _cityName = 'Jakarta';

  @override
  void initState() {
    super.initState();
    _loadPrayerTimes(); // panggil saat layar pertama dibuka
  }

  // ============================================================
  // Screen hanya MEMANGGIL service, tidak tahu detail HTTP-nya.
  // Ini yang dimaksud separation of concerns:
  // - Service  : tahu CARA ambil data
  // - Screen   : tahu CARA tampilkan data
  // ============================================================
  Future<void> _loadPrayerTimes() async {
    setState(() {
      _isLoading = true;
      _hasError  = false;
    });

    try {
      // Panggil Service — screen tidak perlu tahu ada http.get di dalam sini
      final prayers = await PrayerService.fetchPrayerTimes(cityId: _cityId);

      setState(() {
        _prayers   = prayers;
        _isLoading = false;
        _nextIdx   = _findNextPrayer(prayers);
      });

    } catch (e) {
      // Jika Service lempar exception → gunakan fallback dari Service
      final fallback = PrayerService.getFallbackData();

      setState(() {
        _prayers   = fallback;
        _isLoading = false;
        _hasError  = true;
        _nextIdx   = _findNextPrayer(fallback);
      });
    }
  }

  // Logika mencari index shalat berikutnya
  // Tetap di screen karena ini logika tampilan (bukan data)
  int _findNextPrayer(List<PrayerModel> list) {
    final now    = DateTime.now();
    final nowMin = now.hour * 60 + now.minute;

    for (int i = 0; i < list.length; i++) {
      final parts = list[i].time.split(':');
      if (parts.length < 2) continue;
      final pMin = (int.tryParse(parts[0]) ?? 0) * 60
                 + (int.tryParse(parts[1]) ?? 0);
      if (pMin > nowMin) return i;
    }
    return 0; // Semua sudah lewat → besok Subuh
  }

  String _etaText(String time) {
    final parts = time.split(':');
    if (parts.length < 2) return '';
    final now    = DateTime.now();
    final nowMin = now.hour * 60 + now.minute;
    final pMin   = (int.tryParse(parts[0]) ?? 0) * 60
                 + (int.tryParse(parts[1]) ?? 0);
    final diff   = pMin - nowMin;
    if (diff <= 0)  return 'Waktunya sekarang';
    if (diff >= 60) return '${diff ~/ 60} jam ${diff % 60} menit lagi';
    return '$diff menit lagi';
  }

  String get _dateFormatted {
    const days   = ['Senin','Selasa','Rabu','Kamis','Jumat','Sabtu','Minggu'];
    const months = ['Januari','Februari','Maret','April','Mei','Juni',
                    'Juli','Agustus','September','Oktober','November','Desember'];
    final n = DateTime.now();
    return '${days[n.weekday - 1]}, ${n.day} ${months[n.month - 1]} ${n.year}';
  }

  // ============================================================
  // build() hanya mengurus tampilan.
  // Tidak ada satu pun baris kode HTTP atau JSON di sini.
  // ============================================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            pinned: true,
            backgroundColor: AppColors.background,
            title: const Text(
              'Self Reminder',
              style: TextStyle(
                fontSize: 19, fontWeight: FontWeight.w800,
                color: AppColors.textPrimary, letterSpacing: -0.3,
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: GestureDetector(
                  onTap: _loadPrayerTimes, // refresh manual
                  child: Container(
                    width: 38, height: 38,
                    decoration: const BoxDecoration(
                      color: AppColors.surfaceMid,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.refresh_rounded,
                      size: 18,
                      color: AppColors.accentLight,
                    ),
                  ),
                ),
              ),
            ],
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(22, 8, 22, 120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  const Text('JADWAL IBADAH', style: AppTextStyles.label),
                  const SizedBox(height: 6),
                  const Text(
                    'Jadwal\nShalat',
                    style: TextStyle(
                      fontSize: 32, fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                      height: 1.1, letterSpacing: -1.0,
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Lokasi & tanggal
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Row(children: [
                        Icon(Icons.location_on_outlined, size: 13, color: AppColors.textSecondary),
                        SizedBox(width: 4),
                        Text(
                          _cityName,
                          style: TextStyle(
                            fontSize: 11, fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ]),
                      Text(_dateFormatted, style: AppTextStyles.caption),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Banner error
                  if (_hasError)
                    Container(
                      margin: const EdgeInsets.only(bottom: 14),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF8F0),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0x66E8C87A)),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.wifi_off_rounded, size: 14, color: Color(0xFFB8864E)),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Tidak ada koneksi. Menampilkan data estimasi.',
                              style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                            ),
                          ),
                        ],
                      ),
                    ),

                  // Hero card & list — gunakan model dari Service
                  _isLoading ? _buildHeroSkeleton() : _buildHeroCard(),
                  const SizedBox(height: 14),
                  _isLoading ? _buildListSkeleton() : _buildPrayerList(),
                  const SizedBox(height: 20),
                  _buildQiblaCard(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroCard() {
    if (_prayers.isEmpty) return const SizedBox();
    final next = _prayers[_nextIdx]; // ← PrayerModel dari service

    return Container(
      width: double.infinity,
      height: 170,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF3A3A38), Color(0xFF1C1C1A)],
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [
          BoxShadow(color: Color(0x331C1C1A), blurRadius: 24, offset: Offset(0, 10)),
        ],
      ),
      child: Stack(
        children: [
          Positioned(top: -30, right: -30,
            child: Container(width: 130, height: 130,
              decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0x08FFFFFF)))),
          Positioned(top: 10, right: -10,
            child: Container(width: 80, height: 80,
              decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0x0AFFFFFF)))),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0x1FFFFFFF),
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: const Text(
                            'SHALAT BERIKUTNYA',
                            style: TextStyle(
                              fontSize: 7.5, letterSpacing: 1.2,
                              color: Color(0xB3FFFFFF), fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        // Akses data dari PrayerModel
                        Text(
                          next.id, // ← dari PrayerModel
                          style: const TextStyle(
                            fontSize: 38, fontWeight: FontWeight.w800,
                            color: Colors.white, letterSpacing: -1.0,
                          ),
                        ),
                        Text(
                          _etaText(next.time), // ← dari PrayerModel
                          style: const TextStyle(fontSize: 11, color: Color(0x80FFFFFF)),
                        ),
                      ],
                    ),
                    Text(
                      next.time, // ← dari PrayerModel
                      style: const TextStyle(
                        fontSize: 34, fontWeight: FontWeight.w300,
                        color: Color(0xE6FFFFFF), letterSpacing: -1.0,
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

  Widget _buildHeroSkeleton() => Container(
    height: 170,
    decoration: BoxDecoration(
      color: AppColors.surfaceDark,
      borderRadius: BorderRadius.circular(22),
    ),
    child: const Center(
      child: SizedBox(
        width: 24, height: 24,
        child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.accentLight),
      ),
    ),
  );

  Widget _buildPrayerList() => Column(
    // Iterasi list PrayerModel yang datang dari Service
    children: List.generate(_prayers.length, (i) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: _PrayerRow(
        prayer: _prayers[i], // ← PrayerModel
        isNext: i == _nextIdx,
      ),
    )),
  );

  Widget _buildListSkeleton() => Column(
    children: List.generate(5, (_) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        height: 72,
        decoration: BoxDecoration(
          color: AppColors.surfaceMid,
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    )),
  );

  Widget _buildQiblaCard() => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: const Color(0x80E8E7E4), width: 1),
    ),
    child: const Row(
      children: [
        SizedBox(
          width: 44, height: 44,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.surfaceMid,
              borderRadius: BorderRadius.all(Radius.circular(12)),
            ),
            child: Icon(Icons.explore_outlined, color: AppColors.accentLight, size: 22),
          ),
        ),
        SizedBox(width: 14),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('ARAH KIBLAT',
              style: TextStyle(fontSize: 8, letterSpacing: 1.2,
                fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
            SizedBox(height: 4),
            Text('295.14° dari Utara',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
            Text('Akurasi dalam radius 5°',
              style: TextStyle(fontSize: 10, color: AppColors.textSecondary)),
          ],
        ),
      ],
    ),
  );
}

// Widget row tiap waktu shalat — terima PrayerModel, bukan raw String
class _PrayerRow extends StatelessWidget {
  final PrayerModel prayer; // ← pakai Model, bukan primitive
  final bool isNext;

  const _PrayerRow({required this.prayer, required this.isNext});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: isNext ? AppColors.accent : AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: isNext
            ? null
            : Border.all(color: const Color(0x80E8E7E4), width: 1),
        boxShadow: isNext
            ? const [BoxShadow(color: Color(0x263D3D3A), blurRadius: 16, offset: Offset(0, 6))]
            : const [BoxShadow(color: Color(0x081C1C1A), blurRadius: 8)],
      ),
      child: Row(
        children: [
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(
              color: isNext ? const Color(0x1FFFFFFF) : AppColors.surfaceMid,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              prayer.icon, // ← dari PrayerModel
              size: 19,
              color: isNext ? Colors.white : AppColors.accentLight,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  prayer.id, // ← dari PrayerModel
                  style: TextStyle(
                    fontSize: 15, fontWeight: FontWeight.w700,
                    color: isNext ? Colors.white : AppColors.textPrimary,
                  ),
                ),
                Text(
                  isNext ? 'Waktu berikutnya' : prayer.en, // ← dari PrayerModel
                  style: TextStyle(
                    fontSize: 10,
                    color: isNext ? const Color(0x8CFFFFFF) : AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Text(
            prayer.time, // ← dari PrayerModel
            style: TextStyle(
              fontSize: 20,
              fontWeight: isNext ? FontWeight.w700 : FontWeight.w300,
              color: isNext ? Colors.white : AppColors.textPrimary,
              letterSpacing: -0.5,
            ),
          ),
        ],
      ),
    );
  }
}