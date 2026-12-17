import 'app_dialogs.dart';
import '../../date/tenant_calendar.dart';

import 'package:flutter/material.dart';

import '../../helper/date_conversion_helper.dart';
import '../../helper/multi_calendar_date_picker.dart';
import '../app_tokens.dart';
import '../primitives/app_button.dart';

class AppDatePicker extends StatelessWidget {
  const AppDatePicker({
    super.key,
    required this.label,
    this.calendarType,
    required this.onChanged,
    this.value,
    this.labelAbove = false,
    this.firstDate,
    this.lastDate,
    this.hint,
    this.errorText,
    this.enabled = true,
    this.readOnly = false,
    this.required = false,
    this.clearTooltip,
    this.calendarLabel,
    this.formatStyle = DateFormatStyle.medium,
  });

  final String label;
  final bool labelAbove;
  final CalendarType? calendarType;
  final DateTime? value;
  final DateTime? firstDate;
  final DateTime? lastDate;
  final String? hint;
  final String? errorText;
  final bool enabled;
  final bool readOnly;
  final bool required;
  final String? clearTooltip;
  final String? calendarLabel;
  final DateFormatStyle formatStyle;
  final ValueChanged<DateTime?> onChanged;

  Future<void> _pick(BuildContext context) async {
    if (!enabled || readOnly) return;
    final material = MaterialLocalizations.of(context);
    final result = await showMultiCalendarDatePicker(
      context: context,
      calendarType: TenantCalendar.resolve(
        calendarType ?? CalendarType.gregorian,
      ),
      initialDate: value,
      firstDate: firstDate,
      lastDate: lastDate,
      cancelLabel: material.cancelButtonLabel,
      confirmLabel: material.okButtonLabel,
      todayLabel: material.currentDateLabel,
      previousMonthTooltip: material.previousMonthTooltip,
      nextMonthTooltip: material.nextMonthTooltip,
      selectYearMonthLabel: material.selectYearSemanticsLabel,
      showMonthLabel: material.dateHelpText,
      calendarLabel: calendarLabel,
    );
    if (result != null) onChanged(result.gregorian);
  }

  @override
  Widget build(BuildContext context) {
    final changes = TenantCalendar.changes;
    return changes == null
        ? _build(context)
        : ListenableBuilder(
            listenable: changes,
            builder: (context, _) => _build(context),
          );
  }

  Widget _build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final display = value == null
        ? hint ?? ''
        : DateConversionHelper.format(
            value!,
            TenantCalendar.resolve(calendarType ?? CalendarType.gregorian),
            style: formatStyle,
          );
    final field = InkWell(
      onTap: enabled && !readOnly ? () => _pick(context) : null,
      borderRadius: BorderRadius.circular(AppRadius.medium),
      child: InputDecorator(
        isEmpty: value == null,
        decoration: InputDecoration(
          labelText: labelAbove ? null : (required ? '$label *' : label),
          errorText: errorText,
          errorMaxLines: 3,
          enabled: enabled,
          prefixIcon: const Icon(Icons.calendar_today_outlined),
          suffixIcon: value != null && enabled && !readOnly && !required
              ? IconButton(
                  onPressed: () => onChanged(null),
                  tooltip: clearTooltip ?? materialClearLabel(context),
                  icon: const Icon(Icons.close),
                )
              : const Icon(Icons.arrow_drop_down),
          fillColor: readOnly ? cs.surfaceContainerLow : null,
        ),
        child: Text(
          display,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: value == null ? TextStyle(color: cs.onSurfaceVariant) : null,
        ),
      ),
    );
    return Semantics(
      label: label,
      value: display,
      button: enabled && !readOnly,
      child: labelAbove
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  required ? '$label *' : label,
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                const SizedBox(height: 6),
                field,
              ],
            )
          : field,
    );
  }
}

String materialClearLabel(BuildContext context) =>
    MaterialLocalizations.of(context).deleteButtonTooltip;

