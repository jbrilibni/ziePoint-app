class CatatanModel {
  final int idCatatan;
  final DateTime tanggal;
  final String deskripsiKejadian;
  final String judulJenis;
  final String tipe;
  final int poin;
  final String namaGuru;

  CatatanModel({
    required this.idCatatan,
    required this.tanggal,
    required this.deskripsiKejadian,
    required this.judulJenis,
    required this.tipe,
    required this.poin,
    required this.namaGuru,
  });

  factory CatatanModel.fromJson(Map<String, dynamic> json) {
    return CatatanModel(
      idCatatan: json['id_catatan'] ?? 0,
      tanggal: json['tanggal'] != null 
          ? DateTime.parse(json['tanggal']) 
          : DateTime.now(),
      deskripsiKejadian: json['deskripsi_kejadian'] ?? '',
      judulJenis: json['judulJenis'] ?? 'Tidak ada judul',
      tipe: json['tipe'] ?? 'pelanggaran',
      poin: json['poin'] != null ? int.parse(json['poin'].toString()) : 0,
      namaGuru: json['namaGuru'] ?? 'Anonim',
    );
  }
}
