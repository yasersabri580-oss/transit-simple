// ignore_for_file: constant_identifier_names

import 'package:shamsi_date/shamsi_date.dart';
import 'package:hijri/hijri_calendar.dart';

// ============================================================================
// date_conversion_helper.dart
//
// Production-ready multi-calendar date utility for Flutter apps that need
// Gregorian, Jalali (Shamsi), and Hijri calendars with various display formats.
//
// Calendar math comes from two packages:
//   • shamsi_date  → Gregorian <-> Jalali (Shamsi) conversion
//   • hijri        → Gregorian <-> Hijri (Islamic, tabular/Umm al-Qura-ish)
//                     conversion via HijriCalendar.fromDate()
//
// NOTE on Hijri accuracy: the `hijri` package uses a tabular calculation,
// not real moon-sighting data, so it can be off by a day from local
// religious authorities' announced dates near month boundaries. That's a
// limitation of every offline Hijri library, not just this one — if you
// need locally-authoritative Hijri dates, you'd need a server-side source.
//
// Supported calendar codes
// ────────────────────────
//   'gregorian'  – Gregorian / Miladi  (e.g. "28 June 2026" / "28/06/2026")
//   'shamsi'     – Jalali with Iranian Persian month names  (default alias)
//   'shamsi_ir'  – same as 'shamsi'
//   'shamsi_afg' – Jalali with Afghan Dari month names
//   'afg'        – short alias for 'shamsi_afg'
//   'ir'         – short alias for 'shamsi_ir'
//   'hijri'      – Islamic Hijri with Arabic month names
//
// Supported format styles  (DateFormatStyle enum)
// ────────────────────────────────────────────────
//   numeric        → "28/06/2026"   "07/04/1405"   "12/11/1447"
//   numericDash    → "28-06-2026"   "07-04-1405"   "12-11-1447"
//   short          → "28 Jun 2026"  "07 تیر 1405"  "12 ذو القعدة 1447"
//   medium         → "28 June 2026" "07 تیر 1405"  "12 ذو القعدة 1447"
//   long           → "Sunday, 28 June 2026"  (weekday-aware in every calendar)
//   yearMonth      → "June 2026"    "تیر 1405"     "ذو القعدة 1447"
//   dayMonth       → "28 June"      "07 تیر"       "12 ذو القعدة"
//   isoDate        → "2026-06-28"   "1405-04-07"   "1447-11-12"
//   compact        → "28/6/26"      "7/4/1405"     "12/11/1447"
//
// ============================================================================

// ─── Enums ──────────────────────────────────────────────────────────────────

/// All calendar systems supported by [DateConversionHelper].
enum CalendarType {
  gregorian,
  shamsiIr,
  shamsiAfg,
  hijri;

  /// Resolve a loose string code (used in JSON / DB) to a [CalendarType].
  static CalendarType fromCode(String code) {
    switch (code.toLowerCase().trim()) {
      case 'gregorian':
        return CalendarType.gregorian;
      case 'shamsi':
      case 'shamsi_ir':
      case 'ir':
        return CalendarType.shamsiIr;
      case 'shamsi_afg':
      case 'afg':
        return CalendarType.shamsiAfg;
      case 'hijri':
        return CalendarType.hijri;
      default:
        throw ArgumentError.value(code, 'code', 'Unsupported calendar code');
    }
  }

  /// Canonical string code (safe to store in DB / JSON).
  String get code {
    switch (this) {
      case CalendarType.gregorian:
        return 'gregorian';
      case CalendarType.shamsiIr:
        return 'shamsi_ir';
      case CalendarType.shamsiAfg:
        return 'shamsi_afg';
      case CalendarType.hijri:
        return 'hijri';
    }
  }

  /// Human-readable label in each calendar's own script/language.
  String get localLabel {
    switch (this) {
      case CalendarType.gregorian:
        return 'Gregorian';
      case CalendarType.shamsiIr:
        return 'شمسی (ایران)';
      case CalendarType.shamsiAfg:
        return 'شمسی (افغانستان)';
      case CalendarType.hijri:
        return 'هجری قمری';
    }
  }

