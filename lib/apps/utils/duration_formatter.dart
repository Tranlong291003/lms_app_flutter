/// Định dạng thời lượng video/khóa học sang tiếng Việt dễ đọc (vd: `1 giờ 10 phút`, `10 phút`).
String formatDurationText(String? raw, {String emptyFallback = 'Đang cập nhật'}) {
  final trimmed = raw?.trim() ?? '';
  if (trimmed.isEmpty) return emptyFallback;

  if (trimmed.contains(':')) {
    final parts = trimmed.split(':').map((e) => int.tryParse(e.trim())).toList();
    if (parts.every((p) => p != null)) {
      if (parts.length == 3) {
        final totalSeconds = parts[0]! * 3600 + parts[1]! * 60 + parts[2]!;
        return formatDurationSeconds(totalSeconds);
      }
      if (parts.length == 2) {
        final totalSeconds = parts[0]! * 60 + parts[1]!;
        return formatDurationSeconds(totalSeconds);
      }
    }
  }

  final plainMinutes = int.tryParse(trimmed);
  if (plainMinutes != null) {
    return formatDurationSeconds(plainMinutes * 60);
  }

  return trimmed;
}

/// Định dạng tổng số giây sang `X giờ Y phút`, `X phút` hoặc `X giây`.
String formatDurationSeconds(int totalSeconds) {
  if (totalSeconds <= 0) return '0 phút';
  final hours = totalSeconds ~/ 3600;
  final minutes = (totalSeconds % 3600) ~/ 60;
  final seconds = totalSeconds % 60;

  if (hours > 0 && minutes > 0) return '$hours giờ $minutes phút';
  if (hours > 0) return '$hours giờ';
  if (minutes > 0) return '$minutes phút';
  return '$seconds giây';
}
