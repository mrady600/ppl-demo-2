import 'package:get/get.dart';
import '../../core/controllers/config_controller.dart';

class WorkoutSelectionController extends GetxController {
  late final String    dayId;
  late final WorkoutDay _day;

  String get workoutType => _day.name;
  String get colorHex   => _day.colorHex;

  final RxList<String> allExercises = <String>[].obs;
  final RxSet<String>  selected     = <String>{}.obs;

  @override
  void onInit() {
    super.onInit();
    dayId = Get.arguments as String;
    _day  = ConfigController.to.getDay(dayId)!;
    allExercises.assignAll(_day.exercises);
  }

  bool isSelected(String ex) => selected.contains(ex);

  void toggle(String ex) {
    if (selected.contains(ex)) {
      selected.remove(ex);
    } else {
      selected.add(ex);
    }
  }

  void addCustomExercise(String name) {
    if (name.trim().isEmpty) return;
    // Add to config permanently
    ConfigController.to.addExercise(dayId, name.trim());
    allExercises.add(name.trim());
    selected.add(name.trim());
  }

  bool get canStart => selected.isNotEmpty;

  void startLogging() {
    if (!canStart) return;
    Get.toNamed('/logging', arguments: {
      'type'     : workoutType,
      'exercises': selected.toList(),
    });
  }
}