  /// English label (useful for debugging / admin UIs).
  String get englishLabel {
    switch (this) {
      case CalendarType.gregorian:
        return 'Gregorian';
      case CalendarType.shamsiIr:
        return 'Jalali (Iran)';
      case CalendarType.shamsiAfg:
        return 'Jalali (Afghanistan)';
      case CalendarType.hijri:
        return 'Hijri';
    }
  }

  /// Whether this calendar reads right-to-left (used by the picker UI).
  bool get isRtl => this != CalendarType.gregorian;

  /// Number of months in a year for this calendar (always 12 for all four,
  /// kept as a method rather than a constant so picker code reads clearly).
  int get monthsPerYear => 12;
}

/// Visual/length style for a formatted date string.
enum DateFormatStyle {
  /// "28/06/2026"
  numeric,

  /// "28-06-2026"
  numericDash,

  /// "28 Jun 2026"
  short,

  /// "28 June 2026"  (default)
  medium,

  /// "Sunday, 28 June 2026"  (weekday prefix, all calendars)
  long,

  /// "June 2026"
  yearMonth,

  /// "28 June"
  dayMonth,

  /// "2026-06-28"  (ISO 8601 – always safe for sorting)
  isoDate,

  /// "28/6/26"  (no leading zeros, 2-digit year for Gregorian)
  compact,
}

// ─── Month-name tables ───────────────────────────────────────────────────────

const List<String> _enMonthsFull = [
  'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December',
];

const List<String> _enMonthsShort = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

const List<String> _enWeekdays = [
  'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday',
];

/// Jalali month names – Iranian Persian script.
const List<String> _faMonthsFull = [
  'فروردین', 'اردیبهشت', 'خرداد', 'تیر', 'مرداد', 'شهریور',
  'مهر', 'آبان', 'آذر', 'دی', 'بهمن', 'اسفند',
];

/// Jalali month names – Afghan Dari script.
const List<String> _dariMonthsFull = [
  'حمل', 'ثور', 'جوزا', 'سرطان', 'اسد', 'سنبله',
  'میزان', 'عقرب', 'قوس', 'جدی', 'دلو', 'حوت',
];

/// Jalali weekday names (shared by IR/AFG – both use the same Persian-script
/// weekday names in everyday use). Index 0 = Saturday, matching the
/// shamsi_date package's week layout (Jalali week starts on Saturday).
const List<String> _faWeekdays = [
  'شنبه', 'یکشنبه', 'دوشنبه', 'سه‌شنبه', 'چهارشنبه', 'پنجشنبه', 'جمعه',
];

/// Hijri month names – Arabic.
const List<String> _arMonthsFull = [
  'محرم', 'صفر', 'ربيع الأول', 'ربيع الثاني',
  'جمادى الأولى', 'جمادى الآخرة', 'رجب', 'شعبان',
  'رمضان', 'شوال', 'ذو القعدة', 'ذو الحجة',
];

/// Hijri weekday names – Arabic. Index 0 = Sunday (Hijri week, like
/// Gregorian, conventionally starts on Sunday in most calendar UIs).
const List<String> _arWeekdays = [
  'الأحد', 'الإثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت',
];

// ─── Core helper ────────────────────────────────────────────────────────────

/// A stateless utility that converts and formats [DateTime] values across
/// Gregorian, Jalali (Shamsi), and Hijri calendar systems.
///
/// All public methods are null-safe and throw [ArgumentError] for invalid
/// inputs rather than returning null.
///
/// Example
/// -------
/// ```dart
/// final formatted = DateConversionHelper.format(
///   DateTime.now(),
///   CalendarType.shamsiIr,
///   style: DateFormatStyle.medium,
/// );
/// // → "07 تیر 1405"
/// ```
abstract final class DateConversionHelper {
  // ── Conversion ─────────────────────────────────────────────────────────────

