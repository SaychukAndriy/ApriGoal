/// Ключі SharedPreferences для нагадувань і совместимість зі старими іменами.
abstract final class NotificationPrefsKeys {
  static const waterEnabled = 'notif_water_enabled';
  static const waterHour = 'notif_water_hour';
  static const waterMinute = 'notif_water_minute';

  static const workoutEnabled = 'notif_workout_enabled';
  static const workoutHour = 'notif_workout_hour';
  static const workoutMinute = 'notif_workout_minute';

  static const weightEnabled = 'notif_weight_enabled';

  /// Legacy (міграція з попередньої версії)
  static const legacyWaterHour = 'notif_water_hour';
}
