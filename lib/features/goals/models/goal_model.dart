import 'package:cloud_firestore/cloud_firestore.dart';

enum GoalType { weight, calories, workout, water, custom }

class GoalModel {
  GoalModel({
    required this.id,
    required this.title,
    required this.description,
    required this.targetValue,
    required this.currentValue,
    required this.unit,
    required this.deadline,
    required this.createdAt,
    required this.isCompleted,
    required this.goalType,
  });

  final String id;
  final String title;
  final String description;
  final double targetValue;
  final double currentValue;
  final String unit;
  final DateTime deadline;
  final DateTime createdAt;
  final bool isCompleted;
  final GoalType goalType;

  double get progress =>
      targetValue <= 0 ? 0 : (currentValue / targetValue).clamp(0.0, 1.0);

  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'description': description,
      'targetValue': targetValue,
      'currentValue': currentValue,
      'unit': unit,
      'deadline': Timestamp.fromDate(deadline),
      'createdAt': Timestamp.fromDate(createdAt),
      'isCompleted': isCompleted,
      'goalType': goalType.name,
    };
  }

  static GoalModel fromFirestore(String id, Map<String, dynamic> data) {
    DateTime tsToDt(dynamic v) {
      if (v is Timestamp) return v.toDate();
      return DateTime.now();
    }

    return GoalModel(
      id: id,
      title: (data['title'] as String?) ?? '',
      description: (data['description'] as String?) ?? '',
      targetValue: (data['targetValue'] as num?)?.toDouble() ?? 0,
      currentValue: (data['currentValue'] as num?)?.toDouble() ?? 0,
      unit: (data['unit'] as String?) ?? '',
      deadline: tsToDt(data['deadline']),
      createdAt: tsToDt(data['createdAt']),
      isCompleted: data['isCompleted'] as bool? ?? false,
      goalType: GoalType.values.firstWhere(
        (e) => e.name == (data['goalType'] as String? ?? 'custom'),
        orElse: () => GoalType.custom,
      ),
    );
  }

  GoalModel copyWith({
    String? id,
    double? currentValue,
    bool? isCompleted,
  }) {
    return GoalModel(
      id: id ?? this.id,
      title: title,
      description: description,
      targetValue: targetValue,
      currentValue: currentValue ?? this.currentValue,
      unit: unit,
      deadline: deadline,
      createdAt: createdAt,
      isCompleted: isCompleted ?? this.isCompleted,
      goalType: goalType,
    );
  }
}
