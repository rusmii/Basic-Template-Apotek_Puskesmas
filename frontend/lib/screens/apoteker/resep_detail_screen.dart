import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../models/models.dart';

class ResepDetailScreen extends StatefulWidget {
  final Prescription prescription;
  final bool isApoteker;

  const ResepDetailScreen({
    Key? key,
    required this.prescription,
    required this.isApoteker,
  }) : super(key: key);

  @override
  State<ResepDetailScreen> createState() => _ResepDetailScreenState();
}

class _ResepDetailScreenState extends State<ResepDetailScreen> {
  late String _currentStatus;
  bool _isUpdating = false;

  @override
  void initState() {
    super.initState();
    _currentStatus = widget.prescription.status;
  }

  Future<void> _updateStatus(String newStatus) async {
    setState(() {
      _isUpdating = true;
    });

    try {
      await ApiService.updatePrescriptionStatus(widget.prescription.id, newStatus);
      setState(() {
        _currentStatus = newStatus;
        _isUpdating = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Status resep berhasil diubah menjadi: $newStatus'),
          backgroundColor: Colors.teal,
        ),
      );
    } catch (e) {
      setState(() {
        _isUpdating = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceAll('Exception: ', '')),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Antri':
        return Colors.amber;
      case 'Diproses':
        return Colors.blue;
      case 'Siap Diambil':
        return Colors.tealAccent;
      case 'Selesai':
        return Colors.white38;
      default:
        return Colors.grey;
    }
  }

  int _getStatusStep(String status) {
    switch (status) {
      case 'Antri':
        return 0;
      case 'Diproses':
        return 1;
      case 'Siap Diambil':
        return 2;
      case 'Selesai':
        return 3;
      default:
        return 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = _getStatusColor(_currentStatus);
    final currentStep = _getStatusStep(_currentStatus);
    
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E293B),
        title: const Text('Detail Resep', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Resep Card Header
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF1E293B),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white.withOpacity(0.05)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'RESEP #${widget.prescription.id}',
                        style: const TextStyle(color: Colors.tealAccent, fontWeight: FontWeight.bold, fontSize: 13, letterSpacing: 1.0),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: statusColor.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: statusColor.withOpacity(0.5)),
                        ),
                        child: Text(
                          _currentStatus.toUpperCase(),
                          style: TextStyle(color: statusColor, fontSize: 11, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    widget.prescription.patientName,
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.calendar_today, size: 13, color: Colors.white.withOpacity(0.5)),
                      const SizedBox(width: 6),
                      Text(
                        widget.prescription.date,
                        style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 12),
                      ),
                    ],
                  ),
                  if (widget.prescription.notes.isNotEmpty) ...[
                    const Divider(color: Colors.white10, height: 24),
                    const Text('Petunjuk:', style: TextStyle(color: Colors.white38, fontSize: 11)),
                    const SizedBox(height: 4),
                    Text(
                      widget.prescription.notes,
                      style: const TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Stepper Visualisasi Status (Timeline)
            const Text(
              'Status Proses Resep',
              style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF1E293B),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildTimelineStep('Antri', Icons.assignment, currentStep >= 0),
                  _buildTimelineDivider(currentStep >= 1),
                  _buildTimelineStep('Proses', Icons.sync, currentStep >= 1),
                  _buildTimelineDivider(currentStep >= 2),
                  _buildTimelineStep('Siap', Icons.assignment_turned_in, currentStep >= 2),
                  _buildTimelineDivider(currentStep >= 3),
                  _buildTimelineStep('Selesai', Icons.check_circle, currentStep >= 3),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Daftar Item Obat
            const Text(
              'Rincian Obat',
              style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: widget.prescription.items.length,
              itemBuilder: (context, index) {
                final item = widget.prescription.items[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E293B),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.teal.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.medication, color: Colors.tealAccent, size: 20),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.medicineName,
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Aturan: ${item.dosageInstruction}',
                              style: const TextStyle(color: Colors.white70, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '${item.quantity} pcs',
                        style: const TextStyle(color: Colors.tealAccent, fontWeight: FontWeight.bold, fontSize: 14),
                      )
                    ],
                  ),
                );
              },
            ),
            
            const SizedBox(height: 32),

            // Control panel for Apoteker
            if (widget.isApoteker) ...[
              const Text(
                'Tindakan Apoteker',
                style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              if (_isUpdating)
                const Center(child: CircularProgressIndicator(color: Colors.tealAccent))
              else
                Column(
                  children: [
                    if (_currentStatus == 'Antri')
                      _buildActionButton(
                        label: 'MULAI PROSES RACIK OBAT',
                        icon: Icons.sync,
                        color: Colors.blue,
                        onPressed: () => _updateStatus('Diproses'),
                      ),
                    if (_currentStatus == 'Diproses')
                      _buildActionButton(
                        label: 'TANDAI SIAP DIAMBIL',
                        icon: Icons.assignment_turned_in,
                        color: Colors.teal,
                        onPressed: () => _updateStatus('Siap Diambil'),
                      ),
                    if (_currentStatus == 'Siap Diambil')
                      _buildActionButton(
                        label: 'SELESAIKAN (OBAT SUDAH DIAMBIL)',
                        icon: Icons.check_circle,
                        color: Colors.green,
                        onPressed: () => _updateStatus('Selesai'),
                      ),
                    if (_currentStatus == 'Selesai')
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.done_all, color: Colors.greenAccent),
                            SizedBox(width: 8),
                            Text(
                              'Resep ini telah selesai diproses.',
                              style: TextStyle(color: Colors.white60, fontSize: 13, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildTimelineStep(String label, IconData icon, bool isActive) {
    final activeColor = Colors.tealAccent;
    final inactiveColor = Colors.white24;
    
    return Column(
      children: [
        Icon(icon, color: isActive ? activeColor : inactiveColor, size: 24),
        const SizedBox(height: 6),
        Text(
          label,
          style: TextStyle(
            color: isActive ? Colors.white : Colors.white24,
            fontSize: 11,
            fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ],
    );
  }

  Widget _buildTimelineDivider(bool isActive) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 16.0),
        child: Divider(
          color: isActive ? Colors.tealAccent.withOpacity(0.8) : Colors.white12,
          thickness: 2,
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 4,
        ),
        onPressed: onPressed,
        icon: Icon(icon),
        label: Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.0),
        ),
      ),
    );
  }
}
