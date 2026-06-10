const express = require("express");
const mysql = require("mysql2");
const cors = require("cors");
const bodyParser = require("body-parser");

const app = express();
app.use(cors());
app.use(bodyParser.json());

// Koneksi ke MySQL
const db = mysql.createConnection({
  host: "localhost",
  user: "root",
  password: "",
  database: "db_sekolah",
});

db.connect((err) => {
  if (err) {
    console.error("Database Tidak Terhubung !", err);
    return;
  }
  console.log("Terhubung ke MySQL!");
});

// --- ROUTES SISWA ---

// 1. Get All Siswa
app.get("/siswa", (req, res) => {
  const sql = `
    SELECT s.*, 
      COALESCE(
        (SELECT SUM(jc.poin) 
         FROM catatan_siswa cs 
         JOIN jenis_catatan jc ON cs.id_jenis = jc.id_jenis 
         WHERE cs.id_siswa = s.id), 
      0) AS total_poin
    FROM siswa s
  `;
  db.query(sql, (err, results) => {
    if (err) return res.status(500).json({ error: err.message });
    res.json(results);
  });
});

// 2. Post Siswa
app.post("/siswa", (req, res) => {
  const { nama, kelas, nis } = req.body;
  const sql = "INSERT INTO siswa (nama, kelas, nis) VALUES (?, ?, ?)";
  db.query(sql, [nama, kelas, nis], (err, result) => {
    if (err) return res.status(500).json({ error: err.message });
    res.json({ message: "Data masuk!", id: result.insertId });
  });
});

// 3. Delete Siswa
app.delete("/siswa/:id", (req, res) => {
  const { id } = req.params;
  db.query("DELETE FROM siswa WHERE id = ?", [id], (err, result) => {
    if (err) return res.status(500).json({ error: err.message });
    if (result.affectedRows === 0) {
      return res.status(404).json({ message: "Siswa tidak ditemukan!" });
    }
    res.json({ message: "Data dihapus!" });
  });
});

// 4. Update Siswa
app.put("/siswa/:id", (req, res) => {
  const { id } = req.params;
  const { nama, kelas, nis } = req.body;
  const sql = "UPDATE siswa SET nama = ?, kelas = ?, nis = ? WHERE id = ?";
  db.query(sql, [nama, kelas, nis, id], (err, results) => {
    if (err) return res.status(500).json({ error: err.message });

    if (results.affectedRows === 0) {
      return res.status(404).json({ message: "Siswa tidak ditemukan!" });
    }

    res.json({ message: "Data berhasil diperbarui!" });
  });
});

// --- ROUTES JENIS CATATAN ---

// Get jenis catatan 
app.get("/jenis_catatan/:tipe", (req, res) => {
  const { tipe } = req.params;
  const sql = "SELECT * FROM jenis_catatan WHERE tipe = ?";
  db.query(sql, [tipe], (err, results) => {
    if (err) return res.status(500).json({ error: err.message });
    res.json(results);
  });
});

// --- ROUTES AUTH ---

// --- ROUTES CATATAN ---

// 1. Tambah Catatan Siswa (Oleh Guru)
app.post("/catatan", (req, res) => {
  const { id_siswa, id_guru, id_jenis, catatan, tanggal } = req.body;
  const sql = "INSERT INTO catatan_siswa (id_siswa, id_guru, id_jenis, catatan, tanggal) VALUES (?, ?, ?, ?, ?)";
  
  // Format tanggal ke YYYY-MM-DD
  const formattedDate = tanggal ? new Date(tanggal).toISOString().split('T')[0] : new Date().toISOString().split('T')[0];

  db.query(sql, [id_siswa, id_guru, id_jenis, catatan, formattedDate], (err, result) => {
    if (err) return res.status(500).json({ success: false, error: err.message });
    res.json({ success: true, message: "Catatan berhasil ditambahkan!", id_catatan: result.insertId });
  });
});

// 2. Get Catatan per Siswa (Timeline History)
app.get("/catatan/siswa/:id", (req, res) => {
  const { id } = req.params;
  const sql = `
    SELECT cs.id_catatan, cs.tanggal, cs.catatan as deskripsi_kejadian, 
           jc.nama as judulJenis, jc.tipe, jc.poin, 
           g.nama as namaGuru
    FROM catatan_siswa cs
    JOIN jenis_catatan jc ON cs.id_jenis = jc.id_jenis
    LEFT JOIN guru g ON cs.id_guru = g.id_guru
    WHERE cs.id_siswa = ?
    ORDER BY cs.tanggal DESC, cs.id_catatan DESC
  `;
  db.query(sql, [id], (err, results) => {
    if (err) return res.status(500).json({ success: false, error: err.message });
    res.json(results);
  });
});

// POST /login
// Body: { username, password, role: 'siswa'|'guru' }
app.post("/login", (req, res) => {
  const { username, password, role } = req.body;

  if (!username || !password || !role) {
    return res
      .status(400)
      .json({ success: false, message: "Username, password, dan role wajib diisi!" });
  }

  // Tentukan tabel berdasarkan role
  const table = role === "guru" ? "guru" : "siswa";

  // Kolom identifier: siswa pakai 'nis', guru pakai 'nip'
  let sql;
  if (role === "guru") {
    sql = `SELECT * FROM guru WHERE nip = ? AND password = ? LIMIT 1`;
  } else {
    sql = `SELECT * FROM siswa WHERE nis = ? AND password = ? LIMIT 1`;
  }

  db.query(sql, [username, password], (err, results) => {
    if (err) return res.status(500).json({ success: false, message: err.message });

    if (results.length === 0) {
      return res
        .status(401)
        .json({ success: false, message: "Username atau password salah!" });
    }

    const user = results[0];
    res.json({
      success: true,
      role: role,
      nama: user.nama,
      id: role === "guru" ? user.id_guru : user.id,
    });
  });
});

// Port Server
const PORT = process.env.PORT || 3000;
app.listen(PORT, () => {
  console.log(`Server jalan di port ${PORT}`);
});