String formatBytes(int bytes) {
  if (bytes < 1024) return '${bytes}B';
  const units = ['KB', 'MB', 'GB', 'TB'];
  double v = bytes / 1024;
  int unit = 0;
  while (v >= 1024 && unit < units.length - 1) {
    v /= 1024;
    unit++;
  }
  final s = v >= 10 ? v.toStringAsFixed(0) : v.toStringAsFixed(1);
  return '$s${units[unit]}';
}
