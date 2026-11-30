import '../../../core/l10n_codes.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/goal_model.dart';

class GoalsRepository {
  GoalsRepository({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  String _uid() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) throw StateError(kUserNotAuthorizedCode);
    return uid;
  }

  CollectionReference<Map<String, dynamic>> _itemsCol(String uid) {
    return _db.collection('goals').doc(uid).collection('items');
  }

  Future<void> addGoal(GoalModel goal) async {
    final uid = _uid();
    final ref = _itemsCol(uid).doc();
    final withId = GoalModel(
      id: ref.id,
      title: goal.title,
      description: goal.description,
      targetValue: goal.targetValue,
      currentValue: goal.currentValue,
      unit: goal.unit,
      deadline: goal.deadline,
      createdAt: goal.createdAt,
      isCompleted: goal.isCompleted,
      goalType: goal.goalType,
    );
    await ref.set(withId.toFirestore());
  }

  Future<List<GoalModel>> getGoals() async {
    final uid = _uid();
    final snap = await _itemsCol(uid).get();
    final list = snap.docs
        .map((d) => GoalModel.fromFirestore(d.id, d.data()))
        .toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  Future<void> updateGoalProgress(String goalId, double currentValue) async {
    final uid = _uid();
    await _itemsCol(uid).doc(goalId).update({'currentValue': currentValue});
  }

  Future<void> completeGoal(String goalId) async {
    final uid = _uid();
    final ref = _itemsCol(uid).doc(goalId);
    final snap = await ref.get();
    final t = (snap.data()?['targetValue'] as num?)?.toDouble() ?? 0;
    await ref.update({
      'isCompleted': true,
      'currentValue': t,
    });
  }

  Future<void> deleteGoal(String goalId) async {
    final uid = _uid();
    await _itemsCol(uid).doc(goalId).delete();
  }
}
