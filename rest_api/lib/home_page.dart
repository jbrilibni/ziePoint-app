import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'core/app_colors.dart';
import 'core/app_theme.dart';
import 'service/api_service.dart';
import 'form_page.dart';
import 'jenis_catatan_page.dart';
import 'login_page.dart';
import 'input_catatan_page.dart';

class HomePage extends StatefulWidget {
  final String namaUser;
  final String role;
  final int idGuru;

  const HomePage({
    super.key,
    required this.namaUser,
    required this.role,
    required this.idGuru,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List _siswa = [];
  bool _isLoading = true;
  final _searchCtrl = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    getData();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> getData() async {
    setState(() => _isLoading = true);
    try {
      final data = await ApiService.getSiswa();
      if (mounted) setState(() { _siswa = data; _isLoading = false; });
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void deleteData(int id) async {
    final confirmed = await _showConfirmDelete();
    if (!confirmed) return;
    await ApiService.deleteSiswa(id);
    getData();
  }

  Future<bool> _showConfirmDelete() async {
    return await showDialog<bool>(
          context: context,
          builder: (_) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: Text('Hapus Siswa?', style: AppTextStyles.heading3),
            content: Text(
              'Data siswa ini akan dihapus secara permanen.',
              style: AppTextStyles.body,
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text('Batal',
                    style: GoogleFonts.plusJakartaSans(
                        color: AppColors.textSecondary)),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.violationDark,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: () => Navigator.pop(context, true),
                child: Text('Hapus',
                    style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.w700)),
              ),
            ],
          ),
        ) ??
        false;
  }

  void _logout() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  List get _filteredSiswa {
    if (_searchQuery.isEmpty) return _siswa;
    return _siswa.where((s) {
      final nama = (s['nama'] ?? '').toString().toLowerCase();
      final nis = (s['nis'] ?? '').toString().toLowerCase();
      final q = _searchQuery.toLowerCase();
      return nama.contains(q) || nis.contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgBase,
      body: CustomScrollView(
        slivers: [
          // ── App Bar ─────────────────────────────────────
          SliverAppBar(
            expandedHeight: 110,
            pinned: true,
            backgroundColor: AppColors.primary,
            surfaceTintColor: Colors.transparent,
            automaticallyImplyLeading: false,
            actions: [
              IconButton(
                icon: const Icon(Icons.menu_book_rounded, color: Colors.white),
                tooltip: 'Buku Saku',
                onPressed: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const JenisCatatanPage())),
              ),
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
                    padding: const EdgeInsets.fromLTRB(20, 12, 80, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 38, height: 38,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white.withOpacity(0.2),
                              ),
                              child: const Icon(
                                Icons.school_rounded,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Halo, ${widget.namaUser}! 👋',
                                    style: GoogleFonts.plusJakartaSans(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  Text(
                                    'Dashboard Guru',
                                    style: GoogleFonts.plusJakartaSans(
                                      color: Colors.white70,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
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

                // ── Stats Summary Row ──────────────────────────
                _StatsSummaryRow(totalSiswa: _siswa.length),
                const SizedBox(height: 20),

                // ── Search Bar ─────────────────────────────────
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Data Siswa', style: AppTextStyles.heading3),
                      const SizedBox(height: 12),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: AppShadows.subtle,
                        ),
                        child: TextField(
                          controller: _searchCtrl,
                          onChanged: (v) => setState(() => _searchQuery = v),
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 14,
                            color: AppColors.textPrimary,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Cari nama atau NIS siswa...',
                            hintStyle: GoogleFonts.plusJakartaSans(
                              color: AppColors.textHint,
                              fontSize: 14,
                            ),
                            prefixIcon: const Icon(
                              Icons.search_rounded,
                              color: AppColors.primary,
                            ),
                            suffixIcon: _searchQuery.isNotEmpty
                                ? IconButton(
                                    icon: const Icon(Icons.clear_rounded,
                                        color: AppColors.textSecondary),
                                    onPressed: () {
                                      _searchCtrl.clear();
                                      setState(() => _searchQuery = '');
                                    },
                                  )
                                : null,
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 14,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),

          // ── Siswa List ───────────────────────────────────────
          _isLoading
              ? const SliverFillRemaining(
                  child: Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  ),
                )
              : _filteredSiswa.isEmpty
                  ? SliverFillRemaining(
                      child: _EmptyState(
                        isSearch: _searchQuery.isNotEmpty,
                      ),
                    )
                  : SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                      sliver: SliverList.separated(
                        itemCount: _filteredSiswa.length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final s = _filteredSiswa[index];
                          return _SiswaCard(
                            siswa: s,
                            index: index,
                            onEdit: () async {
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => FormPage(data: s),
                                ),
                              );
                              getData();
                            },
                            onDelete: () => deleteData(s['id']),
                            onAddCatatan: () async {
                              final res = await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => InputCatatanPage(
                                    siswa: s,
                                    idGuru: widget.idGuru,
                                  ),
                                ),
                              );
                              if (res == true) getData();
                            },
                          );
                        },
                      ),
                    ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => FormPage()),
          );
          getData();
        },
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 4,
        icon: const Icon(Icons.person_add_rounded),
        label: Text(
          'Tambah Siswa',
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}

// ── Stats Summary Row ──────────────────────────────────────────
class _StatsSummaryRow extends StatelessWidget {
  final int totalSiswa;
  const _StatsSummaryRow({required this.totalSiswa});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          _StatCard(
            label: 'Total Siswa',
            value: '$totalSiswa',
            icon: Icons.people_rounded,
            color: AppColors.primary,
            bg: AppColors.primaryLight,
          ),
          const SizedBox(width: 12),
          _StatCard(
            label: 'Pelanggaran',
            value: '—',
            icon: Icons.warning_amber_rounded,
            color: AppColors.violationDark,
            bg: AppColors.violationBg,
          ),
          const SizedBox(width: 12),
          _StatCard(
            label: 'Prestasi',
            value: '—',
            icon: Icons.star_rounded,
            color: AppColors.achievementDark,
            bg: AppColors.achievementBg,
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final Color bg;
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    required this.bg,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: AppShadows.subtle,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 16),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            Text(label, style: AppTextStyles.caption),
          ],
        ),
      ),
    );
  }
}

