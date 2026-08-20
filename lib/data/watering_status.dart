import 'models.dart';
import 'work_task_type.dart';

/// Last-watering summary for one plant: the most recent "Riego" date (if
/// any), and whether it's overdue relative to that plant's own average
/// watering interval (needs at least 2 past waterings to have an average to
/// compare against — a single or zero logs never trigger the warning).
class WateringStatus {
  const WateringStatus({this.lastWateringDate, this.isOverdue = false});

  final int? lastWateringDate;
  final bool isOverdue;

  factory WateringStatus.from(List<PlantWorkLog> plantLogs) {
    final waterings = plantLogs
        .where((l) => WorkTaskType.fromString(l.taskType) == WorkTaskType.watering)
        .toList()
      ..sort((a, b) => a.workDate.compareTo(b.workDate));
    if (waterings.isEmpty) return const WateringStatus();
    final last = waterings.last.workDate;
    if (waterings.length < 2) return WateringStatus(lastWateringDate: last);

    var totalInterval = 0;
    for (var i = 1; i < waterings.length; i++) {
      totalInterval += waterings[i].workDate - waterings[i - 1].workDate;
    }
    final avgIntervalMs = totalInterval / (waterings.length - 1);
    final sinceLastMs = DateTime.now().millisecondsSinceEpoch - last;
    return WateringStatus(lastWateringDate: last, isOverdue: sinceLastMs > avgIntervalMs);
  }
}
