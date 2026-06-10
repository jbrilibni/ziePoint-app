class JenisCatatan {
  final int? idJenis;
  final String nama;
  final String deskripsi;
  final int poin;

  JenisCatatan({
    this.idJenis,
    required this.nama,
    required this.deskripsi,
    required this.poin,
  });

  factory JenisCatatan.fromJson(Map<String, dynamic> json) {
    return JenisCatatan(
      idJenis: json['id_jenis'],
      nama: json['nama'] ?? 'Tidak ada nama',
      deskripsi: json['deskripsi'] ?? 'Tidak ada deskripsi',
      poin: json['poin'] != null ? int.parse(json['poin'].toString()) : 0,
    );
  }
}