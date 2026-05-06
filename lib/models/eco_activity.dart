import 'package:cloud_firestore/cloud_firestore.dart';

enum ActivityType { carbon, energy, waste }

class EcoActivity {
  final String? id;
  final String userId;
  final ActivityType type;
  final String title;
  final double amount;
  final String unit;
  final String note;
  final DateTime date;

  EcoActivity({
    this.id,
    required this.userId,
    required this.type,
    required this.title,
    required this.amount,
    required this.unit,
    required this.note,
    required this.date,
  });

  String get typeLabel {
    switch (type) {
      case ActivityType.carbon:
        return 'Carbon';
      case ActivityType.energy:
        return 'Energy';
      case ActivityType.waste:
        return 'Waste';
    }
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'type': type.name,
      'title': title,
      'amount': amount,
      'unit': unit,
      'note': note,
      'date': Timestamp.fromDate(date),
    };
  }

  factory EcoActivity.fromMap(Map<String, dynamic> map, String docId) {
    return EcoActivity(
      id: docId,
      userId: map['userId'] ?? '',
      type: ActivityType.values.firstWhere(
        (e) => e.name == map['type'],
        orElse: () => ActivityType.carbon,
      ),
      title: map['title'] ?? '',
      amount: (map['amount'] ?? 0).toDouble(),
      unit: map['unit'] ?? '',
      note: map['note'] ?? '',
      date: (map['date'] as Timestamp).toDate(),
    );
  }
}
