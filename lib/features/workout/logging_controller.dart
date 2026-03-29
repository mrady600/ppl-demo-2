import 'dart:async';
import 'package:get/get.dart';
import 'package:uuid/uuid.dart';
import '../../core/services/sync_service.dart';

class SetData {
  final String id;
  RxString weight;
  RxString reps;
  SetData({String? id, String weight = '', String reps = ''})
      : id     = id ?? const Uuid().v4(),
        weight = weight.obs,
        reps   = reps.obs;
}

class ExerciseLog {
  final String name;
  final RxList<SetData> sets;
  ExerciseLog(this.name) : sets = <SetData>[SetData()].obs;
  void addSet()             => sets.add(SetData());
  void removeSet(String id) {
    if (sets.length > 1) sets.removeWhere((s) => s.id == id);
  }
  int get totalVolume => sets.fold(0, (sum, s) {
        final w = double.tryParse(s.weight.value) ?? 0;
        final r = int.tryParse(s.reps.value) ?? 0;
        return sum + (w * r).toInt();
      });
  List<Map<String, dynamic>> toJson() => sets
      .map((s) => {'weight': s.weight.value, 'reps': s.reps.value})
      .toList();
}

class LoggingController extends GetxController {
  late final String workoutType;
  late final List<String> exerciseNames;
  final RxList<ExerciseLog> exercises = <ExerciseLog>[].obs;
  final RxInt  secondsElapsed = 0.obs;
  final RxBool isSaving       = false.obs;
  Timer? _timer;

  String get timerFormatted {
    final m = secondsElapsed.value ~/ 60;
    final s = secondsElapsed.value % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  int get totalSets   => exercises.fold(0, (sum, e) => sum + e.sets.length);
  int get totalVolume => exercises.fold(0, (sum, e) => sum + e.totalVolume);

  @override
  void onInit() {
    super.onInit();
    final args    = Get.arguments as Map<String, dynamic>;
    workoutType   = args['type'] as String;
    exerciseNames = List<String>.from(args['exercises'] as List);
    exercises.assignAll(exerciseNames.map(ExerciseLog.new));
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(
        const Duration(seconds: 1), (_) => secondsElapsed.value++);
  }

  void addSet(ExerciseLog ex)               => ex.addSet();
  void removeSet(ExerciseLog ex, String id) => ex.removeSet(id);

  Future<void> finishWorkout() async {
    if (isSaving.value) return;
    isSaving.value = true;
    _timer?.cancel();

    final duration = secondsElapsed.value;
    final sets     = totalSets;
    final volume   = totalVolume;

    final workout = {
      'type'       : workoutType,
      'date'       : DateTime.now().toIso8601String(),
      'duration'   : duration,
      'totalSets'  : sets,
      'totalVolume': volume,
      'exercises'  : exercises
          .map((e) => {'name': e.name, 'sets': e.toJson()})
          .toList(),
    };

    // 1. حفظ محلي فوري
    await SyncService.instance.saveLocal(workout);

    isSaving.value = false;

    // 2. روح للـ Summary فوراً
    Get.offNamed('/summary', arguments: {
      'type'       : workoutType,
      'duration'   : duration,
      'totalSets'  : sets,
      'totalVolume': volume,
      'exercises'  : exerciseNames,
    });

    // 3. Sync في الـ background بعد تأخير صغير
    Future.delayed(const Duration(seconds: 2), SyncService.instance.forceSync);
  }

  @override
  void onClose() {
    _timer?.cancel();
    super.onClose();
  }
}