class User {
  final int id;
  final String username;
  final String name;
  final String role;

  User({
    required this.id,
    required this.username,
    required this.name,
    required this.role,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? 0,
      username: json['username'] ?? '',
      name: json['name'] ?? '',
      role: json['role'] ?? 'pasien',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'name': name,
      'role': role,
    };
  }
}

class Medicine {
  final int id;
  final String name;
  final int stock;
  final String unit;
  final String dosage;
  final String description;

  Medicine({
    required this.id,
    required this.name,
    required this.stock,
    required this.unit,
    required this.dosage,
    required this.description,
  });

  factory Medicine.fromJson(Map<String, dynamic> json) {
    return Medicine(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      stock: json['stock'] ?? 0,
      unit: json['unit'] ?? 'Tablet',
      dosage: json['dosage'] ?? '',
      description: json['description'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'stock': stock,
      'unit': unit,
      'dosage': dosage,
      'description': description,
    };
  }
}

class Prescription {
  final int id;
  final int patientId;
  final String patientName;
  final String date;
  final String status; // 'Antri', 'Diproses', 'Siap Diambil', 'Selesai'
  final String notes;
  final List<PrescriptionItem> items;

  Prescription({
    required this.id,
    required this.patientId,
    required this.patientName,
    required this.date,
    required this.status,
    required this.notes,
    required this.items,
  });

  factory Prescription.fromJson(Map<String, dynamic> json) {
    var list = json['items'] as List? ?? [];
    List<PrescriptionItem> itemsList = list.map((i) => PrescriptionItem.fromJson(i)).toList();

    return Prescription(
      id: json['id'] ?? 0,
      patientId: json['patient_id'] ?? 0,
      patientName: json['patient_name'] ?? '',
      date: json['date'] ?? '',
      status: json['status'] ?? 'Antri',
      notes: json['notes'] ?? '',
      items: itemsList,
    );
  }
}

class PrescriptionItem {
  final int? id;
  final int? prescriptionId;
  final int medicineId;
  final String medicineName;
  final int quantity;
  final String dosageInstruction;

  PrescriptionItem({
    this.id,
    this.prescriptionId,
    required this.medicineId,
    required this.medicineName,
    required this.quantity,
    required this.dosageInstruction,
  });

  factory PrescriptionItem.fromJson(Map<String, dynamic> json) {
    return PrescriptionItem(
      id: json['id'],
      prescriptionId: json['prescription_id'],
      medicineId: json['medicine_id'] ?? 0,
      medicineName: json['medicine_name'] ?? '',
      quantity: json['quantity'] ?? 0,
      dosageInstruction: json['dosage_instruction'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'medicine_id': medicineId,
      'medicine_name': medicineName,
      'quantity': quantity,
      'dosage_instruction': dosageInstruction,
    };
  }
}
