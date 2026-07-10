const express = require('express');
const cors = require('cors');
const db = require('./database');

const app = express();
const PORT = process.env.PORT || 3000;

app.use(cors());
app.use(express.json());

// Log incoming requests
app.use((req, res, next) => {
  console.log(`[${new Date().toISOString()}] ${req.method} ${req.url}`);
  next();
});

// --- API AUTH ---

// Login Endpoint
app.post('/api/auth/login', (req, res) => {
  const { username, password } = req.body;
  if (!username || !password) {
    return res.status(400).json({ message: 'Username dan password harus diisi.' });
  }

  db.get(
    'SELECT id, username, name, role FROM users WHERE username = ? AND password = ?',
    [username, password],
    (err, user) => {
      if (err) {
        return res.status(500).json({ message: 'Kesalahan database.', error: err.message });
      }
      if (!user) {
        return res.status(401).json({ message: 'Username atau password salah.' });
      }
      res.json({ message: 'Login berhasil.', user });
    }
  );
});

// Register Endpoint (Khusus Pasien)
app.post('/api/auth/register', (req, res) => {
  const { username, password, name } = req.body;
  if (!username || !password || !name) {
    return res.status(400).json({ message: 'Username, password, dan nama lengkap harus diisi.' });
  }

  db.run(
    'INSERT INTO users (username, password, name, role) VALUES (?, ?, ?, ?)',
    [username, password, name, 'pasien'],
    function (err) {
      if (err) {
        if (err.message.includes('UNIQUE constraint failed')) {
          return res.status(400).json({ message: 'Username sudah digunakan.' });
        }
        return res.status(500).json({ message: 'Kesalahan database.', error: err.message });
      }
      res.status(201).json({
        message: 'Registrasi berhasil.',
        user: { id: this.lastID, username, name, role: 'pasien' }
      });
    }
  );
});

// Get All Pasien (untuk dropdown di Apoteker saat membuat resep)
app.get('/api/patients', (req, res) => {
  db.all('SELECT id, name, username FROM users WHERE role = "pasien"', [], (err, rows) => {
    if (err) {
      return res.status(500).json({ message: 'Kesalahan database.', error: err.message });
    }
    res.json(rows);
  });
});


// --- API MEDICINES ---

// Get All Medicines
app.get('/api/medicines', (req, res) => {
  db.all('SELECT * FROM medicines', [], (err, rows) => {
    if (err) {
      return res.status(500).json({ message: 'Kesalahan database.', error: err.message });
    }
    res.json(rows);
  });
});

// Add Medicine
app.post('/api/medicines', (req, res) => {
  const { name, stock, unit, dosage, description } = req.body;
  if (!name || stock === undefined || !unit) {
    return res.status(400).json({ message: 'Nama, stok, dan satuan obat harus diisi.' });
  }

  db.run(
    'INSERT INTO medicines (name, stock, unit, dosage, description) VALUES (?, ?, ?, ?, ?)',
    [name, stock, unit, dosage, description],
    function (err) {
      if (err) {
        return res.status(500).json({ message: 'Kesalahan database.', error: err.message });
      }
      res.status(201).json({
        message: 'Obat berhasil ditambahkan.',
        medicine: { id: this.lastID, name, stock, unit, dosage, description }
      });
    }
  );
});

// Update Medicine
app.put('/api/medicines/:id', (req, res) => {
  const { id } = req.params;
  const { name, stock, unit, dosage, description } = req.body;

  if (!name || stock === undefined || !unit) {
    return res.status(400).json({ message: 'Nama, stok, dan satuan obat harus diisi.' });
  }

  db.run(
    'UPDATE medicines SET name = ?, stock = ?, unit = ?, dosage = ?, description = ? WHERE id = ?',
    [name, stock, unit, dosage, description, id],
    function (err) {
      if (err) {
        return res.status(500).json({ message: 'Kesalahan database.', error: err.message });
      }
      if (this.changes === 0) {
        return res.status(404).json({ message: 'Obat tidak ditemukan.' });
      }
      res.json({ message: 'Obat berhasil diperbarui.', medicine: { id: parseInt(id), name, stock, unit, dosage, description } });
    }
  );
});

// Delete Medicine
app.delete('/api/medicines/:id', (req, res) => {
  const { id } = req.params;

  db.run('DELETE FROM medicines WHERE id = ?', [id], function (err) {
    if (err) {
      return res.status(500).json({ message: 'Kesalahan database.', error: err.message });
    }
    if (this.changes === 0) {
      return res.status(404).json({ message: 'Obat tidak ditemukan.' });
    }
    res.json({ message: 'Obat berhasil dihapus.' });
  });
});


// --- API PRESCRIPTIONS ---

