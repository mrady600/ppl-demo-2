import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

// ── Volume data point for chart ────────────────────────
class VolumePoint {
  final DateTime date;
  final int volume;
  VolumePoint(this.date, this.volume);
}

// ── Personal Record ────────────────────────────────────
class PersonalRecord {
  final String exercise;
  final double weight;
  final int reps;
  final DateTime date;
  PersonalRecord(
      {required this.exercise,
      required this.weight,
      required this.reps,
      required this.date});

  String get display => '${weight.toStringAsFixed(weight % 1 == 0 ? 0 : 1)}kg × $reps';
  String get dateStr => DateFormat('dd MMM').format(date);
}

// ── Controller ────────────────────────────────────────
class ProgressController extends GetxController {
  final _firestore = FirebaseFirestore.instance;
  final _auth      = FirebaseAuth.instance;

  // ── Stats ──────────────────────────────────────────
  final RxInt    totalWorkouts = 0.obs;
  final RxInt    totalVolume   = 0.obs;
  final RxInt    totalSets     = 0.obs;
  final RxInt    streakCount   = 0.obs;
  final RxInt    monthDays     = 0.obs;  // days trained this month

  // ── Chart ──────────────────────────────────────────
  final RxList<VolumePoint> volumeChart = <VolumePoint>[].obs;
  final RxString chartFilter = 'Week'.obs; // Week | Month | All
  final List<String> chartFilters = ['Week', 'Month', 'All'];

  // ── PPL ratio ──────────────────────────────────────
  final RxInt pushCount = 0.obs;
  final RxInt pullCount = 0.obs;
  final RxInt legsCount = 0.obs;

  // ── PRs ────────────────────────────────────────────
  final RxList<PersonalRecord> prs = <PersonalRecord>[].obs;

  final RxBool isLoading = true.obs;

  // Raw data
  final List<Map<String, dynamic>> _raw = [];

  @override
  void onInit() {
    super.onInit();
    _load();
    ever(chartFilter, (_) => _buildChart());
  }

  Future<void> _load() async {
    isLoading.value = true;
    final uid = _auth.currentUser?.uid;
    if (uid == null) { isLoading.value = false; return; }

    final col = _firestore.collection('users/$uid/workouts');

    // Cache first
    try {
      final cache = await col.get(const GetOptions(source: Source.cache));
      if (cache.docs.isNotEmpty) {
        _process(cache.docs);
      }
    } catch (_) {}

    isLoading.value = false;

    // Server in background
    try {
      final server = await col
          .get(const GetOptions(source: Source.server))
          .timeout(const Duration(seconds: 10));
      _process(server.docs);
    } catch (e) {
      debugPrint('Progress server error: $e');
    }
  }

  void _process(List<DocumentSnapshot> docs) {
    _raw.clear();

    int tWorkouts = 0, tVolume = 0, tSets = 0;
    int push = 0, pull = 0, legs = 0;
    final Map<String, PersonalRecord> prMap = {};
    final now = DateTime.now();
    final Set<String> workedDays = {};

    for (final doc in docs) {
      final d = doc.data() as Map<String, dynamic>? ?? {};

      // date
      DateTime date = now;
      final ts = d['date'];
      if (ts is Timestamp) date = ts.toDate();
      else if (ts is String) date = DateTime.tryParse(ts) ?? now;

      final type    = (d['type'] as String?) ?? 'Push';
      final volume  = (d['totalVolume'] as num?)?.toInt() ?? 0;
      final sets    = (d['totalSets'] as num?)?.toInt() ?? 0;

      tWorkouts++;
      tVolume += volume;
      tSets   += sets;

      // PPL count
      if (type == 'Push') push++;
      else if (type == 'Pull') pull++;
      else legs++;

      // Worked days
      final dayKey = DateFormat('yyyy-MM-dd').format(date);
      workedDays.add(dayKey);

      // Store for chart
      _raw.add({'date': date, 'volume': volume, 'type': type});

      // PRs — scan sets
      final exercises = d['exercises'] as List? ?? [];
      for (final ex in exercises) {
        if (ex is! Map) continue;
        final name = ex['name'] as String? ?? '';
        final sets2 = ex['sets'] as List? ?? [];
        for (final s in sets2) {
          if (s is! Map) continue;
          final w = double.tryParse(s['weight']?.toString() ?? '') ?? 0;
          final r = int.tryParse(s['reps']?.toString() ?? '') ?? 0;
          if (w <= 0 || r <= 0) continue;
          final existing = prMap[name];
          if (existing == null || w > existing.weight ||
              (w == existing.weight && r > existing.reps)) {
            prMap[name] = PersonalRecord(
                exercise: name, weight: w, reps: r, date: date);
          }
        }
      }
    }

    totalWorkouts.value = tWorkouts;
    totalVolume.value   = tVolume;
    totalSets.value     = tSets;
    pushCount.value     = push;
    pullCount.value     = pull;
    legsCount.value     = legs;

    // Streak
    int streak = 0;
    var check = DateTime(now.year, now.month, now.day);
    while (workedDays.contains(DateFormat('yyyy-MM-dd').format(check))) {
      streak++;
      check = check.subtract(const Duration(days: 1));
    }
    streakCount.value = streak;

    // Month days
    final monthStart = DateTime(now.year, now.month, 1);
    monthDays.value = workedDays.where((k) {
      final d2 = DateTime.tryParse(k);
      return d2 != null && !d2.isBefore(monthStart);
    }).length;

    // PRs sorted by weight desc
    prs.assignAll(prMap.values.toList()
      ..sort((a, b) => b.weight.compareTo(a.weight)));

    _buildChart();
  }

  void _buildChart() {
    if (_raw.isEmpty) { volumeChart.clear(); return; }

    final now   = DateTime.now();
    DateTime cutoff;
    switch (chartFilter.value) {
      case 'Week':  cutoff = now.subtract(const Duration(days: 7));  break;
      case 'Month': cutoff = now.subtract(const Duration(days: 30)); break;
      default:      cutoff = now.subtract(const Duration(days: 365));
    }

    // Group by day
    final Map<String, int> dayMap = {};
    for (final r in _raw) {
      final date = r['date'] as DateTime;
      if (date.isBefore(cutoff)) continue;
      final key = DateFormat('yyyy-MM-dd').format(date);
      dayMap[key] = (dayMap[key] ?? 0) + (r['volume'] as int);
    }

    final points = dayMap.entries.map((e) {
      return VolumePoint(DateTime.parse(e.key), e.value);
    }).toList()
      ..sort((a, b) => a.date.compareTo(b.date));

    volumeChart.assignAll(points);
  }

  Future<void> refresh() => _load();
}