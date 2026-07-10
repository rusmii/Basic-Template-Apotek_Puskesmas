import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../models/models.dart';

class TambahResepScreen extends StatefulWidget {
  const TambahResepScreen({Key? key}) : super(key: key);

  @override
  State<TambahResepScreen> createState() => _TambahResepScreenState();
}

class _TambahResepScreenState extends State<TambahResepScreen> {
  final _formKey = GlobalKey<FormState>();
  final _notesController = TextEditingController();
  
  List<User> _patients = [];
  List<Medicine> _medicines = [];
  
  User? _selectedPatient;
  List<PrescriptionItem> _selectedItems = [];
  
  bool _isLoading = true;
  bool _isSubmitting = false;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    try {
      final patientsData = await ApiService.getPatients();
      final medicinesData = await ApiService.getMedicines();
      setState(() {
        _patients = patientsData;
        _medicines = medicinesData;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString().replaceAll('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  void _showAddItemDialog() {
    if (_medicines.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tidak ada obat tersedia di inventaris.'), backgroundColor: Colors.orangeAccent),
      );
      return;
    }

    Medicine? selectedMed = _medicines.first;
    final qtyController = TextEditingController(text: '1');
    final instructionController = TextEditingController(text: '3x1 tablet sehari');
    final itemFormKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: const Color(0xFF1E293B),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Tambah Obat ke Resep', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          content: Form(
            key: itemFormKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Dropdown Obat
                const Text('Pilih Obat', style: TextStyle(color: Colors.white70, fontSize: 13)),
                const SizedBox(height: 6),
                DropdownButtonFormField<Medicine>(
                  value: selectedMed,
                  dropdownColor: const Color(0xFF1E293B),
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    enabledBorder: OutlineInputBorder(borderSide: const BorderSide(color: Colors.white24), borderRadius: BorderRadius.circular(10)),
                    focusedBorder: OutlineInputBorder(borderSide: const BorderSide(color: Colors.tealAccent), borderRadius: BorderRadius.circular(10)),
                  ),
                  items: _medicines.map((m) {
                    return DropdownMenuItem<Medicine>(
                      value: m,
                      child: Text('${m.name} (${m.dosage}) - Stok: ${m.stock} ${m.unit}'),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) {
                      setDialogState(() {
                        selectedMed = val;
                      });
                    }
                  },
                ),
                const SizedBox(height: 16),

                // Jumlah & Instruksi
                Row(
                  children: [
                    Expanded(
                      flex: 1,
                      child: TextFormField(
                        controller: qtyController,
                        keyboardType: TextInputType.number,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(
                          labelText: 'Jumlah',
                          labelStyle: TextStyle(color: Colors.white60),
                          enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.white24)),
                          focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.tealAccent)),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) return 'Harus diisi';
                          final num = int.tryParse(value);
                          if (num == null || num <= 0) return 'Tidak valid';
                          if (selectedMed != null && num > selectedMed!.stock) return 'Stok kurang';
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      flex: 2,
                      child: TextFormField(
                        controller: instructionController,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(
                          labelText: 'Aturan Pakai',
                          labelStyle: TextStyle(color: Colors.white60),
                          enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.white24)),
                          focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.tealAccent)),
                        ),
                        validator: (value) => value == null || value.isEmpty ? 'Aturan pakai harus diisi' : null,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal', style: TextStyle(color: Colors.white70)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.teal, foregroundColor: Colors.white),
              onPressed: () {
                if (!itemFormKey.currentState!.validate()) return;
                
                final qty = int.parse(qtyController.text);
                
                // Cek apakah obat sudah ada di daftar resep
                final existsIndex = _selectedItems.indexWhere((item) => item.medicineId == selectedMed!.id);
                
                setState(() {
                  if (existsIndex != -1) {
                    // Update item jika sudah ada
                    final existingItem = _selectedItems[existsIndex];
                    final newQty = existingItem.quantity + qty;
                    if (newQty > selectedMed!.stock) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Total jumlah obat melebihi stok tersedia.'), backgroundColor: Colors.redAccent),
                      );
                      return;
                    }
                    _selectedItems[existsIndex] = PrescriptionItem(
                      medicineId: selectedMed!.id,
                      medicineName: selectedMed!.name,
                      quantity: newQty,
                      dosageInstruction: instructionController.text,
                    );
                  } else {
                    // Tambah item baru
                    _selectedItems.add(PrescriptionItem(
                      medicineId: selectedMed!.id,
                      medicineName: selectedMed!.name,
                      quantity: qty,
                      dosageInstruction: instructionController.text,
                    ));
                  }
                });

                Navigator.pop(context);
              },
              child: const Text('Tambah'),
            ),
          ],
        ),
      ),
    );
  }

  void _removeItem(int index) {
    setState(() {
      _selectedItems.removeAt(index);
    });
  }

  Future<void> _submitPrescription() async {
    if (_selectedPatient == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih pasien terlebih dahulu.'), backgroundColor: Colors.orangeAccent),
      );
      return;
    }

    if (_selectedItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih minimal 1 obat untuk resep.'), backgroundColor: Colors.orangeAccent),
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      await ApiService.createPrescription(
        patientId: _selectedPatient!.id,
        patientName: _selectedPatient!.name,
        notes: _notesController.text.trim(),
        items: _selectedItems,
      );

      setState(() {
        _isSubmitting = false;
      });

      if (!mounted) return;

      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: const Color(0xFF1E293B),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Row(
            children: [
              Icon(Icons.check_circle_outline, color: Colors.tealAccent),
              SizedBox(width: 8),
              Text('Sukses', style: TextStyle(color: Colors.white)),
            ],
          ),
          content: const Text('Resep berhasil dibuat dan dimasukkan ke antrean.', style: TextStyle(color: Colors.white70)),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context); // Close dialog
                Navigator.pop(context, true); // Go back with refresh signal
              },
              child: const Text('OK', style: TextStyle(color: Colors.tealAccent, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      );
    } catch (e) {
      setState(() {
        _isSubmitting = false;
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceAll('Exception: ', '')),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E293B),
        title: const Text('Buat Resep Baru', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.tealAccent))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_errorMessage.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.all(12),
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: Colors.redAccent.withValues(alpha: 0.1),
                        border: Border.all(color: Colors.redAccent.withValues(alpha: 0.3)),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(_errorMessage, style: const TextStyle(color: Colors.redAccent)),
                    ),

                  // Form Resep
                  Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Pilih Pasien
                        const Text('Pilih Pasien', style: TextStyle(color: Colors.tealAccent, fontWeight: FontWeight.bold, fontSize: 14)),
                        const SizedBox(height: 8),
                        if (_patients.isEmpty)
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1E293B),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Text(
                              'Belum ada pasien terdaftar. Silakan registrasi pasien baru di layar login.',
                              style: TextStyle(color: Colors.white54, fontSize: 13),
                            ),
                          )
                        else
                          DropdownButtonFormField<User>(
                            value: _selectedPatient,
                            dropdownColor: const Color(0xFF1E293B),
                            style: const TextStyle(color: Colors.white),
                            decoration: InputDecoration(
                              hintText: 'Pilih Nama Pasien',
                              hintStyle: const TextStyle(color: Colors.white30),
                              enabledBorder: OutlineInputBorder(borderSide: const BorderSide(color: Colors.white24), borderRadius: BorderRadius.circular(10)),
                              focusedBorder: OutlineInputBorder(borderSide: const BorderSide(color: Colors.tealAccent), borderRadius: BorderRadius.circular(10)),
                            ),
                            items: _patients.map((p) {
                              return DropdownMenuItem<User>(
                                value: p,
                                child: Text('${p.name} (@${p.username})'),
                              );
                            }).toList(),
                            onChanged: (val) {
                              setState(() {
                                _selectedPatient = val;
                              });
                            },
                          ),
                        const SizedBox(height: 20),

                        // Catatan Tambahan
                        const Text('Catatan Resep / Petunjuk Khusus', style: TextStyle(color: Colors.white60, fontSize: 13)),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _notesController,
                          style: const TextStyle(color: Colors.white),
                          maxLines: 2,
                          decoration: InputDecoration(
                            hintText: 'Cth: Diminum setelah makan, simpan di tempat kering',
                            hintStyle: const TextStyle(color: Colors.white30),
                            enabledBorder: OutlineInputBorder(borderSide: const BorderSide(color: Colors.white24), borderRadius: BorderRadius.circular(10)),
                            focusedBorder: OutlineInputBorder(borderSide: const BorderSide(color: Colors.tealAccent), borderRadius: BorderRadius.circular(10)),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),

                  // Daftar Obat yang dipilih
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Daftar Obat',
                        style: TextStyle(color: Colors.tealAccent, fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      TextButton.icon(
                        onPressed: _showAddItemDialog,
                        icon: const Icon(Icons.add, size: 18, color: Colors.tealAccent),
                        label: const Text('Tambah Obat', style: TextStyle(color: Colors.tealAccent)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  
                  if (_selectedItems.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E293B),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
                      ),
                      child: Center(
                        child: Column(
                          children: [
                            Icon(Icons.medication_outlined, size: 48, color: Colors.white.withValues(alpha: 0.2)),
                            const SizedBox(height: 8),
                            const Text(
                              'Belum ada obat yang dimasukkan ke resep.',
                              style: TextStyle(color: Colors.white30, fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _selectedItems.length,
                      itemBuilder: (context, index) {
                        final item = _selectedItems[index];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1E293B),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: ListTile(
                            title: Text(item.medicineName, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                            subtitle: Text('Aturan: ${item.dosageInstruction}', style: const TextStyle(color: Colors.white70, fontSize: 12)),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text('${item.quantity} pcs', style: const TextStyle(color: Colors.tealAccent, fontWeight: FontWeight.bold)),
                                const SizedBox(width: 8),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                                  onPressed: () => _removeItem(index),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),

                  const SizedBox(height: 32),

                  // Kirim Resep Button
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.teal,
                        disabledBackgroundColor: Colors.teal.withValues(alpha: 0.5),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      onPressed: _isSubmitting ? null : _submitPrescription,
                      child: _isSubmitting
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text(
                              'KIRIM KE ANTREAN',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white),
                            ),
                    ),
                  )
                ],
              ),
            ),
    );
  }
}