class AppTimePicker extends StatelessWidget {
  const AppTimePicker({
    super.key,
    required this.label,
    required this.onChanged,
    this.value,
    this.hint,
    this.errorText,
    this.enabled = true,
    this.readOnly = false,
    this.required = false,
  });
  final String label;
  final TimeOfDay? value;
  final ValueChanged<TimeOfDay?> onChanged;
  final String? hint;
  final String? errorText;
  final bool enabled;
  final bool readOnly;
  final bool required;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      onTap: !enabled || readOnly
          ? null
          : () async {
              final picked = await showTimePicker(
                context: context,
                initialTime: value ?? TimeOfDay.now(),
              );
              if (picked != null) onChanged(picked);
            },
      borderRadius: BorderRadius.circular(AppRadius.medium),
      child: InputDecorator(
        isEmpty: value == null,
        decoration: InputDecoration(
          labelText: required ? '$label *' : label,
          errorText: errorText,
          enabled: enabled,
          prefixIcon: const Icon(Icons.schedule_outlined),
          suffixIcon: value != null && enabled && !readOnly
              ? IconButton(
                  onPressed: () => onChanged(null),
                  tooltip: materialClearLabel(context),
                  icon: const Icon(Icons.close),
                )
              : const Icon(Icons.arrow_drop_down),
        ),
        child: Text(
          value?.format(context) ?? hint ?? '',
          style: value == null ? TextStyle(color: cs.onSurfaceVariant) : null,
        ),
      ),
    );
  }
}

class AppDateRangePicker extends StatelessWidget {
  const AppDateRangePicker({
    super.key,
    required this.startLabel,
    required this.endLabel,
    this.calendarType,
    required this.onChanged,
    this.start,
    this.end,
    this.firstDate,
    this.lastDate,
    this.selectDateHint,
    this.errorText,
    this.enabled = true,
    this.readOnly = false,
    this.calendarLabel,
  });
  final String startLabel;
  final String endLabel;
  final CalendarType? calendarType;
  final DateTime? start;
  final DateTime? end;
  final DateTime? firstDate;
  final DateTime? lastDate;
  final String? selectDateHint;
  final String? errorText;
  final bool enabled;
  final bool readOnly;
  final String? calendarLabel;
  final void Function(DateTime? start, DateTime? end) onChanged;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final fields = [
          AppDatePicker(
            label: startLabel,
            calendarType: TenantCalendar.resolve(
              calendarType ?? CalendarType.gregorian,
            ),
            value: start,
            firstDate: firstDate,
            lastDate: end ?? lastDate,
            hint: selectDateHint,
            errorText: errorText,
            enabled: enabled,
            readOnly: readOnly,
            calendarLabel: calendarLabel,
            onChanged: (value) => onChanged(value, end),
          ),
          AppDatePicker(
            label: endLabel,
            calendarType: TenantCalendar.resolve(
              calendarType ?? CalendarType.gregorian,
            ),
            value: end,
            firstDate: start ?? firstDate,
            lastDate: lastDate,
            hint: selectDateHint,
            enabled: enabled,
            readOnly: readOnly,
            calendarLabel: calendarLabel,
            onChanged: (value) => onChanged(start, value),
          ),
        ];
        if (constraints.maxWidth < 520) {
          return Column(
            children: [
              fields.first,
              const SizedBox(height: AppSpacing.sm),
              fields.last,
            ],
          );
        }
        return Row(
          children: [
            Expanded(child: fields.first),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: fields.last),
          ],
        );
      },
    );
  }
}

enum AppAttachmentState { ready, processing, failed }

@immutable
class AppAttachment {
  const AppAttachment({
    required this.id,
    required this.name,
    this.sizeLabel,
    this.preview,
    this.state = AppAttachmentState.ready,
    this.errorText,
  });
  final String id;
  final String name;
  final String? sizeLabel;
  final ImageProvider? preview;
  final AppAttachmentState state;
  final String? errorText;
}

