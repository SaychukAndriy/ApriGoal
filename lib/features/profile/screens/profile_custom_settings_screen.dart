import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme.dart';
import '../../../l10n/l10n_ext.dart';
import '../../dashboard/bloc/dashboard_bloc.dart';

class ProfileCustomSettingsScreen extends StatefulWidget {
  const ProfileCustomSettingsScreen({super.key});

  @override
  State<ProfileCustomSettingsScreen> createState() =>
      _ProfileCustomSettingsScreenState();
}

class _ProfileCustomSettingsScreenState
    extends State<ProfileCustomSettingsScreen> {
  final _kcalCtrl = TextEditingController();
  final _waterCtrl = TextEditingController();
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final u = FirebaseAuth.instance.currentUser;
    if (u == null) return;
    setState(() => _loading = true);
    try {
      final snap =
          await FirebaseFirestore.instance.collection('users').doc(u.uid).get();
      final d = snap.data() ?? {};
      final kcal = (d['dailyCalories'] as num?)?.round() ?? 2000;
      final water = (d['waterGoalMl'] as num?)?.round() ?? 2000;
      _kcalCtrl.text = '$kcal';
      _waterCtrl.text = '$water';
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _kcalCtrl.dispose();
    _waterCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    final u = FirebaseAuth.instance.currentUser;
    if (u == null) return;
    final kcal = int.tryParse(_kcalCtrl.text.trim());
    final water = int.tryParse(_waterCtrl.text.trim());
    if (kcal == null || kcal < 800 || kcal > 8000) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.profileCustomKcalValidation)),
      );
      return;
    }
    if (water == null || water < 500 || water > 6000) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.profileCustomWaterValidation)),
      );
      return;
    }
    setState(() => _saving = true);
    try {
      await FirebaseFirestore.instance.collection('users').doc(u.uid).set(
        {
          'dailyCalories': kcal,
          'waterGoalMl': water,
          'targetProteinG': (kcal * 0.30 / 4).round(),
          'targetFatG': (kcal * 0.30 / 9).round(),
          'targetCarbsG': (kcal * 0.40 / 4).round(),
          'updatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
      if (mounted) {
        context.read<DashboardBloc>().add(DashboardLoadRequested());
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.profileCustomSaved)),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$e')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (_loading) {
      return Scaffold(
        backgroundColor: ApriGoalColors.background,
        appBar: AppBar(title: Text(l10n.profileCustomSettingsTitle)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    return Scaffold(
      backgroundColor: ApriGoalColors.background,
      appBar: AppBar(
        title: Text(l10n.profileCustomSettingsTitle),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
        children: [
          TextField(
            controller: _kcalCtrl,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: l10n.profileCustomKcalLabel,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _waterCtrl,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: l10n.profileCustomWaterLabel,
              border: const OutlineInputBorder(),
              helperText: l10n.profileCustomWaterHelper,
            ),
          ),
          const SizedBox(height: 28),
          FilledButton(
            onPressed: _saving ? null : _save,
            child: _saving
                ? const SizedBox(
                    height: 22,
                    width: 22,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(l10n.profileCustomSave),
          ),
        ],
      ),
    );
  }
}
