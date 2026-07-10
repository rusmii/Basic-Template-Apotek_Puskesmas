import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../models/models.dart';

class KelolaObatScreen extends StatefulWidget {
  const KelolaObatScreen({super.key});

  @override
  State<KelolaObatScreen> createState() => _KelolaObatScreenState();
}

class _KelolaObatScreenState extends State<KelolaObatScreen> {
  List<Medicine> _medicines = [];
  bool _isLoading = true;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _loadMedicines();
  }

  Future<void> _loadMedicines() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });
    try {
      final data = await ApiService.getMedicines();
      setState(() {
        _medicines = data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString().replaceAll('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  void _showMedicineFormDialog({Medicine? medicine}) {
    final isEdit = medicine != null;
    final nameController = TextEditingController(text: isEdit ? medicine.name : '');
    final stockController = TextEditingController(text: isEdit ? medicine.stock.toString() : '0');
    final unitController = TextEditingController(text: isEdit ? medicine.unit : 'Tablet');
    final dosageController = TextEditingController(text: isEdit ? medicine.dosage : '');
    final descController = TextEditingController(text: isEdit ? medicine.description : '');

    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          isEdit ? 'Edit Obat' : 'Tambah Obat Baru',
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        content: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Nama Obat
                TextFormField(
                  controller: nameController,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'Nama Obat',
                    labelStyle: TextStyle(color: Colors.white60),
                    enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.white30)),
                    focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.tealAccent)),
                  ),
                  validator: (value) => value == null || value.trim().isEmpty ? 'Nama obat harus diisi' : null,
                ),
                const SizedBox(height: 12),
                
                // Dosis
                TextFormField(
                  controller: dosageController,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'Dosis (cth: 500mg, 100ml)',
                    labelStyle: TextStyle(color: Colors.white60),
                    enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.white30)),
                    focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.tealAccent)),
                  ),
                ),
                const SizedBox(height: 12),

                // Jumlah Stok & Satuan
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: stockController,
                        style: const TextStyle(color: Colors.white),
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Stok',
                          labelStyle: TextStyle(color: Colors.white60),
                          enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.white30)),
                          focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.tealAccent)),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) return 'Harus diisi';
                          if (int.tryParse(value) == null) return 'Harus angka';
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: TextFormField(
                        controller: unitController,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(
                          labelText: 'Satuan (cth: Tablet, Botol)',
                          labelStyle: TextStyle(color: Colors.white60),
                          enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.white30)),
                          focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.tealAccent)),
                        ),
                        validator: (value) => value == null || value.isEmpty ? 'Harus diisi' : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Deskripsi
                TextFormField(
                  controller: descController,
                  style: const TextStyle(color: Colors.white),
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Deskripsi Obat',
                    labelStyle: TextStyle(color: Colors.white60),
                    enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.white30)),
                    focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.tealAccent)),
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal', style: TextStyle(color: Colors.white70)),
          ),
          if (isEdit)
            TextButton(
              onPressed: () => _confirmDeleteMedicine(medicine.id, medicine.name),
              child: const Text('Hapus', style: TextStyle(color: Colors.redAccent)),
            ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.teal,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;
              
              Navigator.pop(context);
              setState(() => _isLoading = true);

              try {
                if (isEdit) {
                  await ApiService.updateMedicine(
                    medicine.id,
                    nameController.text.trim(),
                    int.parse(stockController.text),
                    unitController.text.trim(),
                    dosageController.text.trim(),
                    descController.text.trim(),
                  );
                } else {
                  await ApiService.addMedicine(
                    nameController.text.trim(),
                    int.parse(stockController.text),
                    unitController.text.trim(),
                    dosageController.text.trim(),
                    descController.text.trim(),
                  );
                }
                _loadMedicines();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Obat berhasil ${isEdit ? "diperbarui" : "ditambahkan"}.'),
                    backgroundColor: Colors.teal,
                  ),
                );
              } catch (e) {
                setState(() => _isLoading = false);
                _showErrorSnackBar(e.toString());
              }
            },
            child: Text(isEdit ? 'Simpan' : 'Tambah'),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteMedicine(int id, String name) {
    // Tutup dialog edit obat dahulu
    Navigator.pop(context);
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        title: const Text('Hapus Obat', style: TextStyle(color: Colors.white)),
        content: Text('Apakah Anda yakin ingin menghapus obat "$name"?', style: const TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal', style: TextStyle(color: Colors.tealAccent)),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              setState(() => _isLoading = true);
              try {
                await ApiService.deleteMedicine(id);
                _loadMedicines();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Obat berhasil dihapus.'),
                    backgroundColor: Colors.teal,
                  ),
                );
              } catch (e) {
                setState(() => _isLoading = false);
                _showErrorSnackBar(e.toString());
              }
            },
            child: const Text('Hapus', style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message.replaceAll('Exception: ', '')),
        backgroundColor: Colors.redAccent,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E293B),
        title: const Text('Kelola Inventaris Obat', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.tealAccent))
          : RefreshIndicator(
              onRefresh: _loadMedicines,
              color: Colors.tealAccent,
              child: Column(
                children: [
                  if (_errorMessage.isNotEmpty)
                    Container(
                      margin: const EdgeInsets.all(16),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.redAccent.withValues(alpha: 0.1),
                        border: Border.all(color: Colors.redAccent.withValues(alpha: 0.3)),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        _errorMessage,
                        style: const TextStyle(color: Colors.redAccent),
                      ),
                    ),
                  Expanded(
                    child: _medicines.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.medical_services_outlined, size: 64, color: Colors.white.withValues(alpha: 0.2)),
                                const SizedBox(height: 16),
                                Text(
                                  'Belum ada obat dalam inventaris.',
                                  style: TextStyle(color: Colors.white.withValues(alpha: 0.5)),
                                ),
                              ],
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: _medicines.length,
                            itemBuilder: (context, index) {
                              final medicine = _medicines[index];
                              final isLowStock = medicine.stock <= 10;
                              
                              return Container(
                                margin: const EdgeInsets.only(bottom: 12),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF1E293B),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: isLowStock ? Colors.orangeAccent.withValues(alpha: 0.3) : Colors.white.withValues(alpha: 0.05),
                                    width: isLowStock ? 1.5 : 1,
                                  ),
                                ),
                                child: ListTile(
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                  leading: CircleAvatar(
                                    backgroundColor: isLowStock 
                                        ? Colors.orangeAccent.withValues(alpha: 0.2) 
                                        : Colors.teal.withValues(alpha: 0.2),
                                    child: Icon(
                                      Icons.medication_rounded,
                                      color: isLowStock ? Colors.orangeAccent : Colors.tealAccent,
                                    ),
                                  ),
                                  title: Row(
                                    children: [
                                      Text(
                                        medicine.name,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                      if (medicine.dosage.isNotEmpty) ...[
                                        const SizedBox(width: 8),
                                        Text(
                                          '(${medicine.dosage})',
                                          style: const TextStyle(color: Colors.white60, fontSize: 13),
                                        ),
                                      ]
                                    ],
                                  ),
                                  subtitle: Padding(
                                    padding: const EdgeInsets.only(top: 6.0),
                                    child: Text(
                                      medicine.description.isNotEmpty 
                                          ? medicine.description 
                                          : 'Tidak ada deskripsi obat.',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 12),
                                    ),
                                  ),
                                  trailing: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        'Stok: ${medicine.stock} ${medicine.unit}',
                                        style: TextStyle(
                                          color: isLowStock ? Colors.orangeAccent : Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                        ),
                                      ),
                                      if (isLowStock)
                                        const Padding(
                                          padding: EdgeInsets.only(top: 4.0),
                                          child: Text(
                                            'Stok Menipis!',
                                            style: TextStyle(color: Colors.orangeAccent, fontSize: 10, fontWeight: FontWeight.bold),
                                          ),
                                        )
                                    ],
                                  ),
                                  onTap: () => _showMedicineFormDialog(medicine: medicine),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        onPressed: () => _showMedicineFormDialog(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
