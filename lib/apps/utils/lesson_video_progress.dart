/// Metadata phải có thời lượng trước khi có thể xác định đã xem 90%.
bool hasReachedLessonCompletion({
  required Duration position,
  required Duration duration,
}) {
  final total = duration.inMicroseconds;
  return total > 0 && position.inMicroseconds * 10 >= total * 9;
}
