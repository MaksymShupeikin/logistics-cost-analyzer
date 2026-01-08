String formatDuration(double totalMinutes) {
  final hours = (totalMinutes / 60).floor();
  final minutes = (totalMinutes % 60).round();
  if (hours > 0) {
    return "$hours год $minutes хв";
  }
  return "$minutes хв";
}
