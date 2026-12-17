extension DateTimeExtensions on DateTime {
  /// ISO-8601 date string (yyyy-MM-dd)
  String get isoDate =>
      '${year.toString().padLeft(4, '0')}'
      '-${month.toString().padLeft(2, '0')}'
      '-${day.toString().padLeft(2, '0')}';
}