// Get Prescriptions (with filtering for patients)
app.get('/api/prescriptions', (req, res) => {
  const { patient_id } = req.query;
  
  let query = 'SELECT * FROM prescriptions ORDER BY id DESC';
  let params = [];
  
  if (patient_id) {
    query = 'SELECT * FROM prescriptions WHERE patient_id = ? ORDER BY id DESC';
    params = [patient_id];
  }

  db.all(query, params, (err, prescriptions) => {
    if (err) {
      return res.status(500).json({ message: 'Kesalahan database.', error: err.message });
    }

    if (prescriptions.length === 0) {
      return res.json([]);
    }

    // Load items for each prescription
    let completed = 0;
    prescriptions.forEach((prescription) => {
      db.all(
        'SELECT * FROM prescription_items WHERE prescription_id = ?',
        [prescription.id],
        (err, items) => {
          if (err) {
            return res.status(500).json({ message: 'Kesalahan database saat memuat detail item.', error: err.message });
          }
          prescription.items = items;
          completed++;
          if (completed === prescriptions.length) {
            res.json(prescriptions);
          }
        }
      );
    });
  });
});

// Create Prescription
app.post('/api/prescriptions', (req, res) => {
  const { patient_id, patient_name, notes, items } = req.body;

  if (!patient_id || !patient_name || !items || !Array.isArray(items) || items.length === 0) {
    return res.status(400).json({ message: 'Data resep tidak lengkap (butuh pasien_id, pasien_name, dan daftar item obat).' });
  }

  // Gunakan database transaction untuk memastikan integritas data obat & resep
  db.serialize(() => {
    db.run('BEGIN TRANSACTION');

    // 1. Simpan resep utama
    db.run(
      "INSERT INTO prescriptions (patient_id, patient_name, date, status, notes) VALUES (?, ?, datetime('now', 'localtime'), 'Antri', ?)",
      [patient_id, patient_name, notes],
      function (err) {
        if (err) {
          db.run('ROLLBACK');
          return res.status(500).json({ message: 'Gagal membuat resep.', error: err.message });
        }
        
        const prescriptionId = this.lastID;
        let itemsSaved = 0;
        let hasError = false;

        // 2. Simpan item resep dan kurangi stok obat
        items.forEach((item) => {
          if (hasError) return;

          const { medicine_id, medicine_name, quantity, dosage_instruction } = item;

          // Cek stok obat
          db.get('SELECT stock FROM medicines WHERE id = ?', [medicine_id], (err, row) => {
            if (err || !row) {
              hasError = true;
              db.run('ROLLBACK');
              return res.status(400).json({ message: `Obat ID ${medicine_id} tidak ditemukan.` });
            }

            if (row.stock < quantity) {
              hasError = true;
              db.run('ROLLBACK');
              return res.status(400).json({ message: `Stok obat '${medicine_name}' tidak cukup. Tersedia: ${row.stock}, diminta: ${quantity}.` });
            }

            // Kurangi stok obat
            db.run('UPDATE medicines SET stock = stock - ? WHERE id = ?', [quantity, medicine_id], (err) => {
              if (err) {
                hasError = true;
                db.run('ROLLBACK');
                return res.status(500).json({ message: 'Gagal memperbarui stok obat.', error: err.message });
              }

              // Simpan item resep
              db.run(
                'INSERT INTO prescription_items (prescription_id, medicine_id, medicine_name, quantity, dosage_instruction) VALUES (?, ?, ?, ?, ?)',
                [prescriptionId, medicine_id, medicine_name, quantity, dosage_instruction],
                (err) => {
                  if (err) {
                    hasError = true;
                    db.run('ROLLBACK');
                    return res.status(500).json({ message: 'Gagal menyimpan detail obat resep.', error: err.message });
                  }

                  itemsSaved++;
                  if (itemsSaved === items.length && !hasError) {
                    db.run('COMMIT');
                    res.status(201).json({
                      message: 'Resep berhasil dibuat.',
                      prescription_id: prescriptionId
                    });
                  }
                }
              );
            });
          });
        });
      }
    );
  });
});

// Update Prescription Status
app.put('/api/prescriptions/:id/status', (req, res) => {
  const { id } = req.params;
  const { status } = req.body;

  const validStatuses = ['Antri', 'Diproses', 'Siap Diambil', 'Selesai'];
  if (!status || !validStatuses.includes(status)) {
    return res.status(400).json({ message: 'Status tidak valid. Harus salah satu dari: ' + validStatuses.join(', ') });
  }

  db.run(
    'UPDATE prescriptions SET status = ? WHERE id = ?',
    [status, id],
    function (err) {
      if (err) {
        return res.status(500).json({ message: 'Kesalahan database.', error: err.message });
      }
      if (this.changes === 0) {
        return res.status(404).json({ message: 'Resep tidak ditemukan.' });
      }
      res.json({ message: `Status resep berhasil diubah menjadi ${status}.`, prescription_id: parseInt(id), status });
    }
  );
});

// Start Server
app.listen(PORT, () => {
  console.log(`Server Apotek Puskesmas berjalan di http://localhost:${PORT}`);
});