  /// Converts a Gregorian [DateTime] to the raw calendar-system object:
  ///   • [Gregorian] for [CalendarType.gregorian]
  ///   • [Jalali]    for [CalendarType.shamsiIr] / [CalendarType.shamsiAfg]
  ///   • [HijriCalendar] for [CalendarType.hijri]
  ///
  /// The return type is `dynamic` because these three packages don't share a
  /// base class. Prefer [format] / [year] / [month] / [day] for normal use;
  /// only reach for [convert] if you need the raw package object.
  static dynamic convert(DateTime date, CalendarType calendarType) {
    switch (calendarType) {
      case CalendarType.gregorian:
        return Gregorian.fromDateTime(date);
      case CalendarType.shamsiIr:
      case CalendarType.shamsiAfg:
        return Jalali.fromDateTime(date);
      case CalendarType.hijri:
        return HijriCalendar.fromDate(date);
    }
  }

  /// Year/month/day for [date] in [calendarType], without needing to know
  /// which underlying package object [convert] returns.
  static (int year, int month, int day) parts(
    DateTime date,
    CalendarType calendarType,
  ) {
    switch (calendarType) {
      case CalendarType.gregorian:
        final g = Gregorian.fromDateTime(date);
        return (g.year, g.month, g.day);
      case CalendarType.shamsiIr:
      case CalendarType.shamsiAfg:
        final j = Jalali.fromDateTime(date);
        return (j.year, j.month, j.day);
      case CalendarType.hijri:
        final h = HijriCalendar.fromDate(date);
        return (h.hYear, h.hMonth, h.hDay);
    }
  }

  /// Converts year/month/day *in* [calendarType] back to a Gregorian
  /// [DateTime]. This is the inverse of [parts] and is what the date picker
  /// uses when the user taps a day cell in a non-Gregorian grid.
  static DateTime toGregorianDate(
    int year,
    int month,
    int day,
    CalendarType calendarType,
  ) {
    switch (calendarType) {
      case CalendarType.gregorian:
        return DateTime(year, month, day);
      case CalendarType.shamsiIr:
      case CalendarType.shamsiAfg:
        return Jalali(year, month, day).toDateTime();
      case CalendarType.hijri:
        final hijri = HijriCalendar()
          ..hYear = year
          ..hMonth = month
          ..hDay = day;
        return hijri.hijriToGregorian(year, month, day);
    }
  }

  /// Number of days in [month] of [year] for [calendarType].
  static int daysInMonth(int year, int month, CalendarType calendarType) {
    switch (calendarType) {
      case CalendarType.gregorian:
        return DateTime(year, month + 1, 0).day;
      case CalendarType.shamsiIr:
      case CalendarType.shamsiAfg:
        return Jalali(year, month).monthLength;
      case CalendarType.hijri:
        return HijriCalendar().getDaysInMonth(year, month);
    }
  }

  /// Weekday of the 1st day of [month]/[year] in [calendarType], normalized
  /// to 0 = first column of that calendar's week (Saturday for Jalali,
  /// Sunday for Gregorian/Hijri) .. 6 = last column. Used by the picker to
  /// know how many leading blank cells to render in the grid.
  static int firstWeekdayOffset(int year, int month, CalendarType calendarType) {
    final gregorian = toGregorianDate(year, month, 1, calendarType);
    final dartWeekday = gregorian.weekday; // 1=Mon .. 7=Sun

    if (calendarType == CalendarType.shamsiIr ||
        calendarType == CalendarType.shamsiAfg) {
      // Jalali week: Saturday(0) Sunday(1) Monday(2) ... Friday(6)
      // Dart weekday: Sat=6, Sun=7
      final map = {6: 0, 7: 1, 1: 2, 2: 3, 3: 4, 4: 5, 5: 6};
      return map[dartWeekday]!;
    }
    // Gregorian + Hijri week: Sunday(0) .. Saturday(6)
    final map = {7: 0, 1: 1, 2: 2, 3: 3, 4: 4, 5: 5, 6: 6};
    return map[dartWeekday]!;
  }

