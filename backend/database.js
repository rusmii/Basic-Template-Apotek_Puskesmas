const sqlite3 = require('sqlite3').verbose();
const path = require('path');

const dbPath = path.resolve(__dirname, 'puskesmas.db');
const db = new sqlite3.Database(dbPath, (err) => {
  if (err) {
    console.error('Gagal menghubungkan ke database SQLite:', err.message);
  } else {
    console.log('Terhubung ke database SQLite puskesmas.db');
  }
});

db.serialize(() => {
  // 1. Tabel Users
  db.run(`
    CREATE TABLE IF NOT EXISTS users (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      username TEXT UNIQUE NOT NULL,
      password TEXT NOT NULL,
      name TEXT NOT NULL,
      role TEXT NOT NULL CHECK(role IN ('apoteker', 'pasien'))
    )
  `);

  // 2. Tabel Medicines
  db.run(`
    CREATE TABLE IF NOT EXISTS medicines (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      stock INTEGER NOT NULL DEFAULT 0,
      unit TEXT NOT NULL,
      dosage TEXT,
      description TEXT
    )
  `);

  // 3. Tabel Prescriptions
  db.run(`
    CREATE TABLE IF NOT EXISTS prescriptions (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      patient_id INTEGER NOT NULL,
      patient_name TEXT NOT NULL,
      date TEXT NOT NULL,
      status TEXT NOT NULL DEFAULT 'Antri' CHECK(status IN ('Antri', 'Diproses', 'Siap Diambil', 'Selesai')),
      notes TEXT,
      FOREIGN KEY (patient_id) REFERENCES users(id)
    )
  `);

  // 4. Tabel Prescription Items
  db.run(`
    CREATE TABLE IF NOT EXISTS prescription_items (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      prescription_id INTEGER NOT NULL,
      medicine_id INTEGER NOT NULL,
      medicine_name TEXT NOT NULL,
      quantity INTEGER NOT NULL,
      dosage_instruction TEXT,
      FOREIGN KEY (prescription_id) REFERENCES prescriptions(id) ON DELETE CASCADE,
      FOREIGN KEY (medicine_id) REFERENCES medicines(id)
    )
  `);

  // Seed Data Default jika database masih kosong
  db.get("SELECT COUNT(*) as count FROM users", (err, row) => {
    if (err) return console.error(err);
    if (row.count === 0) {
      console.log('Seeding data awal...');
      
      // Seed Users
      const insertUser = db.prepare("INSERT INTO users (username, password, name, role) VALUES (?, ?, ?, ?)");
      insertUser.run("admin", "admin123", "Ratih Purwasih, S.Farm.", "apoteker");
      insertUser.run("budi", "budi123", "Budi Santoso", "pasien");
      insertUser.run("ani", "ani123", "Ani Wijaya", "pasien");
      insertUser.finalize();

      // Seed Medicines
      const insertMed = db.prepare("INSERT INTO medicines (name, stock, unit, dosage, description) VALUES (?, ?, ?, ?, ?)");
      insertMed.run("Paracetamol", 150, "Tablet", "500 mg", "Obat penurun demam dan pereda nyeri ringan.");
      insertMed.run("Amoxicillin", 80, "Tablet", "500 mg", "Antibiotik untuk mengobati infeksi bakteri.");
      insertMed.run("Ibuprofen", 120, "Tablet", "400 mg", "Obat antiinflamasi nonsteroid untuk meredakan nyeri dan bengkak.");
      insertMed.run("Cetirizine", 90, "Tablet", "10 mg", "Antihistamin untuk mengatasi gejala alergi.");
      insertMed.run("OBH Sirup", 30, "Botol", "100 ml", "Obat Batuk Hitam untuk meredakan batuk berdahak.");
      insertMed.finalize();

      // Seed a Prescription for Budi (id: 2)
      db.run("INSERT INTO prescriptions (patient_id, patient_name, date, status, notes) VALUES (2, 'Budi Santoso', datetime('now', 'localtime'), 'Antri', 'Diminum setelah makan')", function(err) {
        if (err) return console.error(err);
        const prescriptionId = this.lastID;
        const insertItem = db.prepare("INSERT INTO prescription_items (prescription_id, medicine_id, medicine_name, quantity, dosage_instruction) VALUES (?, ?, ?, ?, ?)");
        insertItem.run(prescriptionId, 1, "Paracetamol", 10, "3x1 tablet sehari");
        insertItem.run(prescriptionId, 4, "Cetirizine", 5, "1x1 tablet sehari sebelum tidur");
        insertItem.finalize();
        console.log('Seed resep awal berhasil dibuat.');
      });
    }
  });
});

module.exports = db;
