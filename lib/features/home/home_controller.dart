import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class HomeController extends GetxController {
  final _auth      = FirebaseAuth.instance;
  final _firestore = FirebaseFirestore.instance;

  final RxString userName        = ''.obs;
  final RxString userPhoto       = ''.obs;
  final RxInt    streakCount     = 0.obs;
  final RxString lastWorkoutType = ''.obs;
  final RxString lastWorkoutDate = ''.obs;
  final RxInt    lastWorkoutSets = 0.obs;
  final RxList<int> weeklyWorkouts = <int>[].obs;
  final RxBool   isLoading       = true.obs;

  final List<String> _quotes = [
    "No pain, no gain. Shut up and train.",
    "The only bad workout is the one that didn't happen.",
    "Push harder than yesterday if you want a different tomorrow.",
    "Your body can stand almost anything. It's your mind you have to convince.",
    "Success starts with self-discipline.",
    "Don't stop when you're tired. Stop when you're done.",
    "Train insane or remain the same.",
  ];

  String get dailyQuote =>
      _quotes[DateTime.now().weekday % _quotes.length];

  String get greeting {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning';
    if (h < 17) return 'Good afternoon';
    return 'Good evening';
  }

  String get todayFormatted =>
      DateFormat('EEE, dd MMM yyyy').format(DateTime.now()).toUpperCase();

  @override
  void onInit() {
    super.onInit();
    _loadUser();
    _loadStats();
  }

  void _loadUser() {
    final user = _auth.currentUser;
    if (user == null) return;
    userName.value  = (user.displayName ?? 'Champ').split(' ').first;
    userPhoto.value = user.photoURL ?? '';
  }

  Future<void> _loadStats() async {
    isLoading.value = true;
    try {
      final uid = _auth.currentUser?.uid;
      if (uid == null) throw Exception('no user');

      final now = DateTime.now();

      // ── Timeout بعد 5 ثواني لو مفيش نت ──────────────
      final lastSnap = await _firestore
          .collection('users/$uid/workouts')
          .orderBy('date', descending: true)
          .limit(1)
          .get(const GetOptions(source: Source.serverAndCache))
          .timeout(const Duration(seconds: 5));

      if (lastSnap.docs.isNotEmpty) {
        final d = lastSnap.docs.first.data();
        lastWorkoutType.value = d['type'] as String? ?? '';
        lastWorkoutSets.value = (d['totalSets'] as int?) ?? 0;
        final ts = d['date'];
        if (ts is DateTime) {
          _setDateLabel(now, ts);
        } else if (ts != null) {
          _setDateLabel(now, (ts as dynamic).toDate());
        }
      }

      // ── Weekly + Streak ───────────────────────────────
      final since = now.subtract(const Duration(days: 30));
      final allSnap = await _firestore
          .collection('users/$uid/workouts')
          .where('date', isGreaterThanOrEqualTo: since)
          .orderBy('date', descending: true)
          .get(const GetOptions(source: Source.serverAndCache))
          .timeout(const Duration(seconds: 5));

      final Set<String> worked = {};
      for (final doc in allSnap.docs) {
        final ts = doc.data()['date'];
        DateTime? d;
        if (ts is DateTime) {
          d = ts;
        } else if (ts != null) {
          try { d = (ts as dynamic).toDate(); } catch (_) {}
        }
        if (d != null) {
          worked.add(DateFormat('yyyy-MM-dd').format(d));
        }
      }

      // Streak
      int streak = 0;
      var check = DateTime(now.year, now.month, now.day);
      while (worked.contains(DateFormat('yyyy-MM-dd').format(check))) {
        streak++;
        check = check.subtract(const Duration(days: 1));
      }
      streakCount.value = streak;

      // Weekly
      final monday = now.subtract(Duration(days: now.weekday - 1));
      weeklyWorkouts.assignAll([
        for (int i = 0; i < 7; i++)
          worked.contains(DateFormat('yyyy-MM-dd')
                  .format(monday.add(Duration(days: i))))
              ? 1
              : 0
      ]);
    } catch (_) {
      // Offline fallback — مش بيظهر error
      _setOfflineFallback();
    } finally {
      isLoading.value = false;
    }
  }

  void _setDateLabel(DateTime now, DateTime date) {
    final diff = now.difference(date).inDays;
    lastWorkoutDate.value =
        diff == 0 ? 'Today' : diff == 1 ? 'Yesterday' : '$diff days ago';
  }

  void _setOfflineFallback() {
    if (weeklyWorkouts.isEmpty) {
      weeklyWorkouts.assignAll([0, 0, 0, 0, 0, 0, 0]);
    }
  }

  Future<void> refresh() => _loadStats();
}