  /// Weekday short labels for the picker's header row, in week order
  /// matching [firstWeekdayOffset]'s column convention for [calendarType].
  static List<String> weekdayLabels(CalendarType calendarType) {
    switch (calendarType) {
      case CalendarType.gregorian:
        return const ['Su', 'Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa'];
      case CalendarType.shamsiIr:
      case CalendarType.shamsiAfg:
        return const ['ش', 'ی', 'د', 'س', 'چ', 'پ', 'ج'];
      case CalendarType.hijri:
        return const ['أح', 'إث', 'ثل', 'أر', 'خم', 'جم', 'سب'];
    }
  }

  /// Month names (full) for [calendarType], 1-indexed access via `[month-1]`.
  static List<String> monthNames(CalendarType calendarType) {
    switch (calendarType) {
      case CalendarType.gregorian:
        return _enMonthsFull;
      case CalendarType.shamsiIr:
        return _faMonthsFull;
      case CalendarType.shamsiAfg:
        return _dariMonthsFull;
      case CalendarType.hijri:
        return _arMonthsFull;
    }
  }

  /// Weekday full name for [date] as seen *within* [calendarType] (e.g. the
  /// Hijri weekday name, not necessarily identical wording to Gregorian).
  static String weekdayName(DateTime date, CalendarType calendarType) {
    final dartWeekday = date.weekday; // 1=Mon..7=Sun
    switch (calendarType) {
      case CalendarType.gregorian:
        return _enWeekdays[dartWeekday - 1];
      case CalendarType.shamsiIr:
      case CalendarType.shamsiAfg:
        // _faWeekdays is indexed 0=Saturday..6=Friday
        final map = {6: 0, 7: 1, 1: 2, 2: 3, 3: 4, 4: 5, 5: 6};
        return _faWeekdays[map[dartWeekday]!];
      case CalendarType.hijri:
        // _arWeekdays is indexed 0=Sunday..6=Saturday
        final map = {7: 0, 1: 1, 2: 2, 3: 3, 4: 4, 5: 5, 6: 6};
        return _arWeekdays[map[dartWeekday]!];
    }
  }

  // ── Formatting ─────────────────────────────────────────────────────────────

  /// Formats [date] according to [calendarType] and [style].
  ///
  /// [calendarType] can be provided as a [CalendarType] enum or resolved via
  /// [CalendarType.fromCode] from a string code.
  ///
  /// Throws [ArgumentError] if inputs are invalid.
  static String format(
    DateTime date,
    CalendarType calendarType, {
    DateFormatStyle style = DateFormatStyle.medium,
  }) {
    final (y, m, d) = parts(date, calendarType);

    switch (calendarType) {
      case CalendarType.gregorian:
        return _formatGregorian(date, y, m, d, style);
      case CalendarType.shamsiIr:
        return _formatNonGregorian(date, y, m, d, style, _faMonthsFull, calendarType);
      case CalendarType.shamsiAfg:
        return _formatNonGregorian(date, y, m, d, style, _dariMonthsFull, calendarType);
      case CalendarType.hijri:
        return _formatNonGregorian(date, y, m, d, style, _arMonthsFull, calendarType);
    }
  }

  /// Convenience overload: accepts a loose string code instead of enum.
  ///
  /// ```dart
  /// DateConversionHelper.formatByCode(DateTime.now(), 'shamsi_afg');
  /// ```
  static String formatByCode(
    DateTime date,
    String code, {
    DateFormatStyle style = DateFormatStyle.medium,
  }) =>
      format(date, CalendarType.fromCode(code), style: style);

  // ── Dropdown / picker helpers ───────────────────────────────────────────────

  /// Returns a list of [DateDropdownEntry] objects for use in a dropdown or
  /// segmented-control widget that lets the user pick a calendar system.
  ///
  /// Optionally pass [include] to limit which calendars appear.
  static List<DateDropdownEntry> calendarDropdownEntries({
    List<CalendarType>? include,
  }) {
    final types = include ?? CalendarType.values;
    return types
        .map(
          (t) => DateDropdownEntry(
            value: t.code,
            label: t.localLabel,
            englishLabel: t.englishLabel,
          ),
        )
        .toList();
  }

