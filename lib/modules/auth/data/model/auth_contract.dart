/// Auth diagnostics contain only a stage/code, never server bodies or secrets.
class AuthContractFailure implements Exception {
  const AuthContractFailure(this.stage);
  final String stage;
  @override
  String toString() => 'auth_$stage';
}

class AuthValues {
  static Map<String, dynamic> map(Object? value) => value is Map
      ? value.map((key, value) => MapEntry(key.toString(), value))
      : <String, dynamic>{};
  static List<Map<String, dynamic>> maps(Object? value) => value is List
      ? value.whereType<Map>().map(map).toList()
      : <Map<String, dynamic>>[];
  static String? text(Object? value) => value is String ? value : null;
  static int integer(Object? value, [int fallback = 0]) {
    if (value is num && value.isFinite && value == value.roundToDouble()) {
      return value.toInt();
    }
    return int.tryParse(value is String ? value : '') ?? fallback;
  }

  static bool boolean(Object? value, [bool fallback = false]) =>
      switch (value) {
        true || 1 || '1' || 'true' => true,
        false || 0 || '0' || 'false' => false,
        _ => fallback,
      };
  static DateTime? date(Object? value) => value is DateTime
      ? value.toUtc()
      : value is String
      ? DateTime.tryParse(value)?.toUtc()
      : null;
  static bool uuid(Object? value) =>
      value is String &&
      RegExp(
        r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
      ).hasMatch(value) &&
      value != '00000000-0000-0000-0000-000000000000';
}

class EmailVerificationRequired implements Exception {
  const EmailVerificationRequired(this.token);
  final String token;

  @override
  String toString() => 'Email verification required';
}
