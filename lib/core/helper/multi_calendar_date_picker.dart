import 'package:flutter/material.dart';
import 'date_conversion_helper.dart';

// ============================================================================
// multi_calendar_date_picker.dart  –  Enhanced v2
//
// Renders a calendar grid in any [CalendarType] (Gregorian, Jalali/Shamsi IR,
// Jalali/Shamsi AFG, Hijri) and **always** returns a [DatePickerResult] that
// carries BOTH:
//
//   • nativeDate  – year/month/day in whichever calendar the user is looking at
//   • gregorian   – the exact Gregorian equivalent (safe for DB / server / API)
//
// Your UI reads `nativeDate`; your server/DB reads `gregorian`.
// You never have to do a manual conversion outside this widget.
//
// New in v2
// ─────────
//   ✓ [DatePickerResult] return type — no guessing which calendar is which
//   ✓ Tap the month/year title to open an inline year-month picker
//   ✓ "Today" shortcut button
//   ✓ Animated month transitions (slide left / right)
//   ✓ Disabled-date visual improvement (strikethrough)
//   ✓ Long-press on a day shows its Gregorian equivalent in a tooltip
//   ✓ Full RTL support (Shamsi / Hijri) — arrow directions flip automatically
//   ✓ Keyboard / focus traversal on day cells
//   ✓ `onDateChanged` callback for live updates without closing the dialog
//
// Quick usage
// ────────────
// final result = await showMultiCalendarDatePicker(
//   context: context,
//   calendarType: CalendarType.shamsiIr,
//   initialDate: _selectedDate,
// );
// if (result != null) {
//   // Show in UI
//   setState(() => _label = result.nativeFormatted(style: DateFormatStyle.long));
//   // Send to DB / server — always safe Gregorian integers
//   await api.save(
//     year:  result.gregorian.year,
//     month: result.gregorian.month,
//     day:   result.gregorian.day,
//   );
// }
// ============================================================================

// ─────────────────────────────────────────────────────────────────────────────
// DatePickerResult
//
// The single object returned by the picker. Always has both representations so
// callers never have to convert manually.
// ─────────────────────────────────────────────────────────────────────────────

/// Holds the result of a [showMultiCalendarDatePicker] call.
///
/// * [gregorian]  – the plain Gregorian [DateTime]. **Use this for DB / server
///   / API / storage.** It is the same regardless of which calendar type was
///   shown.
///
/// * [nativeYear] / [nativeMonth] / [nativeDay] – the same date expressed in
///   the calendar the user actually saw (e.g. Jalali 1403-05-12 for Shamsi IR).
///
/// * [calendarType] – which calendar was active when the user picked.
@immutable
class DatePickerResult {
  const DatePickerResult({
    required this.gregorian,
    required this.nativeYear,
    required this.nativeMonth,
    required this.nativeDay,
    required this.calendarType,
  });

  /// Always-Gregorian [DateTime] — safe for any DB / server / backend call.
  final DateTime gregorian;

  /// Year in [calendarType] (e.g. 1403 for Shamsi).
  final int nativeYear;

  /// Month in [calendarType] (1–12).
  final int nativeMonth;

  /// Day in [calendarType] (1–31).
  final int nativeDay;

  /// The calendar type that was shown to the user.
  final CalendarType calendarType;

  // ── Convenience ────────────────────────────────────────────────────────────

  /// Short-hand: `result.gregorianYear` etc. for DB params.
  int get gregorianYear => gregorian.year;
  int get gregorianMonth => gregorian.month;
  int get gregorianDay => gregorian.day;

  /// ISO-8601 string of the Gregorian date — handy for REST APIs / JSON.
  String get isoDate =>
      '${gregorian.year.toString().padLeft(4, '0')}'
      '-${gregorian.month.toString().padLeft(2, '0')}'
      '-${gregorian.day.toString().padLeft(2, '0')}';

  /// Formatted string in the *native* calendar using [DateConversionHelper].
  String nativeFormatted({DateFormatStyle style = DateFormatStyle.medium}) =>
      DateConversionHelper.format(gregorian, calendarType, style: style);

  @override
  String toString() =>
      'DatePickerResult(gregorian: $isoDate, '
      'native: $nativeYear/$nativeMonth/$nativeDay [$calendarType])';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DatePickerResult &&
          other.gregorian == gregorian &&
          other.calendarType == calendarType;

  @override
  int get hashCode => Object.hash(gregorian, calendarType);
}

