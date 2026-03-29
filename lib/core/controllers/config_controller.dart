import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import '../constants/default_exercises.dart';

// ── Model ─────────────────────────────────────────────
class WorkoutDay {
  final String id;
  String name;
  String colorHex;
  List<String> exercises;
  bool isDefault;

  WorkoutDay({
    required this.id,
    required this.name,
    required this.colorHex,
    required this.exercises,
    this.isDefault = false,
  });

  Map<String, dynamic> toMap() => {
        'id': id, 'name': name, 'colorHex': colorHex,
        'exercises': exercises, 'isDefault': isDefault,
      };

  factory WorkoutDay.fromMap(Map<String, dynamic> m) => WorkoutDay(
        id:        m['id'] as String? ?? '',
        name:      m['name'] as String? ?? '',
        colorHex:  m['colorHex'] as String? ?? '#FF2D55',
        exercises: List<String>.from(m['exercises'] ?? []),
        isDefault: m['isDefault'] as bool? ?? false,
      );

  static List<WorkoutDay> get defaults => [
        WorkoutDay(
          id: 'push', name: 'Push', colorHex: '#FF2D55',
          exercises: List<String>.from(
              DefaultExercises.allExercises['Push'] ?? []),
          isDefault: true,
        ),
        WorkoutDay(
          id: 'pull', name: 'Pull', colorHex: '#00BFFF',
          exercises: List<String>.from(
              DefaultExercises.allExercises['Pull'] ?? []),
          isDefault: true,
        ),
        WorkoutDay(
          id: 'legs', name: 'Legs', colorHex: '#00FF7F',
          exercises: List<String>.from(
              DefaultExercises.allExercises['Legs'] ?? []),
          isDefault: true,
        ),
      ];
}

// ── Controller ────────────────────────────────────────
class ConfigController extends GetxController {
  static ConfigController get to => Get.find();

  final _firestore = FirebaseFirestore.instance;
  final _auth      = FirebaseAuth.instance;

  final RxList<WorkoutDay> days      = <WorkoutDay>[].obs;
  final RxBool             isLoading = true.obs;

  static const List<String> colorPalette = [
    '#FF2D55', '#00BFFF', '#00FF7F', '#FF9500',
    '#AF52DE', '#FF3B30', '#30D158', '#64D2FF',
    '#FFD60A', '#FF6B6B',
  ];

  String? get _uid => _auth.currentUser?.uid;

  @override
  void onInit() {
    super.onInit();
    // عرض الـ defaults فوراً بدون انتظار
    days.assignAll(WorkoutDay.defaults);
    isLoading.value = false;
    // بعدين نحمّل من Firestore في الـ background
    _loadFromFirestore();
  }

  Future<void> _loadFromFirestore() async {
    final uid = _uid;
    if (uid == null) return;

    try {
      // Cache أولاً
      QuerySnapshot? snap;
      try {
        snap = await _firestore
            .collection('users/$uid/config/days/items')
            .get(const GetOptions(source: Source.cache));
      } catch (_) {}

      // لو الـ cache فاضي — جيب من الـ server
      if (snap == null || snap.docs.isEmpty) {
        snap = await _firestore
            .collection('users/$uid/config/days/items')
            .get(const GetOptions(source: Source.server))
            .timeout(const Duration(seconds: 8));
      }

      if (snap.docs.isNotEmpty) {
        // في Firestore — حمّل منه
        final loaded = snap.docs
            .map((d) => WorkoutDay.fromMap(
                Map<String, dynamic>.from(d.data() as Map)))
            .toList();
        loaded.sort((a, b) {
          // Default days أولاً
          if (a.isDefault && !b.isDefault) return -1;
          if (!a.isDefault && b.isDefault) return 1;
          return 0;
        });
        days.assignAll(loaded);
        debugPrint('[Config] Loaded ${loaded.length} days from Firestore');
      } else {
        // مش موجود — save الـ defaults
        await _saveAll();
        debugPrint('[Config] Saved defaults to Firestore');
      }
    } catch (e) {
      debugPrint('[Config] Load error (using defaults): $e');
      // فضّل على الـ defaults
    }
  }

  // ── Save all days ─────────────────────────────────────
  Future<void> _saveAll() async {
    final uid = _uid;
    if (uid == null) return;
    try {
      final batch = _firestore.batch();
      final col   = _firestore.collection('users/$uid/config/days/items');

      // امسح القديم وارفع الجديد
      final old = await col.get(const GetOptions(source: Source.server))
          .timeout(const Duration(seconds: 5));
      for (final doc in old.docs) {
        batch.delete(doc.reference);
      }
      for (final day in days) {
        batch.set(col.doc(day.id), day.toMap());
      }
      await batch.commit();
    } catch (e) {
      debugPrint('[Config] Save error: $e');
    }
  }

  // ── Public methods ────────────────────────────────────

  Future<void> addDay(String name, String colorHex) async {
    if (name.trim().isEmpty) return;
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    days.add(WorkoutDay(
        id: id, name: name.trim(), colorHex: colorHex, exercises: []));
    _saveAll();
  }

  Future<void> deleteDay(String id) async {
    days.removeWhere((d) => d.id == id);
    final uid = _uid;
    if (uid == null) return;
    try {
      await _firestore
          .collection('users/$uid/config/days/items')
          .doc(id)
          .delete();
    } catch (_) {}
  }

  Future<void> renameDay(String id, String newName) async {
    final d = days.firstWhereOrNull((d) => d.id == id);
    if (d == null || newName.trim().isEmpty) return;
    d.name = newName.trim();
    days.refresh();
    _saveDay(d);
  }

  Future<void> addExercise(String dayId, String exercise) async {
    if (exercise.trim().isEmpty) return;
    final d = days.firstWhereOrNull((d) => d.id == dayId);
    if (d == null) return;
    if (!d.exercises.contains(exercise.trim())) {
      d.exercises.add(exercise.trim());
      days.refresh();
      _saveDay(d);
    }
  }

  Future<void> renameExercise(
      String dayId, String oldName, String newName) async {
    if (newName.trim().isEmpty) return;
    final d = days.firstWhereOrNull((d) => d.id == dayId);
    if (d == null) return;
    final i = d.exercises.indexOf(oldName);
    if (i != -1) {
      d.exercises[i] = newName.trim();
      days.refresh();
      _saveDay(d);
    }
  }

  Future<void> deleteExercise(String dayId, String exercise) async {
    final d = days.firstWhereOrNull((d) => d.id == dayId);
    if (d == null) return;
    d.exercises.remove(exercise);
    days.refresh();
    _saveDay(d);
  }

  Future<void> _saveDay(WorkoutDay day) async {
    final uid = _uid;
    if (uid == null) return;
    try {
      await _firestore
          .collection('users/$uid/config/days/items')
          .doc(day.id)
          .set(day.toMap());
    } catch (e) {
      debugPrint('[Config] Save day error: $e');
    }
  }

  WorkoutDay? getDay(String id) =>
      days.firstWhereOrNull((d) => d.id == id);
}