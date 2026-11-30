import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../../core/theme.dart';
import '../../../l10n/l10n_ext.dart';

/// Редагування імені, email (лише перегляд), аватар з ініціалами.
class ProfileEditScreen extends StatefulWidget {
  const ProfileEditScreen({super.key});

  @override
  State<ProfileEditScreen> createState() => _ProfileEditScreenState();
}

class _ProfileEditScreenState extends State<ProfileEditScreen> {
  final _nameCtrl = TextEditingController();
  bool _loading = true;
  bool _saving = false;
  String _email = '';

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
      final d = snap.data();
      final fromFs = d?['displayName'] as String?;
      _nameCtrl.text = (fromFs?.trim().isNotEmpty == true)
          ? fromFs!.trim()
          : (u.displayName ?? '').trim();
      if (_nameCtrl.text.isEmpty) {
        _nameCtrl.text = u.email?.split('@').first ?? '';
      }
      _email = u.email ?? '';
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  String get _initial {
    final n = _nameCtrl.text.trim();
    if (n.isNotEmpty) return n[0].toUpperCase();
    if (_email.isNotEmpty) return _email[0].toUpperCase();
    return '?';
  }

  Future<void> _save() async {
    final u = FirebaseAuth.instance.currentUser;
    if (u == null) return;
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) return;
    setState(() => _saving = true);
    try {
      await u.updateDisplayName(name);
      await FirebaseFirestore.instance.collection('users').doc(u.uid).set(
        {
          'displayName': name,
          'updatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.profileEditSaved)),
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
        appBar: AppBar(title: Text(l10n.profileEditTitle)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final hues = [
      const Color(0xFF2D5A27),
      const Color(0xFFC8541A),
      const Color(0xFF3A5A8C),
    ];
    final avatarBg = hues[_initial.codeUnitAt(0) % hues.length];

    return Scaffold(
      backgroundColor: ApriGoalColors.background,
      appBar: AppBar(
        title: Text(l10n.profileEditTitle),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
        children: [
          Center(
            child: CircleAvatar(
              radius: 48,
              backgroundColor: avatarBg,
              child: Text(
                _initial,
                style: const TextStyle(
                  fontSize: 36,
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          const SizedBox(height: 28),
          TextField(
            controller: _nameCtrl,
            onChanged: (_) => setState(() {}),
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              labelText: l10n.profileEditNameLabel,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          InputDecorator(
            decoration: InputDecoration(
              labelText: l10n.profileEditEmailLabel,
              border: const OutlineInputBorder(),
              helperText: l10n.profileEditEmailHelper,
            ),
            child: Text(
              _email,
              style: const TextStyle(fontSize: 16),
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
                : Text(l10n.profileEditSave),
          ),
        ],
      ),
    );
  }
}
