import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/eco_activity.dart';

class ActivityService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'activities';

  // CREATE
  Future<void> addActivity(EcoActivity activity) async {
    await _firestore.collection(_collection).add(activity.toMap());
  }

  // READ - stream for real-time updates
  Stream<List<EcoActivity>> getActivities(String userId) {
    return _firestore
        .collection(_collection)
        .where('userId', isEqualTo: userId)
        .orderBy('date', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => EcoActivity.fromMap(doc.data(), doc.id))
            .toList());
  }

  // READ by type
  Stream<List<EcoActivity>> getActivitiesByType(
      String userId, ActivityType type) {
    return _firestore
        .collection(_collection)
        .where('userId', isEqualTo: userId)
        .where('type', isEqualTo: type.name)
        .orderBy('date', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => EcoActivity.fromMap(doc.data(), doc.id))
            .toList());
  }

  // UPDATE
  Future<void> updateActivity(EcoActivity activity) async {
    await _firestore
        .collection(_collection)
        .doc(activity.id)
        .update(activity.toMap());
  }

  // DELETE
  Future<void> deleteActivity(String activityId) async {
    await _firestore.collection(_collection).doc(activityId).delete();
  }

  // Get summary stats
  Future<Map<String, double>> getSummary(String userId) async {
    final snap = await _firestore
        .collection(_collection)
        .where('userId', isEqualTo: userId)
        .get();

    double carbon = 0, energy = 0, waste = 0;
    for (var doc in snap.docs) {
      final activity = EcoActivity.fromMap(doc.data(), doc.id);
      switch (activity.type) {
        case ActivityType.carbon:
          carbon += activity.amount;
          break;
        case ActivityType.energy:
          energy += activity.amount;
          break;
        case ActivityType.waste:
          waste += activity.amount;
          break;
      }
    }
    return {'carbon': carbon, 'energy': energy, 'waste': waste};
  }
}

