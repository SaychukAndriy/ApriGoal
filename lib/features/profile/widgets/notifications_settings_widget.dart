import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/notification_prefs_keys.dart';
import '../../../core/services/notification_service.dart';
import '../../../l10n/l10n_ext.dart';

class NotificationsSettingsWidget extends StatefulWidget {
  const NotificationsSettingsWidget({super.key});

  @override
  State<NotificationsSettingsWidget> createState() =>
      _NotificationsSettingsWidgetState();
}

class _NotificationsSettingsWidgetState extends State<NotificationsSettingsWidget> {
  TimeOfDay _water = const TimeOfDay(hour: 10, minute: 0);
  TimeOfDay _workout = const TimeOfDay(hour: 18, minute: 0);
  bool _waterEnabled = true;
  bool _workoutEnabled = true;
  bool _weight = true;
  bool _loading = true;
  bool _testAck = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _water = TimeOfDay(
        hour: p.getInt(NotificationPrefsKeys.waterHour) ?? 10,
        minute: p.getInt(NotificationPrefsKeys.waterMinute) ?? 0,
      );
      _workout = TimeOfDay(
        hour: p.getInt(NotificationPrefsKeys.workoutHour) ?? 18,
        minute: p.getInt(NotificationPrefsKeys.workoutMinute) ?? 0,
      );
      _weight = p.getBool(NotificationPrefsKeys.weightEnabled) ?? true;
      _waterEnabled = p.getBool(NotificationPrefsKeys.waterEnabled) ?? true;
      _workoutEnabled = p.getBool(NotificationPrefsKeys.workoutEnabled) ?? true;
      _loading = false;
    });
  }

  Future<void> _save() async {
    final p = await SharedPreferences.getInstance();
    await p.setInt(NotificationPrefsKeys.waterHour, _water.hour);
    await p.setInt(NotificationPrefsKeys.waterMinute, _water.minute);
    await p.setInt(NotificationPrefsKeys.workoutHour, _workout.hour);
    await p.setInt(NotificationPrefsKeys.workoutMinute, _workout.minute);
    await p.setBool(NotificationPrefsKeys.weightEnabled, _weight);
    await p.setBool(NotificationPrefsKeys.waterEnabled, _waterEnabled);
    await p.setBool(NotificationPrefsKeys.workoutEnabled, _workoutEnabled);
    await NotificationService.instance.applySavedSchedules(p);
  }

  String _fmt(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  Future<void> _debugTest() async {
    final p = await SharedPreferences.getInstance();
    await NotificationService.instance
        .scheduleDebugTestNotificationIn5Seconds(p);
    if (!mounted) return;
    setState(() => _testAck = true);
    await Future<void>.delayed(const Duration(seconds: 2));
    if (mounted) setState(() => _testAck = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (_loading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SwitchListTile(
          title: Text(l10n.notificationsWaterReminder),
          value: _waterEnabled,
          onChanged: (v) async {
            setState(() => _waterEnabled = v);
            await _save();
          },
        ),
        ListTile(
          title: Text(l10n.notificationsWaterTime),
          subtitle: Text(l10n.notificationsDailyAt(_fmt(_water))),
          enabled: _waterEnabled,
          onTap: !_waterEnabled
              ? null
              : () async {
                  final t = await showTimePicker(
                    context: context,
                    initialTime: _water,
                  );
                  if (t != null) {
                    setState(() => _water = t);
                    await _save();
                  }
                },
        ),
        SwitchListTile(
          title: Text(l10n.notificationsWorkoutReminder),
          value: _workoutEnabled,
          onChanged: (v) async {
            setState(() => _workoutEnabled = v);
            await _save();
          },
        ),
        ListTile(
          title: Text(l10n.notificationsWorkoutTime),
          subtitle: Text(l10n.notificationsDailyAt(_fmt(_workout))),
          enabled: _workoutEnabled,
          onTap: !_workoutEnabled
              ? null
              : () async {
                  final t = await showTimePicker(
                    context: context,
                    initialTime: _workout,
                  );
                  if (t != null) {
                    setState(() => _workout = t);
                    await _save();
                  }
                },
        ),
        SwitchListTile(
          title: Text(l10n.notificationsWeightMonday),
          value: _weight,
          onChanged: (v) async {
            setState(() => _weight = v);
            await _save();
          },
        ),
        if (kDebugMode)
          OutlinedButton(
            onPressed: _debugTest,
            child: Text(
              _testAck
                  ? l10n.notificationsTestSent
                  : l10n.notificationsTestButton,
            ),
          ),
      ],
    );
  }
}