  /// Returns a list of [DateDropdownEntry] for all [DateFormatStyle] values,
  /// with a live preview string for [date] and [calendarType].
  ///
  /// Useful for a "Date format" settings screen.
  static List<DateFormatDropdownEntry> formatStyleEntries(
    DateTime date,
    CalendarType calendarType, {
    List<DateFormatStyle>? include,
  }) {
    final styles = include ?? DateFormatStyle.values;
    return styles
        .map(
          (s) => DateFormatDropdownEntry(
            style: s,
            preview: format(date, calendarType, style: s),
            label: s.label,
          ),
        )
        .toList();
  }

  // ── Invoice / document helpers ──────────────────────────────────────────────

  /// Returns a fully composed date line for invoices/receipts.
  ///
  /// Example outputs:
  ///   Gregorian  → "Date: 28 June 2026"
  ///   Shamsi IR  → "تاریخ: 07 تیر 1405"
  ///   Shamsi AFG → "تاریخ: 07 سرطان 1405"
  ///   Hijri      → "التاريخ: 12 ذو القعدة 1447"
  static String invoiceDateLine(
    DateTime date,
    CalendarType calendarType, {
    DateFormatStyle style = DateFormatStyle.medium,
  }) {
    final formatted = format(date, calendarType, style: style);
    final label = _invoiceDateLabel(calendarType);
    return '$label $formatted';
  }

  /// Returns the formatted date only (no label), in the recommended style for
  /// invoice headers. Uses [DateFormatStyle.medium] by default.
  static String invoiceDate(
    DateTime date,
    CalendarType calendarType, {
    DateFormatStyle style = DateFormatStyle.medium,
  }) =>
      format(date, calendarType, style: style);

  // ── Private formatting helpers ──────────────────────────────────────────────

  static String _formatGregorian(
    DateTime original,
    int y,
    int m,
    int d,
    DateFormatStyle style,
  ) {
    final mm = m.toString().padLeft(2, '0');
    final dd = d.toString().padLeft(2, '0');
    final monthFull = _enMonthsFull[m - 1];
    final monthShort = _enMonthsShort[m - 1];
    final yy = y.toString().substring(2); // last 2 digits

    switch (style) {
      case DateFormatStyle.numeric:
        return '$dd/$mm/$y';
      case DateFormatStyle.numericDash:
        return '$dd-$mm-$y';
      case DateFormatStyle.short:
        return '$dd $monthShort $y';
      case DateFormatStyle.medium:
        return '$dd $monthFull $y';
      case DateFormatStyle.long:
        final weekday = _enWeekdays[original.weekday - 1];
        return '$weekday, $dd $monthFull $y';
      case DateFormatStyle.yearMonth:
        return '$monthFull $y';
      case DateFormatStyle.dayMonth:
        return '$dd $monthFull';
      case DateFormatStyle.isoDate:
        return '$y-$mm-$dd';
      case DateFormatStyle.compact:
        return '$d/$m/$yy';
    }
  }

  /// Shared formatter for Jalali (IR/AFG) and Hijri, since all three are
  /// "day + native month name + native year" calendars with no built-in
  /// Gregorian-style leading-zero year quirks.
  static String _formatNonGregorian(
    DateTime original,
    int y,
    int m,
    int d,
    DateFormatStyle style,
    List<String> monthNames,
    CalendarType calendarType,
  ) {
    final mm = m.toString().padLeft(2, '0');
    final dd = d.toString().padLeft(2, '0');
    final monthFull = monthNames[m - 1];

    switch (style) {
      case DateFormatStyle.numeric:
        return '$dd/$mm/$y';
      case DateFormatStyle.numericDash:
        return '$dd-$mm-$y';
      case DateFormatStyle.short:
      case DateFormatStyle.medium:
        return '$dd $monthFull $y';
      case DateFormatStyle.long:
        final weekday = weekdayName(original, calendarType);
        return '$weekday، $dd $monthFull $y';
      case DateFormatStyle.yearMonth:
        return '$monthFull $y';
      case DateFormatStyle.dayMonth:
        return '$dd $monthFull';
      case DateFormatStyle.isoDate:
        return '$y-$mm-$dd';
      case DateFormatStyle.compact:
        return '$d/$m/$y';
    }
  }

