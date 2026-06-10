import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'core/app_colors.dart';
import 'core/app_theme.dart';
import 'jenis_catatan_page.dart';
import 'login_page.dart';
import 'service/api_service.dart';
import 'model/catatan_model.dart';

class SiswaHomePage extends StatefulWidget {
  final String namaUser;
  final int idSiswa;

  const SiswaHomePage({
    super.key,
    required this.namaUser,
    required this.idSiswa,
  });

  @override
  State<SiswaHomePage> createState() => _SiswaHomePageState();
}

class _SiswaHomePageState extends State<SiswaHomePage>
    with SingleTickerProviderStateMixin {
  late AnimationController _animCtrl;
  late Animation<double> _fadeAnim;

  List<CatatanModel> _riwayat = [];
  bool _isLoading = true;
  int _totalPoin = 0; // Mulai dari 0
  final String _nis = 'Siswa'; // default placeholder

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
    _animCtrl.forward();
    _fetchData();
  }

  Future<void> _fetchData() async {
    try {
      final catatan = await ApiService.getCatatanSiswa(widget.idSiswa);
      int poin = 0;
      for (var c in catatan) {
        poin += c.poin;
      }
      if (mounted) {
        setState(() {
          _riwayat = catatan;
          _totalPoin = poin;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    super.dispose();
  }

  void _logout() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  void _showQrCode() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _QrBottomSheet(
        namaUser: widget.namaUser,
        nis: _nis,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgBase,
      body: FadeTransition(
        opacity: _fadeAnim,
        child: CustomScrollView(
          slivers: [
            // ── Collapsible App Bar ──────────────────────────
            SliverAppBar(
              expandedHeight: 100,
              pinned: true,
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              surfaceTintColor: Colors.transparent,
              automaticallyImplyLeading: false,
              actions: [
                IconButton(
                  icon: const Icon(Icons.logout_rounded, color: Colors.white),
                  tooltip: 'Logout',
                  onPressed: _logout,
                ),
              ],
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [AppColors.primary, AppColors.primaryDark],
                    ),
                  ),
                  child: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // Avatar
                          Container(
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white.withOpacity(0.2),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.4),
                                width: 2,
                              ),
                            ),
                            child: const Icon(
                              Icons.person_rounded,
                              color: Colors.white,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Halo, ${widget.namaUser}! 👋',
                                  style: GoogleFonts.plusJakartaSans(
                                    color: Colors.white,
                                    fontSize: 17,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Text(
                                  'Selamat datang di Sis Info Sekolah',
                                  style: GoogleFonts.plusJakartaSans(
                                    color: Colors.white.withOpacity(0.75),
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),

            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),

                  // ── Digital Point Card ───────────────────────
                  _DigitalPointCard(
                    totalPoin: _totalPoin,
                    namaUser: widget.namaUser,
                    nis: widget.idSiswa.toString(),
                  ),
                  const SizedBox(height: 20),

                  // ── Quick Actions ────────────────────────────
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Text('Menu Cepat', style: AppTextStyles.heading3),
                  ),
                  const SizedBox(height: 12),
                  _QuickActionsGrid(onQrTap: _showQrCode),
                  const SizedBox(height: 24),

                  // ── Riwayat Terbaru ──────────────────────────
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Riwayat Terbaru', style: AppTextStyles.heading3),
                        TextButton(
                          onPressed: _fetchData,
                          child: Text(
                            'Refresh',
                            style: GoogleFonts.plusJakartaSans(
                              color: AppColors.primary,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  _isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : _riwayat.isEmpty
                          ? Center(
                              child: Padding(
                                padding: const EdgeInsets.all(20),
                                child: Text('Belum ada riwayat catatan.',
                                    style: AppTextStyles.caption),
                              ),
                            )
                          : _MiniTimeline(items: _riwayat.take(5).toList()),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showQrCode,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 4,
        icon: const Icon(Icons.qr_code_rounded),
        label: Text(
          'QR Saya',
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════
// Digital Point Card Widget
// ══════════════════════════════════════════
class _DigitalPointCard extends StatelessWidget {
  final int totalPoin;
  final String namaUser;
  final String nis;

  const _DigitalPointCard({
    required this.totalPoin,
    required this.namaUser,
    required this.nis,
  });

  _PointStatus get _status {
    if (totalPoin >= 50) return _PointStatus.safe;
    if (totalPoin >= 0) return _PointStatus.warning;
    return _PointStatus.critical;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF0D9488),
              Color(0xFF0F766E),
              Color(0xFF134E4A),
            ],
          ),
          boxShadow: AppShadows.card,
        ),
        child: Stack(
          children: [
            // Decorative circles
            Positioned(
              top: -24, right: -24,
              child: Container(
                width: 130, height: 130,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.06),
                ),
              ),
            ),
            Positioned(
              bottom: -28, left: 50,
              child: Container(
                width: 90, height: 90,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.05),
                ),
              ),
            ),
            // Content
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Label + Status Badge row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Total Poin Anda',
                        style: GoogleFonts.plusJakartaSans(
                          color: Colors.white70,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 0.3,
                        ),
                      ),
                      _StatusBadge(status: _status),
                    ],
                  ),
                  const SizedBox(height: 6),

                  // Hero Poin Number (animating counter)
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: totalPoin.toDouble()),
                    duration: const Duration(milliseconds: 1200),
                    curve: Curves.easeOut,
                    builder: (_, value, __) => Text(
                      value.toInt().toString(),
                      style: AppTextStyles.heroNumber,
                    ),
                  ),
                  Text(
                    'Poin saat ini (Mulai dari 0)',
                    style: GoogleFonts.plusJakartaSans(
                      color: Colors.white54,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Progress Bar
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: (totalPoin.clamp(0, 100)) / 100),
                      duration: const Duration(milliseconds: 1400),
                      curve: Curves.easeOut,
                      builder: (_, value, __) => LinearProgressIndicator(
                        value: value,
                        minHeight: 7,
                        backgroundColor: Colors.white.withOpacity(0.18),
                        valueColor: AlwaysStoppedAnimation<Color>(
                          _status == _PointStatus.safe
                              ? const Color(0xFF86EFAC)
                              : _status == _PointStatus.warning
                                  ? const Color(0xFFFBBF24)
                                  : const Color(0xFFFCA5A5),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Bottom: nama + NIS chips
                  Row(
                    children: [
                      _glassChip(namaUser, Icons.person_rounded),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _glassChip(String label, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.18)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white70, size: 12),
          const SizedBox(width: 4),
          Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

enum _PointStatus { safe, warning, critical }

class _StatusBadge extends StatelessWidget {
  final _PointStatus status;
  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final (label, bg) = switch (status) {
      _PointStatus.safe => ('✅  Aman', const Color(0xFF16A34A)),
      _PointStatus.warning => ('⚠️  Waspada', const Color(0xFFD97706)),
      _PointStatus.critical => ('🔴  Kritis', const Color(0xFFDC2626)),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: GoogleFonts.plusJakartaSans(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════
// Quick Actions Grid
// ══════════════════════════════════════════
class _QuickActionsGrid extends StatelessWidget {
  final VoidCallback onQrTap;
  const _QuickActionsGrid({required this.onQrTap});

  @override
  Widget build(BuildContext context) {
    final actions = [
      (
        icon: Icons.menu_book_rounded,
        label: 'Buku\nSaku',
        color: AppColors.purple,
        bg: AppColors.purpleBg,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const JenisCatatanPage()),
        ),
      ),
      (
        icon: Icons.history_rounded,
        label: 'Riwayat\nCatatan',
        color: AppColors.primary,
        bg: AppColors.primaryLight,
        onTap: () {},
      ),
      (
        icon: Icons.qr_code_rounded,
        label: 'QR\nCode',
        color: AppColors.amber,
        bg: AppColors.amberBg,
        onTap: onQrTap,
      ),
      (
        icon: Icons.info_outline_rounded,
        label: 'Info\nSekolah',
        color: AppColors.blue,
        bg: AppColors.blueBg,
        onTap: () {},
      ),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: actions.map((a) {
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.only(right: 10),
              child: GestureDetector(
                onTap: a.onTap,
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: AppShadows.subtle,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 44, height: 44,
                        decoration: BoxDecoration(
                          color: a.bg,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(a.icon, color: a.color, size: 22),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        a.label,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

// ══════════════════════════════════════════
// Mini Timeline (Riwayat Terbaru)
// ══════════════════════════════════════════
class _MiniTimeline extends StatelessWidget {
  final List<CatatanModel> items;

  const _MiniTimeline({required this.items});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: List.generate(items.length, (i) {
          final item = items[i];
          final isLast = i == items.length - 1;
          final isPelanggaran = item.tipe == 'pelanggaran';
          
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Timeline dot & line
              SizedBox(
                width: 28,
                child: Column(
                  children: [
                    Container(
                      width: 12, height: 12,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isPelanggaran
                            ? AppColors.violationDark
                            : AppColors.achievementDark,
                        border: Border.all(
                          color: isPelanggaran
                              ? AppColors.violation
                              : AppColors.achievement,
                          width: 2.5,
                        ),
                      ),
                    ),
                    if (!isLast)
                      Container(
                        width: 2,
                        height: 72,
                        color: AppColors.border,
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: AppShadows.subtle,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "${item.tanggal.day}/${item.tanggal.month}/${item.tanggal.year}", 
                              style: AppTextStyles.caption
                            ),
                            _PoinChip(
                              poin: item.poin,
                              isPelanggaran: isPelanggaran,
                            ),
                          ],
                        ),
                        const SizedBox(height: 5),
                        Text(item.judulJenis, style: AppTextStyles.bodyBold.copyWith(fontSize: 13)),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(Icons.person_pin_circle_outlined,
                                size: 12, color: AppColors.textSecondary),
                            const SizedBox(width: 3),
                            Text(item.namaGuru, style: AppTextStyles.caption),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}

class _PoinChip extends StatelessWidget {
  final int poin;
  final bool isPelanggaran;
  const _PoinChip({required this.poin, required this.isPelanggaran});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: isPelanggaran ? AppColors.violationBg : AppColors.achievementBg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        isPelanggaran ? '$poin poin' : '+$poin poin',
        style: GoogleFonts.plusJakartaSans(
          color: isPelanggaran ? AppColors.violationDark : AppColors.achievementDark,
          fontSize: 10,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}


// ══════════════════════════════════════════
// QR Code Bottom Sheet
// ══════════════════════════════════════════
class _QrBottomSheet extends StatelessWidget {
  final String namaUser;
  final String nis;
  const _QrBottomSheet({required this.namaUser, required this.nis});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
      ),
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle bar
          Container(
            width: 40, height: 4,
            margin: const EdgeInsets.only(bottom: 20),
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          Text('QR Code Pelajar', style: AppTextStyles.heading2),
          const SizedBox(height: 4),
          Text(
            'Tunjukkan ke Guru untuk scan cepat',
            style: AppTextStyles.body,
          ),
          const SizedBox(height: 24),

          // QR Code
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.bgBase,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.border),
            ),
            child: QrImageView(
              data: 'SISWA:$nis',
              version: QrVersions.auto,
              size: 200,
              eyeStyle: const QrEyeStyle(
                eyeShape: QrEyeShape.square,
                color: AppColors.primaryDark,
              ),
              dataModuleStyle: const QrDataModuleStyle(
                dataModuleShape: QrDataModuleShape.circle,
                color: AppColors.primaryDeep,
              ),
            ),
          ),
          const SizedBox(height: 20),

          // User info
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.person_rounded,
                    color: AppColors.primary, size: 18),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      namaUser,
                      style: GoogleFonts.plusJakartaSans(
                        color: AppColors.primaryDark,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      'NIS: $nis',
                      style: GoogleFonts.plusJakartaSans(
                        color: AppColors.primary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
