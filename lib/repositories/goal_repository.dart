import '../models/goal_model.dart';
import '../services/firestore_service.dart';

/// Reads and saves the user's personal goals.
class GoalRepository {
  GoalRepository({FirestoreService? firestoreService})
      : _firestoreService = firestoreService ?? FirestoreService();

  final FirestoreService _firestoreService;

  Stream<GoalModel> watchGoals(String uid) => _firestoreService.watchGoals(uid);

  void saveGoals(String uid, GoalModel goals) {
    _firestoreService.saveGoals(uid, goals);
  }
}