  static String _invoiceDateLabel(CalendarType t) {
    switch (t) {
      case CalendarType.gregorian:
        return 'Date:';
      case CalendarType.shamsiIr:
      case CalendarType.shamsiAfg:
        return 'تاریخ:';
      case CalendarType.hijri:
        return 'التاريخ:';
    }
  }
}

// ─── Value objects ───────────────────────────────────────────────────────────

/// A single entry for a calendar-type dropdown or segmented control.
class DateDropdownEntry {
  const DateDropdownEntry({
    required this.value,
    required this.label,
    required this.englishLabel,
  });

  /// Canonical code – store this in DB / state.
  final String value;

  /// Native-script label to show to the user.
  final String label;

  /// English label for admin/debug.
  final String englishLabel;

  @override
  String toString() => 'DateDropdownEntry(value: $value, label: $label)';
}

/// A single entry for a "choose your date format" dropdown.
class DateFormatDropdownEntry {
  const DateFormatDropdownEntry({
    required this.style,
    required this.preview,
    required this.label,
  });

  final DateFormatStyle style;

  /// A live preview string, e.g. "07 تیر 1405".
  final String preview;

  /// Human-readable style name, e.g. "Medium".
  final String label;

  @override
  String toString() =>
      'DateFormatDropdownEntry(style: $style, preview: $preview)';
}

// ─── Extension on DateFormatStyle ───────────────────────────────────────────

extension DateFormatStyleX on DateFormatStyle {
  /// A short English label suitable for settings/dropdowns.
  String get label {
    switch (this) {
      case DateFormatStyle.numeric:
        return 'Numeric (28/06/2026)';
      case DateFormatStyle.numericDash:
        return 'Numeric with dashes (28-06-2026)';
      case DateFormatStyle.short:
        return 'Short (28 Jun 2026)';
      case DateFormatStyle.medium:
        return 'Medium (28 June 2026)';
      case DateFormatStyle.long:
        return 'Long (Sunday, 28 June 2026)';
      case DateFormatStyle.yearMonth:
        return 'Month & Year (June 2026)';
      case DateFormatStyle.dayMonth:
        return 'Day & Month (28 June)';
      case DateFormatStyle.isoDate:
        return 'ISO 8601 (2026-06-28)';
      case DateFormatStyle.compact:
        return 'Compact (28/6/26)';
    }
  }
}

// ─── Extension on DateTime ────────────────────────────────────────────────────

/// Convenient formatting directly on [DateTime].
///
/// ```dart
/// DateTime.now().formatted(CalendarType.shamsiAfg, style: DateFormatStyle.long)
/// ```
extension DateTimeCalendarX on DateTime {
  String formatted(
    CalendarType calendarType, {
    DateFormatStyle style = DateFormatStyle.medium,
  }) =>
      DateConversionHelper.format(this, calendarType, style: style);

  String formattedByCode(
    String code, {
    DateFormatStyle style = DateFormatStyle.medium,
  }) =>
      DateConversionHelper.formatByCode(this, code, style: style);

  /// Convert to raw [Jalali] object.
  Jalali toJalali() => Jalali.fromDateTime(this);

  /// Convert to raw [HijriCalendar] object (real Hijri conversion, not a
  /// Jalali stand-in).
  HijriCalendar toHijri() => HijriCalendar.fromDate(this);

  /// Convert to raw [Gregorian] object.
  Gregorian toGregorian() => Gregorian.fromDateTime(this);
}

// ─── Compact top-level helpers (for simple one-liner call sites) ─────────────

/// Quick format. Prefer [DateConversionHelper.format] for full control.
String formatDate(
  DateTime date,
  String calendarCode, {
  DateFormatStyle style = DateFormatStyle.medium,
}) =>
    DateConversionHelper.formatByCode(date, calendarCode, style: style);

/// Quick invoice line. Returns e.g. "تاریخ: 07 تیر 1405".
String invoiceDateLine(
  DateTime date,
  CalendarType calendarType, {
  DateFormatStyle style = DateFormatStyle.medium,
}) =>
    DateConversionHelper.invoiceDateLine(date, calendarType, style: style);