class AppAttachmentPicker extends StatelessWidget {
  const AppAttachmentPicker({
    super.key,
    required this.label,
    required this.addLabel,
    required this.emptyText,
    required this.attachments,
    this.onAdd,
    this.onRemove,
    this.onPreview,
    this.enabled = true,
    this.readOnly = false,
  });
  final String label;
  final String addLabel;
  final String emptyText;
  final List<AppAttachment> attachments;
  final VoidCallback? onAdd;
  final ValueChanged<AppAttachment>? onRemove;
  final ValueChanged<AppAttachment>? onPreview;
  final bool enabled;
  final bool readOnly;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(label, style: Theme.of(context).textTheme.titleSmall),
            ),
            if (!readOnly)
              AppButton(
                label: addLabel,
                icon: Icons.attach_file,
                size: AppButtonSize.compact,
                variant: AppButtonVariant.outline,
                onPressed: enabled ? onAdd : null,
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        if (attachments.isEmpty)
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              border: Border.all(color: cs.outlineVariant),
              borderRadius: BorderRadius.circular(AppRadius.medium),
            ),
            child: Column(
              children: [
                Icon(Icons.upload_file_outlined, color: cs.onSurfaceVariant),
                const SizedBox(height: AppSpacing.xs),
                Text(emptyText),
              ],
            ),
          )
        else
          ...attachments.map(
            (attachment) => ListTile(
              leading: attachment.state == AppAttachmentState.processing
                  ? const CircularProgressIndicator(strokeWidth: 2)
                  : attachment.preview == null
                  ? Icon(
                      attachment.state == AppAttachmentState.failed
                          ? Icons.error_outline
                          : Icons.description_outlined,
                      color: attachment.state == AppAttachmentState.failed
                          ? cs.error
                          : null,
                    )
                  : CircleAvatar(foregroundImage: attachment.preview),
              title: Text(attachment.name, overflow: TextOverflow.ellipsis),
              subtitle: Text(
                attachment.errorText ?? attachment.sizeLabel ?? '',
              ),
              onTap: attachment.state == AppAttachmentState.ready
                  ? () => onPreview?.call(attachment)
                  : null,
              trailing: !readOnly && onRemove != null
                  ? IconButton(
                      onPressed: enabled ? () => onRemove!(attachment) : null,
                      tooltip: materialClearLabel(context),
                      icon: const Icon(Icons.close),
                    )
                  : null,
            ),
          ),
      ],
    );
  }
}

/// Range mode of the approved calendar infrastructure; storage stays Gregorian.
Future<DateTimeRange?> showAppDateRangePicker({
  required BuildContext context,
  required DateTime firstDate,
  required DateTime lastDate,
  DateTimeRange? initialDateRange,
}) async {
  var start = initialDateRange?.start, end = initialDateRange?.end;
  final material = MaterialLocalizations.of(context);
  return showDialog<DateTimeRange>(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (context, setState) => AppDialog(
        title: material.dateRangePickerHelpText,
        content: AppDateRangePicker(
          startLabel: material.dateRangeStartLabel,
          endLabel: material.dateRangeEndLabel,
          start: start,
          end: end,
          firstDate: firstDate,
          lastDate: lastDate,
          onChanged: (a, b) => setState(() {
            start = a;
            end = b;
          }),
        ),
        actions: [
          AppButton(
            label: material.cancelButtonLabel,
            variant: AppButtonVariant.outline,
            onPressed: () => Navigator.pop(dialogContext),
          ),
          AppButton(
            label: material.okButtonLabel,
            onPressed: start == null || end == null || start!.isAfter(end!)
                ? null
                : () => Navigator.pop(
                    dialogContext,
                    DateTimeRange(start: start!, end: end!),
                  ),
          ),
        ],
      ),
    ),
  );
}
