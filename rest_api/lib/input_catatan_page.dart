import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'core/app_colors.dart';
import 'core/app_theme.dart';
import 'service/api_service.dart';
import 'model/jenis_catatan_model.dart';

class InputCatatanPage extends StatefulWidget {
  final Map siswa;
  final int idGuru;

  const InputCatatanPage({
    super.key,
    required this.siswa,
    required this.idGuru,
  });

  @override
  State<InputCatatanPage> createState() => _InputCatatanPageState();
}

class _InputCatatanPageState extends State<InputCatatanPage> {
  final _catatanCtrl = TextEditingController();
  bool _isLoading = false;
  
  List<JenisCatatan> _jenisList = [];
  JenisCatatan? _selectedJenis;
  bool _isLoadingJenis = true;

  @override
  void initState() {
    super.initState();
    _fetchJenis();
  }

  Future<void> _fetchJenis() async {
    try {
      final pelanggaran = await ApiService.getJenisCatatan(tipe: 'pelanggaran');
      final prestasi = await ApiService.getJenisCatatan(tipe: 'prestasi');
      if (mounted) {
        setState(() {
          _jenisList = [...pelanggaran, ...prestasi];
          _isLoadingJenis = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoadingJenis = false);
    }
  }

  @override
  void dispose() {
    _catatanCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_selectedJenis == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Pilih jenis catatan terlebih dahulu!', style: GoogleFonts.plusJakartaSans()),
          backgroundColor: AppColors.violationDark,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      await ApiService.createCatatan(
        idSiswa: widget.siswa['id'],
        idGuru: widget.idGuru,
        idJenis: _selectedJenis!.idJenis ?? 1, // assume model has idJenis
        catatan: _catatanCtrl.text.trim(),
      );
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Catatan berhasil ditambahkan', style: GoogleFonts.plusJakartaSans()),
            backgroundColor: AppColors.achievementDark,
          ),
        );
        Navigator.pop(context, true); // true indicates success
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal menyimpan: $e', style: GoogleFonts.plusJakartaSans()),
            backgroundColor: AppColors.violationDark,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgBase,
      appBar: AppBar(
        title: Text('Beri Catatan', style: AppTextStyles.heading3),
        backgroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Info Siswa
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: AppShadows.subtle,
              ),
              child: Row(
                children: [
                  Container(
                    width: 46, height: 46,
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.person, color: AppColors.primary),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(widget.siswa['nama'], style: AppTextStyles.bodyBold),
                        const SizedBox(height: 4),
                        Text('${widget.siswa['kelas']} • NIS: ${widget.siswa['nis']}', style: AppTextStyles.caption),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Form
            Text('Jenis Pelanggaran / Prestasi', style: AppTextStyles.label.copyWith(color: AppColors.textPrimary)),
            const SizedBox(height: 8),
            _isLoadingJenis
                ? const Center(child: CircularProgressIndicator())
                : Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: AppShadows.subtle,
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<JenisCatatan>(
                        isExpanded: true,
                        value: _selectedJenis,
                        hint: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Text('Pilih jenis...', style: GoogleFonts.plusJakartaSans(color: AppColors.textHint, fontSize: 14)),
                        ),
                        items: _jenisList.map((j) {
                          return DropdownMenuItem(
                            value: j,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              child: Text(j.nama, style: GoogleFonts.plusJakartaSans(fontSize: 14)),
                            ),
                          );
                        }).toList(),
                        onChanged: (v) => setState(() => _selectedJenis = v),
                      ),
                    ),
                  ),
            
            const SizedBox(height: 20),
            Text('Keterangan Tambahan (Opsional)', style: AppTextStyles.label.copyWith(color: AppColors.textPrimary)),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                boxShadow: AppShadows.subtle,
              ),
              child: TextField(
                controller: _catatanCtrl,
                maxLines: 4,
                style: GoogleFonts.plusJakartaSans(fontSize: 14),
                decoration: InputDecoration(
                  hintText: 'Tulis detail kejadian...',
                  hintStyle: GoogleFonts.plusJakartaSans(color: AppColors.textHint, fontSize: 14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.all(16),
                ),
              ),
            ),

            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _submit,
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text('Simpan Catatan', style: AppTextStyles.button),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