// ── Siswa Card ─────────────────────────────────────────────────
class _SiswaCard extends StatelessWidget {
  final Map siswa;
  final int index;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onAddCatatan;

  const _SiswaCard({
    required this.siswa,
    required this.index,
    required this.onEdit,
    required this.onDelete,
    required this.onAddCatatan,
  });

  // Warna avatar berdasarkan index
  Color get _avatarColor {
    final colors = [
      AppColors.primary, AppColors.purple, AppColors.blue,
      AppColors.amber, const Color(0xFFEC4899),
    ];
    return colors[index % colors.length];
  }

  String get _initials {
    final nama = (siswa['nama'] ?? '') as String;
    final parts = nama.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return nama.isEmpty ? '?' : nama[0].toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppShadows.subtle,
      ),
      child: Row(
        children: [
          // Avatar with initials
          Container(
            width: 46, height: 46,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _avatarColor.withOpacity(0.15),
            ),
            alignment: Alignment.center,
            child: Text(
              _initials,
              style: GoogleFonts.plusJakartaSans(
                color: _avatarColor,
                fontWeight: FontWeight.w800,
                fontSize: 16,
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  siswa['nama'] ?? '-',
                  style: AppTextStyles.bodyBold,
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    _InfoChip(
                      label: siswa['kelas'] ?? '-',
                      icon: Icons.class_outlined,
                    ),
                    const SizedBox(width: 6),
                    _InfoChip(
                      label: siswa['nis'] ?? '-',
                      icon: Icons.badge_outlined,
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.primaryLight,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        'Poin: ${siswa['total_poin'] ?? 0}',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primaryDark,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Actions
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _ActionButton(
                icon: Icons.add_comment_rounded,
                color: AppColors.primary,
                bg: AppColors.primaryLight,
                onTap: onAddCatatan,
              ),
              const SizedBox(width: 6),
              _ActionButton(
                icon: Icons.edit_outlined,
                color: AppColors.amber,
                bg: AppColors.amberBg,
                onTap: onEdit,
              ),
              const SizedBox(width: 6),
              _ActionButton(
                icon: Icons.delete_outline_rounded,
                color: AppColors.violationDark,
                bg: AppColors.violationBg,
                onTap: onDelete,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final String label;
  final IconData icon;
  const _InfoChip({required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 11, color: AppColors.textSecondary),
        const SizedBox(width: 3),
        Text(label, style: AppTextStyles.caption),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final Color bg;
  final VoidCallback onTap;
  const _ActionButton({
    required this.icon,
    required this.color,
    required this.bg,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 34, height: 34,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: color, size: 17),
      ),
    );
  }
}

// ── Empty State ────────────────────────────────────────────────
class _EmptyState extends StatelessWidget {
  final bool isSearch;
  const _EmptyState({required this.isSearch});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            isSearch ? Icons.search_off_rounded : Icons.people_outline_rounded,
            size: 64,
            color: AppColors.textHint,
          ),
          const SizedBox(height: 12),
          Text(
            isSearch ? 'Siswa tidak ditemukan' : 'Belum ada data siswa',
            style: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
          ),
          if (!isSearch) ...[
            const SizedBox(height: 8),
            Text(
              'Tap tombol + untuk menambah siswa',
              style: AppTextStyles.caption,
            ),
          ],
        ],
      ),
    );
  }
}
