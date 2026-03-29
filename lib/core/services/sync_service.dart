import 'dart:async';
import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SyncService {
  SyncService._();
  static final SyncService instance = SyncService._();

  static const _queueKey = 'pending_workouts';
  bool _syncing = false;
  Timer? _retryTimer;

  void init() {
    // Retry every 60 seconds — مش كل 30 عشان مايحملش
    _retryTimer = Timer.periodic(
      const Duration(seconds: 60),
      (_) => forceSync(),
    );
    // Try on startup بعد 3 ثواني — نديه وقت يتهيأ
    Future.delayed(const Duration(seconds: 3), forceSync);
  }

  void dispose() => _retryTimer?.cancel();

  // ── Save locally (instant, no network needed) ────────
  Future<void> saveLocal(Map<String, dynamic> workout) async {
    final prefs = await SharedPreferences.getInstance();
    final raw   = prefs.getStringList(_queueKey) ?? [];
    raw.add(jsonEncode(workout));
    await prefs.setStringList(_queueKey, raw);
    debugPrint('[SyncService] 💾 Saved locally. Queue: ${raw.length}');
  }

  // ── Upload all pending ────────────────────────────────
  Future<void> forceSync() async {
    // منع التشغيل المتوازي
    if (_syncing) return;
    _syncing = true;

    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) return;

      final prefs = await SharedPreferences.getInstance();
      final raw   = prefs.getStringList(_queueKey) ?? [];
      if (raw.isEmpty) return;

      debugPrint('[SyncService] ☁️ Uploading ${raw.length} workout(s)...');

      final remaining = <String>[];

      for (final item in raw) {
        try {
          final data = jsonDecode(item) as Map<String, dynamic>;

          if (data['date'] is String) {
            data['date'] = Timestamp.fromDate(
              DateTime.parse(data['date'] as String),
            );
          }

          await FirebaseFirestore.instance
              .collection('users/$uid/workouts')
              .add(data)
              .timeout(const Duration(seconds: 15));

          debugPrint('[SyncService] ✅ Uploaded: ${data['type']}');
        } catch (e) {
          debugPrint('[SyncService] ❌ Failed (will retry): $e');
          remaining.add(item);
        }
      }

      await prefs.setStringList(_queueKey, remaining);
      debugPrint('[SyncService] Queue after sync: ${remaining.length}');
    } finally {
      _syncing = false;
    }
  }

  Future<int> get pendingCount async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getStringList(_queueKey) ?? []).length;
  }
}