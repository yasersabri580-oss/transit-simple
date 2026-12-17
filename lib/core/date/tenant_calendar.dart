import 'package:flutter/foundation.dart';
import '../di/di.dart';
import '../helper/date_conversion_helper.dart';
import '../manager/tenant_manager.dart';

/// Calendar is a tenant preference, independent of interface language.
abstract final class TenantCalendar {
  static Listenable? get changes =>
      sl.isRegistered<TenantManager>() ? sl<TenantManager>() : null;
  static CalendarType fromSetting(String? setting) => switch (setting) {
    'gregorian' => CalendarType.gregorian,
    'lunar' || 'hijri' => CalendarType.hijri,
    'shamsi_ir' => CalendarType.shamsiIr,
    _ => CalendarType.shamsiAfg,
  };
  static CalendarType resolve([
    CalendarType fallback = CalendarType.gregorian,
  ]) => sl.isRegistered<TenantManager>() && sl<TenantManager>().tenant != null
      ? fromSetting(sl<TenantManager>().tenant!.dateType)
      : fallback;
  static String format(
    DateTime date, {
    CalendarType fallback = CalendarType.gregorian,
  }) => DateConversionHelper.format(date, resolve(fallback));
}
