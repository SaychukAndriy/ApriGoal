import '../../../core/l10n_codes.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/food_item_model.dart';

class FavouriteFoodsRepository {
  FavouriteFoodsRepository({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  static String docIdForFood(String foodId) =>
      foodId.replaceAll('/', '_').replaceAll('.', '_');

  final FirebaseFirestore _db;

  String _uid() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) throw StateError(kUserNotAuthorizedCode);
    return uid;
  }

  CollectionReference<Map<String, dynamic>> _col(String uid) =>
      _db.collection('users').doc(uid).collection('favouriteFoods');

  Future<Set<String>> loadFavouriteIds() async {
    final uid = _uid();
    final snap = await _col(uid).get();
    return {for (final d in snap.docs) d.id};
  }

  Future<List<FoodItemModel>> loadFavouriteItems() async {
    final uid = _uid();
    final snap = await _col(uid).get();
    final out = <FoodItemModel>[];
    for (final d in snap.docs) {
      final m = d.data();
      if (m.isEmpty) continue;
      try {
        out.add(FoodItemModel.fromFirestoreMap(m));
      } on Object {
        continue;
      }
    }
    return out;
  }

  Future<bool> isFavourite(String foodId) async {
    final uid = _uid();
    final doc = await _col(uid).doc(docIdForFood(foodId)).get();
    return doc.exists;
  }

  Future<void> setFavourite(FoodItemModel item, bool value) async {
    final uid = _uid();
    final id = docIdForFood(item.id);
    final ref = _col(uid).doc(id);
    if (value) {
      await ref.set(item.toFirestoreMap(), SetOptions(merge: true));
    } else {
      await ref.delete();
    }
  }
}