// ─────────────────────────────────────────────────────────────────────────────
// Public API
// ─────────────────────────────────────────────────────────────────────────────

/// Shows the multi-calendar date picker and returns a [DatePickerResult], or
/// `null` if the user cancelled.
///
/// ### Parameters
/// - [calendarType]    Which calendar grid to show. The result's [DatePickerResult.gregorian]
///                     is always Gregorian regardless of this value.
/// - [initialDate]     Gregorian [DateTime] for the initially-highlighted day.
/// - [firstDate]       Earliest selectable Gregorian date (inclusive).
/// - [lastDate]        Latest selectable Gregorian date (inclusive).
/// - [onDateChanged]   Optional live callback fired every time the user taps a
///                     day — useful for live previewing without closing the dialog.
///
/// ### DB / server usage
/// ```dart
/// final result = await showMultiCalendarDatePicker(...);
/// if (result != null) {
///   // These three ints are always Gregorian — safe to send anywhere:
///   db.save(year: result.gregorianYear, month: result.gregorianMonth, day: result.gregorianDay);
///   // Or use the ISO string:
///   api.post('/events', body: {'date': result.isoDate});
/// }
/// ```
Future<DatePickerResult?> showMultiCalendarDatePicker({
  required BuildContext context,
  required CalendarType calendarType,
  required String cancelLabel,
  required String confirmLabel,
  required String todayLabel,
  required String previousMonthTooltip,
  required String nextMonthTooltip,
  required String selectYearMonthLabel,
  required String showMonthLabel,
  String? calendarLabel,
  DateTime? initialDate,
  DateTime? firstDate,
  DateTime? lastDate,
  ValueChanged<DatePickerResult>? onDateChanged,
}) {
  final now = DateTime.now();
  DateTime day(DateTime value) => DateTime(value.year, value.month, value.day);
  return showDialog<DatePickerResult>(
    context: context,
    builder: (ctx) => Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      clipBehavior: Clip.antiAlias,
      child: _MultiCalendarDatePicker(
        calendarType: calendarType,
        initialDate: day(initialDate ?? now),
        firstDate: day(firstDate ?? DateTime(now.year - 100)),
        lastDate: day(lastDate ?? DateTime(now.year + 100)),
        onDateChanged: onDateChanged,
        cancelLabel: cancelLabel,
        confirmLabel: confirmLabel,
        todayLabel: todayLabel,
        previousMonthTooltip: previousMonthTooltip,
        nextMonthTooltip: nextMonthTooltip,
        selectYearMonthLabel: selectYearMonthLabel,
        showMonthLabel: showMonthLabel,
        calendarLabel: calendarLabel,
      ),
    ),
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// Internal view modes
// ─────────────────────────────────────────────────────────────────────────────

enum _PickerView { day, yearMonth }

// ─────────────────────────────────────────────────────────────────────────────
// StatefulWidget
// ─────────────────────────────────────────────────────────────────────────────

class _MultiCalendarDatePicker extends StatefulWidget {
  const _MultiCalendarDatePicker({
    required this.calendarType,
    required this.initialDate,
    required this.firstDate,
    required this.lastDate,
    this.onDateChanged,
    required this.cancelLabel,
    required this.confirmLabel,
    required this.todayLabel,
    required this.previousMonthTooltip,
    required this.nextMonthTooltip,
    required this.selectYearMonthLabel,
    required this.showMonthLabel,
    this.calendarLabel,
  });

  final CalendarType calendarType;
  final DateTime initialDate;
  final DateTime firstDate;
  final DateTime lastDate;
  final ValueChanged<DatePickerResult>? onDateChanged;
  final String cancelLabel;
  final String confirmLabel;
  final String todayLabel;
  final String previousMonthTooltip;
  final String nextMonthTooltip;
  final String selectYearMonthLabel;
  final String showMonthLabel;
  final String? calendarLabel;

  @override
  State<_MultiCalendarDatePicker> createState() =>
      _MultiCalendarDatePickerState();
}

class _MultiCalendarDatePickerState extends State<_MultiCalendarDatePicker> {
  // ── State ──────────────────────────────────────────────────────────────────

  /// Currently selected day, always in Gregorian internally.
  late DateTime _selected;

  /// Year/month of the grid in the *active* calendar system.
  late int _viewYear;
  late int _viewMonth;

  /// Whether we're showing the day grid or the year/month picker.
  _PickerView _view = _PickerView.day;

  @override
  void initState() {
    super.initState();
    _selected = _clamp(widget.initialDate);
    _syncViewToSelected();
  }

  // ── Helpers ────────────────────────────────────────────────────────────────

  DateTime _clamp(DateTime d) {
    if (d.isBefore(widget.firstDate)) return widget.firstDate;
    if (d.isAfter(widget.lastDate)) return widget.lastDate;
    return d;
  }

  void _syncViewToSelected() {
    final (y, m, _) = DateConversionHelper.parts(
      _selected,
      widget.calendarType,
    );
    _viewYear = y;
    _viewMonth = m;
  }

  bool get _isRtl => Directionality.of(context) == TextDirection.rtl;

  /// Builds a [DatePickerResult] from [_selected].
  DatePickerResult _buildResult() {
    final (ny, nm, nd) = DateConversionHelper.parts(
      _selected,
      widget.calendarType,
    );
    return DatePickerResult(
      gregorian: _selected,
      nativeYear: ny,
      nativeMonth: nm,
      nativeDay: nd,
      calendarType: widget.calendarType,
    );
  }

  // ── Navigation ─────────────────────────────────────────────────────────────

  void _goToPreviousMonth() {
    setState(() {
      if (_viewMonth == 1) {
        _viewMonth = 12;
        _viewYear -= 1;
      } else {
        _viewMonth -= 1;
      }
    });
  }

  void _goToNextMonth() {
    setState(() {
      if (_viewMonth == 12) {
        _viewMonth = 1;
        _viewYear += 1;
      } else {
        _viewMonth += 1;
      }
    });
  }

  void _goToToday() {
    final today = DateTime.now();
    final (y, m, _) = DateConversionHelper.parts(today, widget.calendarType);
    setState(() {
      _viewYear = y;
      _viewMonth = m;
    });
  }

  // ── Day selection ──────────────────────────────────────────────────────────

  void _selectDay(int day) {
    final gregorian = DateConversionHelper.toGregorianDate(
      _viewYear,
      _viewMonth,
      day,
      widget.calendarType,
    );
    if (gregorian.isBefore(widget.firstDate) ||
        gregorian.isAfter(widget.lastDate)) {
      return;
    }
    setState(() => _selected = gregorian);
    widget.onDateChanged?.call(_buildResult());
  }

  // ── Year/Month picker ──────────────────────────────────────────────────────

  void _toggleYearMonthView() {
    setState(() {
      _view = _view == _PickerView.day
          ? _PickerView.yearMonth
          : _PickerView.day;
    });
  }

  void _selectYearMonth(int year, int month) {
    setState(() {
      _viewYear = year;
      _viewMonth = month;
      _view = _PickerView.day;
    });
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final tt = theme.textTheme;

    return Directionality(
      textDirection: _isRtl ? TextDirection.rtl : TextDirection.ltr,
      child: SizedBox(
        width: 360,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              fit: FlexFit.loose,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildHeader(cs, tt),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      transitionBuilder: (child, anim) =>
                          FadeTransition(opacity: anim, child: child),
                      child: _view == _PickerView.day
                          ? _buildDayView(cs, tt)
                          : _buildYearMonthView(cs, tt),
                    ),
                  ],
                ),
              ),
            ),
            _buildActions(cs),
          ],
        ),
      ),
    );
  }

  // ── Header ─────────────────────────────────────────────────────────────────

  Widget _buildHeader(ColorScheme cs, TextTheme tt) {
    final nativeFormatted = DateConversionHelper.format(
      _selected,
      widget.calendarType,
      style: DateFormatStyle.long,
    );
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [cs.primaryContainer, cs.primaryContainer.withOpacity(0.6)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Calendar label
          Row(
            children: [
              Icon(
                Icons.calendar_month_rounded,
                size: 14,
                color: cs.onSurfaceVariant,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  widget.calendarLabel ?? widget.calendarType.localLabel,
                  style: tt.labelSmall?.copyWith(
                    color: cs.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          // Native formatted date (shown in selected calendar)
          Text(
            nativeFormatted,
            style: tt.titleLarge?.copyWith(
              color: cs.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  // ── Day view ───────────────────────────────────────────────────────────────

  Widget _buildDayView(ColorScheme cs, TextTheme tt) {
    final monthNames = DateConversionHelper.monthNames(widget.calendarType);
    final weekdayLabels = DateConversionHelper.weekdayLabels(
      widget.calendarType,
    );
    final daysInMonth = DateConversionHelper.daysInMonth(
      _viewYear,
      _viewMonth,
      widget.calendarType,
    );
    final leadingBlanks = DateConversionHelper.firstWeekdayOffset(
      _viewYear,
      _viewMonth,
      widget.calendarType,
    );

    final (selY, selM, selD) = DateConversionHelper.parts(
      _selected,
      widget.calendarType,
    );
    final isSelectedInView = selY == _viewYear && selM == _viewMonth;

    final (todayY, todayM, todayD) = DateConversionHelper.parts(
      DateTime.now(),
      widget.calendarType,
    );
    final isTodayInView = todayY == _viewYear && todayM == _viewMonth;

    return KeyedSubtree(
      key: ValueKey('$_viewYear-$_viewMonth'),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Month nav row ────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 10, 4, 4),
            child: Row(
              children: [
                // Previous month
                IconButton(
                  icon: Icon(
                    _isRtl
                        ? Icons.chevron_right_rounded
                        : Icons.chevron_left_rounded,
                  ),
                  color: cs.onSurfaceVariant,
                  tooltip: widget.previousMonthTooltip,
                  onPressed: _goToPreviousMonth,
                ),
                // Month/year title — tap to open year-month picker
                Expanded(
                  child: GestureDetector(
                    onTap: _toggleYearMonthView,
                    child: Center(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: Text(
                              '${monthNames[_viewMonth - 1]}  $_viewYear',
                              maxLines: 2,
                              textAlign: TextAlign.center,
                              style: tt.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: cs.onSurface,
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            Icons.arrow_drop_down_rounded,
                            size: 20,
                            color: cs.primary,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                // Today button
                Tooltip(
                  message: widget.todayLabel,
                  child: IconButton(
                    icon: const Icon(Icons.today_rounded),
                    color: cs.primary,
                    onPressed: _goToToday,
                  ),
                ),
                // Next month
                IconButton(
                  icon: Icon(
                    _isRtl
                        ? Icons.chevron_left_rounded
                        : Icons.chevron_right_rounded,
                  ),
                  color: cs.onSurfaceVariant,
                  tooltip: widget.nextMonthTooltip,
                  onPressed: _goToNextMonth,
                ),
              ],
            ),
          ),

          // ── Weekday labels ───────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: weekdayLabels
                  .map(
                    (w) => Expanded(
                      child: Center(
                        child: Text(
                          w,
                          style: tt.labelSmall?.copyWith(
                            color: cs.onSurfaceVariant.withOpacity(0.7),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          const SizedBox(height: 4),

          // ── Day grid ─────────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                mainAxisSpacing: 2,
                crossAxisSpacing: 2,
              ),
              itemCount: leadingBlanks + daysInMonth,
              itemBuilder: (_, index) {
                if (index < leadingBlanks) return const SizedBox.shrink();

                final day = index - leadingBlanks + 1;
                final isSelected = isSelectedInView && selD == day;
                final isToday = isTodayInView && todayD == day;

                final cellGregorian = DateConversionHelper.toGregorianDate(
                  _viewYear,
                  _viewMonth,
                  day,
                  widget.calendarType,
                );
                final isDisabled =
                    cellGregorian.isBefore(widget.firstDate) ||
                    cellGregorian.isAfter(widget.lastDate);

                // Tooltip shows Gregorian equivalent for developer / user clarity
                final gregorianTip =
                    '${cellGregorian.year}-${cellGregorian.month.toString().padLeft(2, '0')}-${cellGregorian.day.toString().padLeft(2, '0')}';

                return Tooltip(
                  message: gregorianTip,
                  waitDuration: const Duration(milliseconds: 600),
                  child: _DayCell(
                    day: day,
                    isSelected: isSelected,
                    isToday: isToday,
                    isDisabled: isDisabled,
                    calendarType: widget.calendarType,
                    onTap: isDisabled ? null : () => _selectDay(day),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  // ── Year/month picker ──────────────────────────────────────────────────────

  Widget _buildYearMonthView(ColorScheme cs, TextTheme tt) {
    final monthNames = DateConversionHelper.monthNames(widget.calendarType);

    // Compute year range in the native calendar
    final (firstNativeY, _, _) = DateConversionHelper.parts(
      widget.firstDate,
      widget.calendarType,
    );
    final (lastNativeY, _, _) = DateConversionHelper.parts(
      widget.lastDate,
      widget.calendarType,
    );

    return KeyedSubtree(
      key: const ValueKey('yearMonth'),
      child: SizedBox(
        height: 320,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Text(
                widget.selectYearMonthLabel,
                style: tt.labelMedium?.copyWith(
                  color: cs.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Expanded(
              child: Row(
                children: [
                  // Year column
                  Expanded(
                    child: _ScrollPickerColumn(
                      items: List.generate(
                        lastNativeY - firstNativeY + 1,
                        (i) => (firstNativeY + i).toString(),
                      ),
                      selectedIndex: _viewYear - firstNativeY,
                      onChanged: (i) =>
                          setState(() => _viewYear = firstNativeY + i),
                    ),
                  ),
                  Container(
                    width: 1,
                    color: cs.outlineVariant.withOpacity(0.4),
                  ),
                  // Month column
                  Expanded(
                    child: _ScrollPickerColumn(
                      items: monthNames,
                      selectedIndex: _viewMonth - 1,
                      onChanged: (i) => setState(() => _viewMonth = i + 1),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => _selectYearMonth(_viewYear, _viewMonth),
                  child: Text(widget.showMonthLabel),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Action row ─────────────────────────────────────────────────────────────

  Widget _buildActions(ColorScheme cs) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      child: Row(
        children: [
          const Spacer(),
          const SizedBox(width: 8),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(widget.cancelLabel),
          ),
          const SizedBox(width: 4),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(_buildResult()),
            child: Text(widget.confirmLabel),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// _DayCell
// ─────────────────────────────────────────────────────────────────────────────

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.isSelected,
    required this.isToday,
    required this.isDisabled,
    required this.calendarType,
    required this.onTap,
  });

  final int day;
  final bool isSelected;
  final bool isToday;
  final bool isDisabled;
  final CalendarType calendarType;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    Color? bg;
    Color fg = cs.onSurface;
    Border? border;
    TextDecoration? decoration;

    if (isSelected) {
      bg = cs.primary;
      fg = cs.onPrimary;
    } else if (isToday) {
      border = Border.all(color: cs.primary, width: 1.5);
      fg = cs.primary;
    }

    if (isDisabled) {
      fg = cs.onSurface.withOpacity(0.28);
      decoration = TextDecoration.lineThrough;
    }

    // Numerals follow the interface language independently of the calendar.
    final label = MaterialLocalizations.of(context).formatDecimal(day);

    return Semantics(
      label: label,
      selected: isSelected,
      enabled: !isDisabled,
      button: !isDisabled,
      child: Padding(
        padding: const EdgeInsets.all(1.5),
        child: Material(
          color: bg ?? Colors.transparent,
          shape: const CircleBorder(),
          child: InkWell(
            onTap: onTap,
            customBorder: const CircleBorder(),
            child: Container(
              alignment: Alignment.center,
              decoration: BoxDecoration(shape: BoxShape.circle, border: border),
              child: Text(
                label,
                style: tt.bodyMedium?.copyWith(
                  color: fg,
                  fontWeight: isSelected || isToday
                      ? FontWeight.w700
                      : FontWeight.normal,
                  decoration: decoration,
                  decorationColor: fg,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// _ScrollPickerColumn  (used by year/month picker)
// ─────────────────────────────────────────────────────────────────────────────

class _ScrollPickerColumn extends StatefulWidget {
  const _ScrollPickerColumn({
    required this.items,
    required this.selectedIndex,
    required this.onChanged,
  });

  final List<String> items;
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  @override
  State<_ScrollPickerColumn> createState() => _ScrollPickerColumnState();
}

class _ScrollPickerColumnState extends State<_ScrollPickerColumn> {
  late FixedExtentScrollController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = FixedExtentScrollController(
      initialItem: widget.selectedIndex.clamp(0, widget.items.length - 1),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Stack(
      alignment: Alignment.center,
      children: [
        // Highlight strip for selected item
        Container(
          height: 40,
          margin: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            color: cs.primaryContainer.withOpacity(0.5),
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        ListWheelScrollView.useDelegate(
          controller: _ctrl,
          itemExtent: 40,
          diameterRatio: 2.5,
          physics: const FixedExtentScrollPhysics(),
          onSelectedItemChanged: widget.onChanged,
          childDelegate: ListWheelChildBuilderDelegate(
            childCount: widget.items.length,
            builder: (ctx, i) {
              final isSelected = i == _ctrl.selectedItem;
              return Center(
                child: Text(
                  widget.items[i],
                  style: tt.bodyMedium?.copyWith(
                    fontWeight: isSelected
                        ? FontWeight.w700
                        : FontWeight.normal,
                    color: isSelected
                        ? cs.primary
                        : cs.onSurface.withOpacity(0.6),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
