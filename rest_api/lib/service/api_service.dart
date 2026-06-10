import 'dart:convert';
import 'package:http/http.dart' as http;
import '../model/jenis_catatan_model.dart';
import '../model/catatan_model.dart';

class ApiService {
  // ⚠️ GANTI SESUAI DEVICE
  // Emulator Android → http://10.0.2.2:3000
  // HP asli         → http://192.168.x.x:3000
  static const String baseUrl = "http://localhost:3000";

  // ================== SISWA ==================
  static Future<List> getSiswa() async {
    final res = await http.get(Uri.parse("$baseUrl/siswa"));
    return json.decode(res.body);
  }

  static Future createSiswa(Map data) async {
    await http.post(
      Uri.parse("$baseUrl/siswa"),
      headers: {"Content-Type": "application/json"},
      body: json.encode(data),
    );
  }

  static Future updateSiswa(int id, Map data) async {
    await http.put(
      Uri.parse("$baseUrl/siswa/$id"),
      headers: {"Content-Type": "application/json"},
      body: json.encode(data),
    );
  }

  static Future deleteSiswa(int id) async {
    await http.delete(Uri.parse("$baseUrl/siswa/$id"));
  }

  // ================== JENIS CATATAN ==================
  // tipe: 'pelanggaran' atau 'prestasi'
  static Future<List<JenisCatatan>> getJenisCatatan(
      {String tipe = 'pelanggaran'}) async {
    final res =
        await http.get(Uri.parse("$baseUrl/jenis_catatan/$tipe"));

    if (res.statusCode == 200) {
      List data = json.decode(res.body);
      return data.map((e) => JenisCatatan.fromJson(e)).toList();
    } else {
      throw Exception("Error: ${res.statusCode}");
    }
  }

  // ================== CATATAN SISWA ==================
  static Future<List<CatatanModel>> getCatatanSiswa(int idSiswa) async {
    final res = await http.get(Uri.parse("$baseUrl/catatan/siswa/$idSiswa"));
    if (res.statusCode == 200) {
      List data = json.decode(res.body);
      return data.map((e) => CatatanModel.fromJson(e)).toList();
    } else {
      throw Exception("Gagal memuat histori catatan: ${res.statusCode}");
    }
  }

  static Future<void> createCatatan({
    required int idSiswa,
    required int idGuru,
    required int idJenis,
    required String catatan,
  }) async {
    final res = await http.post(
      Uri.parse("$baseUrl/catatan"),
      headers: {"Content-Type": "application/json"},
      body: json.encode({
        "id_siswa": idSiswa,
        "id_guru": idGuru,
        "id_jenis": idJenis,
        "catatan": catatan,
      }),
    );
    if (res.statusCode != 200) {
      throw Exception("Gagal menyimpan catatan: ${res.statusCode}");
    }
  }

  // ================== AUTH / LOGIN ==================
  static Future<Map<String, dynamic>> login({
    required String username,
    required String password,
    required String role,
  }) async {
    final res = await http.post(
      Uri.parse("$baseUrl/login"),
      headers: {"Content-Type": "application/json"},
      body: json.encode({
        "username": username,
        "password": password,
        "role": role,
      }),
    );

    // Tangani semua status: 200 sukses, 401 salah password, 500 error server/db
    try {
      final body = json.decode(res.body);
      if (res.statusCode == 200) {
        return body;
      } else {
        // Kembalikan pesan error dari server (bukan throw exception)
        return {
          "success": false,
          "message": body["message"] ?? "Error ${res.statusCode}: ${res.body}",
        };
      }
    } catch (_) {
      return {
        "success": false,
        "message": "Error ${res.statusCode}: ${res.body}",
      };
    }
  }
}