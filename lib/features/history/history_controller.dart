import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

// ── Model ─────────────────────────────────────────────
class WorkoutHistory {
  final String id;
  final String type;
  final DateTime date;
  final int duration;
  final int totalSets;
  final int totalVolume;
  final List<Map<String, dynamic>> exercises;

  WorkoutHistory({
    required this.id,
    required this.type,
    required this.date,
    required this.duration,
    required this.totalSets,
    required this.totalVolume,
    required this.exercises,
  });

  factory WorkoutHistory.fromDoc(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>? ?? {};

    DateTime date = DateTime.now();
    final ts = d['date'];
    if (ts is Timestamp) {
      date = ts.toDate();
    } else if (ts is String && ts.isNotEmpty) {
      date = DateTime.tryParse(ts) ?? DateTime.now();
    }

    List<Map<String, dynamic>> exercises = [];
    final rawEx = d['exercises'];
    if (rawEx is List) {
      exercises = rawEx
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    }

    return WorkoutHistory(
      id          : doc.id,
      type        : (d['type'] as String?)?.trim() ?? 'Push',
      date        : date,
      duration    : (d['duration'] as num?)?.toInt() ?? 0,
      totalSets   : (d['totalSets'] as num?)?.toInt() ?? 0,
      totalVolume : (d['totalVolume'] as num?)?.toInt() ?? 0,
      exercises   : exercises,
    );
  }

  String get durationFormatted {
    final m = duration ~/ 60;
    final s = duration % 60;
    if (m == 0) return '${s}s';
    return s == 0 ? '${m}m' : '${m}m ${s}s';
  }

  String get timeFormatted  => DateFormat('hh:mm a').format(date);
  String get dateFormatted  => DateFormat('EEE, dd MMM yyyy').format(date);
}

// ── Controller ────────────────────────────────────────
class HistoryController extends GetxController {
  final _firestore = FirebaseFirestore.instance;
  final _auth      = FirebaseAuth.instance;

  final RxList<WorkoutHistory> allWorkouts    = <WorkoutHistory>[].obs;
  final RxString               selectedFilter = 'All'.obs;
  final RxBool                 isLoading      = true.obs;
  final RxString               expandedId     = ''.obs;

  final List<String> filters = ['All', 'Push', 'Pull', 'Legs'];

  List<WorkoutHistory> get filtered {
    final list = selectedFilter.value == 'All'
        ? allWorkouts.toList()
        : allWorkouts.where((w) => w.type == selectedFilter.value).toList();
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  int get totalWorkouts => allWorkouts.length;
  int get totalVolume   => allWorkouts.fold(0, (s, w) => s + w.totalVolume);
  int get totalSets     => allWorkouts.fold(0, (s, w) => s + w.totalSets);

  @override
  void onInit() {
    super.onInit();
    loadHistory();
  }

  Future<void> loadHistory() async {
    isLoading.value = true;

    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      isLoading.value = false;
      return;
    }

    final collection = _firestore.collection('users/$uid/workouts');

    // ── Step 1: جيب من الـ cache فوراً (offline-first) ──
    try {
      final cacheSnap = await collection
          .get(const GetOptions(source: Source.cache));

      if (cacheSnap.docs.isNotEmpty) {
        _parseAndAssign(cacheSnap.docs);
        debugPrint('📱 Cache: ${cacheSnap.docs.length} workouts');
      }
    } catch (_) {
      // Cache فاضي — مش مشكلة
    }

    // بعد ما عرضنا الـ cache، وقّف الـ loading
    isLoading.value = false;

    // ── Step 2: حدّث من الـ server في الـ background ──
    _refreshFromServer(collection);
  }

  Future<void> _refreshFromServer(CollectionReference collection) async {
    try {
      final serverSnap = await collection
          .get(const GetOptions(source: Source.server))
          .timeout(const Duration(seconds: 10));

      _parseAndAssign(serverSnap.docs);
      debugPrint('☁️ Server: ${serverSnap.docs.length} workouts');
    } catch (e) {
      debugPrint('⚠️ Server refresh failed (offline?): $e');
      // مش مشكلة — الـ cache اتعرض فعلاً
    }
  }

  void _parseAndAssign(List<DocumentSnapshot> docs) {
    final list = <WorkoutHistory>[];
    for (final doc in docs) {
      try {
        list.add(WorkoutHistory.fromDoc(doc));
      } catch (_) {}
    }
    list.sort((a, b) => b.date.compareTo(a.date));
    allWorkouts.assignAll(list);
  }

  // ── Pull-to-refresh ───────────────────────────────────
  Future<void> refresh() => loadHistory();

  void toggleExpand(String id) =>
      expandedId.value = expandedId.value == id ? '' : id;

  bool isExpanded(String id) => expandedId.value == id;

  Future<void> deleteWorkout(String id) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;
    try {
      await _firestore
          .collection('users/$uid/workouts')
          .doc(id)
          .delete()
          .timeout(const Duration(seconds: 5));
      allWorkouts.removeWhere((w) => w.id == id);
    } catch (e) {
      debugPrint('❌ Delete error: $e');
    }
  }
}