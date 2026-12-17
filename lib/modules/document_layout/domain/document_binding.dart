import 'document_data.dart';
import 'document_layout.dart' show DocumentLayoutDraft, documentRichTextDependencies;

/// Runtime-only types. No DB, API, sync, posting, codec or renderer dependency.
/// Business authorization and source selection remain the caller's responsibility.
enum BindingSource { local, server }

enum BindingType {
  text,
  integer,
  money,
  quantity,
  date,
  dateTime,
  status,
  boolean,
  reference,
  image,
  source,
}

enum BindingTime { recorded, beforeOperation, afterOperation, current, period }

enum BindingAvailability { enabled, unresolved, unsupported }

enum BindingState {
  available,
  missing,
  nullValue,
  denied,
  empty,
  partial,
  truncated,
  incompatible,
  unsupported,
}

final class BindingLabels {
  const BindingLabels(this.fa, this.ps, this.en);
  final String fa, ps, en;
  String forLocale(String locale) => locale.startsWith('fa')
      ? fa
      : locale.startsWith('ps') || locale.startsWith('pa')
      ? ps
      : en;
}

bool _id(String value) => RegExp(r'^[A-Za-z0-9_.-]{1,128}$').hasMatch(value);
bool _text(String value) =>
    documentValidDataText(value, DocumentWireLimits.textUnits);
void _require(bool condition, String code) {
  if (!condition) throw StateError(code); // No live values in diagnostics.
}

String bindingExactDecimal(BigInt minor, int precision) {
  _require(precision >= 0 && precision <= 12, 'binding.precision');
  final digits = minor.abs().toString().padLeft(precision + 1, '0');
  final sign = minor.isNegative ? '-' : '';
  if (precision == 0) return sign + digits;
  final split = digits.length - precision;
  return '$sign${digits.substring(0, split)}.${digits.substring(split)}';
}

final class BindingMoney {
  BindingMoney(this.minor, this.currencyId, this.code, this.precision) {
    _require(
      _id(currencyId) &&
          RegExp(r'^[A-Z]{3}$').hasMatch(code) &&
          precision >= 0 &&
          precision <= 6 &&
          minor.bitLength <= 256,
      'binding.money',
    );
  }
  final BigInt minor;
  final String currencyId, code;
  final int precision;
  String get decimal => bindingExactDecimal(minor, precision);
}

final class BindingQuantity {
  BindingQuantity(this.scaled, this.scale, this.unitId) {
    _require(
      scale >= 0 && scale <= 12 && _id(unitId) && scaled.bitLength <= 256,
      'binding.quantity',
    );
  }
  final BigInt scaled;

  /// Decimal places, not a conversion factor. Never re-rate historical cargo.
  final int scale;
  final String unitId;
  String get decimal => bindingExactDecimal(scaled, scale);
  /// Display only; preserve exact scaled value for comparisons and totals.
  String get compactDecimal {
    var value = decimal;
    if (!value.contains('.')) return value;
    while (value.endsWith('0')) {
      value = value.substring(0, value.length - 1);
    }
    return value.endsWith('.') ? value.substring(0, value.length - 1) : value;
  }
}

final class BindingReference {
  BindingReference(this.kind, this.id, this.label) {
    _require(_id(kind) && _id(id) && _text(label), 'binding.reference');
  }
  final String kind, id, label;
}

/// An already-authorized managed asset reference, not bytes, URL or file path.
/// Actual image resolution is deferred; a reference is never uploaded by binding.
final class BindingImage {
  BindingImage(this.assetId) {
    _require(_id(assetId), 'binding.image');
  }
  final String assetId;
}

final class BindingValue {
  BindingValue(this.type, this.value) {
    final valid = switch (type) {
      BindingType.text => value is String && _text(value as String),
      BindingType.integer =>
        value is BigInt && (value as BigInt).bitLength <= 256,
      BindingType.money => value is BindingMoney,
      BindingType.quantity => value is BindingQuantity,
      BindingType.date =>
        value is String &&
            RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(value as String) &&
            DateTime.tryParse(
                  value as String,
                )?.toIso8601String().substring(0, 10) ==
                value,
      BindingType.dateTime => value is DateTime && (value as DateTime).isUtc,
      BindingType.status => value is String && _id(value as String),
      BindingType.boolean => value is bool,
      BindingType.reference => value is BindingReference,
      BindingType.image => value is BindingImage,
      BindingType.source => value is BindingSource,
    };
    _require(valid, 'binding.type');
  }
  final BindingType type;
  final Object value;
}

final class BindingField {
  BindingField({
    required this.id,
    required this.type,
    required this.labels,
    required this.provenance,
    required this.time,
    required Set<String> kinds,
    required Set<BindingSource> sources,
    this.availability = BindingAvailability.unresolved,
    Set<String> choiceTokens = const {},
  }) : choiceTokens = Set.unmodifiable(choiceTokens),
       kinds = Set.unmodifiable(kinds),
       sources = Set.unmodifiable(sources) {
    _require(
      _id(id) &&
          provenance.isNotEmpty &&
          _text(provenance) &&
          this.kinds.isNotEmpty &&
          this.kinds.every(_id) &&
          this.sources.isNotEmpty &&
          [
            labels.fa,
            labels.ps,
            labels.en,
          ].every((v) => v.isNotEmpty && _text(v)),
      'binding.definition',
    );
  }
  final String id, provenance;
  final BindingType type;
  final Set<String> choiceTokens;
  final BindingLabels labels;
  final BindingTime time;
  final Set<String> kinds;
  final Set<BindingSource> sources;
  final BindingAvailability availability;
  bool permits(BindingRequest request) =>
      availability == BindingAvailability.enabled &&
      kinds.contains(request.kind) &&
      sources.contains(request.source);
}

final class BindingDataset {
  BindingDataset({
    required this.id,
    required this.labels,
    required this.provenance,
    required this.time,
    required Set<String> kinds,
    required Set<BindingSource> sources,
    required Iterable<BindingField> columns,
    this.availability = BindingAvailability.unresolved,
  }) : kinds = Set.unmodifiable(kinds),
       sources = Set.unmodifiable(sources),
       columns = _unique(columns) {
    _require(
      _id(id) &&
          provenance.isNotEmpty &&
          _text(provenance) &&
          this.kinds.isNotEmpty &&
          this.kinds.every(_id) &&
          this.sources.isNotEmpty &&
          this.columns.isNotEmpty &&
          this.columns.length <= 128 &&
          [
            labels.fa,
            labels.ps,
            labels.en,
          ].every((v) => v.isNotEmpty && _text(v)),
      'binding.dataset',
    );
  }
  final String id, provenance;
  final BindingLabels labels;
  final BindingTime time;
  final Set<String> kinds;
  final Set<BindingSource> sources;
  final Map<String, BindingField> columns;
  final BindingAvailability availability;
  bool permits(BindingRequest r) =>
      availability == BindingAvailability.enabled &&
      kinds.contains(r.kind) &&
      sources.contains(r.source);
}

Map<String, BindingField> _unique(Iterable<BindingField> fields) {
  final result = <String, BindingField>{};
  for (final field in fields) {
    _require(
      !result.containsKey(field.id) && result.length < 512,
      'binding.duplicateOrBudget',
    );
    result[field.id] = field;
  }
  return Map.unmodifiable(result);
}

final class BindingRegistry {
  BindingRegistry({
    required Iterable<BindingField> fields,
    Iterable<BindingDataset> datasets = const [],
  }) : fields = _unique(fields),
       datasets = _datasets(datasets);
  final Map<String, BindingField> fields;
  final Map<String, BindingDataset> datasets;
  static Map<String, BindingDataset> _datasets(
    Iterable<BindingDataset> values,
  ) {
    final result = <String, BindingDataset>{};
    for (final value in values) {
      _require(
        !result.containsKey(value.id) && result.length < 128,
        'binding.duplicateOrBudget',
      );
      result[value.id] = value;
    }
    return Map.unmodifiable(result);
  }
}

/// Explicit source and scope. No automatic fallback or scope widening.
final class BindingRequest {
  BindingRequest({
    required this.tenantId,
    required Set<String> branchIds,
    required this.kind,
    required this.documentId,
    required this.source,
  }) : branchIds = Set.unmodifiable(branchIds) {
    _require(
      _id(tenantId) &&
          _id(kind) &&
          _id(documentId) &&
          this.branchIds.isNotEmpty &&
          this.branchIds.length <= 256 &&
          this.branchIds.every(_id),
      'binding.scope',
    );
  }
  final String tenantId, kind, documentId;
  final Set<String> branchIds;
  final BindingSource source;
  bool sameAs(BindingRequest other) =>
      tenantId == other.tenantId &&
      kind == other.kind &&
      documentId == other.documentId &&
      source == other.source &&
      branchIds.length == other.branchIds.length &&
      branchIds.containsAll(other.branchIds);
}

/// Evidence supplied only by the existing authorized feature/read adapter.
/// Not an ACL or a substitute for existing permissions.
final class BindingAuthorization {
  BindingAuthorization({
    required this.sessionIdentity,
    required this.scope,
    required Set<String> permissions,
  }) : permissions = Set.unmodifiable(permissions) {
    _require(
      this.permissions.isNotEmpty &&
          this.permissions.length <= 256 &&
          this.permissions.every(_id),
      'binding.authorizationEvidence',
    );
  }
  final Object sessionIdentity;
  final BindingRequest scope;
  final Set<String> permissions;
}

final class BindingCell {
  BindingCell.available(BindingValue this.value, {this.statusPresentation})
    : state = BindingState.available {
    _require(statusPresentation == null ||
        (value!.type == BindingType.status && _id(statusPresentation!)),
        'binding.statusPresentation');
  }
  BindingCell.unavailable(this.state) : value = null, statusPresentation = null {
    _require(
      state != BindingState.available &&
          state != BindingState.empty &&
          state != BindingState.partial &&
          state != BindingState.truncated,
      'binding.cellState',
    );
  }
  final BindingState state;
  final BindingValue? value;
  /// Authorized, runtime-only operation label key. The raw status value,
  /// code output and typed condition operands remain unchanged.
  final String? statusPresentation;
}

typedef BindingRow = Map<String, BindingCell>;

final class BindingRows {
  BindingRows(this.state, Iterable<BindingRow> input) : rows = _freeze(input) {
    _require(switch (state) {
      BindingState.available => rows.isNotEmpty,
      BindingState.partial || BindingState.truncated => true,
      _ => rows.isEmpty,
    }, 'binding.rowState');
  }
  final BindingState state;
  final List<BindingRow> rows;
  static List<BindingRow> _freeze(Iterable<BindingRow> input) {
    final out = <BindingRow>[];
    var cells = 0;
    for (final row in input) {
      cells += row.length;
      _require(
        out.length < 2000 && row.length <= 128 && cells <= 32000,
        'binding.rowBudget',
      );
      out.add(Map.unmodifiable(row));
    }
    return List.unmodifiable(out);
  }
}

final class BindingSnapshot {
  BindingSnapshot({
    required this.registry,
    required this.request,
    required this.authorization,
    required this.asOf,
    required this.generatedAt,
    Map<String, BindingCell> scalars = const {},
    Map<String, BindingRows> datasets = const {},
    this.coverageUnknown = false,
    this.pendingSync = false,
  }) : scalars = Map.unmodifiable(scalars),
       datasets = Map.unmodifiable(datasets) {
    _require(
      request.sameAs(authorization.scope) && asOf.isUtc && generatedAt.isUtc,
      'binding.context',
    );
    _require(
      this.scalars.length <= 512 && this.datasets.length <= 128,
      'binding.snapshotBudget',
    );
    var cells = this.scalars.length;
    var rows = 0;
    for (final entry in this.scalars.entries) {
      final field = registry.fields[entry.key];
      _require(field != null && field.permits(request), 'binding.unregistered');
      _check(field!, entry.value);
    }
    for (final entry in this.datasets.entries) {
      final dataset = registry.datasets[entry.key];
      _require(
        dataset != null && dataset.permits(request),
        'binding.unregisteredDataset',
      );
      rows += entry.value.rows.length;
      _require(rows <= 2000, 'binding.snapshotBudget');
      for (final row in entry.value.rows) {
        cells += row.length;
        _require(rows <= 2000 && cells <= 32000, 'binding.snapshotBudget');
        for (final cell in row.entries) {
          final field = dataset!.columns[cell.key];
          _require(
            field != null && field.permits(request),
            'binding.unregisteredColumn',
          );
          _check(field!, cell.value);
        }
      }
    }
  }
  final BindingRegistry registry;
  final BindingRequest request;
  final BindingAuthorization authorization;
  final DateTime asOf, generatedAt;
  final Map<String, BindingCell> scalars;
  final Map<String, BindingRows> datasets;
  final bool coverageUnknown, pendingSync;
  static void _check(BindingField field, BindingCell cell) {
    _require(
      cell.value == null || cell.value!.type == field.type,
      'binding.incompatible',
    );
  }

  BindingCell scalar(String id) {
    final field = registry.fields[id];
    if (field == null || !field.permits(request)) {
      return BindingCell.unavailable(BindingState.unsupported);
    }
    return scalars[id] ?? BindingCell.unavailable(BindingState.missing);
  }

  BindingRows rows(String id) {
    final dataset = registry.datasets[id];
    if (dataset == null || !dataset.permits(request)) {
      return BindingRows(BindingState.unsupported, const []);
    }
    return datasets[id] ?? BindingRows(BindingState.missing, const []);
  }

  String sourceLabel(String locale) =>
      (request.source == BindingSource.local
              ? const BindingLabels('محلی', 'ځايي', 'Local')
              : const BindingLabels('سرور', 'سرور', 'Server'))
          .forLocale(locale);
}

/// Request sequencing only; no network, timer or forced sync.
final class BindingLoadTicket {
  BindingLoadTicket._(this.request, this.identity);
  final BindingRequest request;
  final Object identity;
}

final class BindingLoadGate {
  BindingLoadTicket? _active;
  BindingSnapshot? _current;
  BindingSnapshot? get current => _current;
  BindingLoadTicket begin(BindingRequest request, Object identity) {
    _current = null;
    return _active = BindingLoadTicket._(request, identity);
  }

  void cancel() {
    _active = null;
    _current = null;
  }

  bool accept(BindingLoadTicket ticket, BindingSnapshot snapshot) {
    if (!identical(ticket, _active) ||
        !ticket.request.sameAs(snapshot.request) ||
        !identical(ticket.identity, snapshot.authorization.sessionIdentity)) {
      return false;
    }
    _active = null;
    _current = snapshot;
    return true;
  }
}

/// Trusted formatting policy supplied by caller: company calendar/currency
/// display and locale. Invoked once while constructing the projection, not
/// during layout/measurement/render. No default sample or implicit /100.
typedef BindingFormatter =
    String Function(BindingValue value, DocumentValueFormat format);

typedef BindingFieldFormatter = String Function(String id, BindingValue value,
    DocumentValueFormat format, Map<String, BindingCell> cells);

DocumentDataIssue? _issue(BindingState state) => switch (state) {
  BindingState.available => null,
  BindingState.missing => DocumentDataIssue.missing,
  BindingState.nullValue => DocumentDataIssue.nullValue,
  BindingState.denied => DocumentDataIssue.denied,
  BindingState.empty => DocumentDataIssue.empty,
  BindingState.partial => DocumentDataIssue.partial,
  BindingState.truncated => DocumentDataIssue.truncated,
  BindingState.incompatible => DocumentDataIssue.incompatible,
  BindingState.unsupported => DocumentDataIssue.unsupported,
};

bool _compatible(BindingType type, DocumentValueType wire) => switch (wire) {
  DocumentValueType.text => {
    BindingType.text,
    BindingType.reference,
    BindingType.source,
    BindingType.boolean,
    BindingType.dateTime,
  }.contains(type),
  DocumentValueType.money => type == BindingType.money,
  DocumentValueType.number =>
    type == BindingType.integer || type == BindingType.quantity,
  DocumentValueType.date => type == BindingType.date,
  DocumentValueType.status => type == BindingType.status,
};

/// An explicit mapping from an accepted legacy wire slot to a runtime ID.
/// New catalog IDs remain runtime-only until a separately reviewed wire gate.
/// sampleAmount/sampleDate/sampleStatus never resolve to live values.
final class BindingDatasetMapping {
  BindingDatasetMapping(this.id, Map<String, String> columns)
    : columns = Map.unmodifiable(columns);
  final String id;
  final Map<String, String> columns;
}

final class BindingSnapshotProvider implements DocumentRuntimeDataProvider {
  BindingSnapshotProvider({
    required this.snapshot,
    required BindingRequest expected,
    required Object sessionIdentity,
    required this.locale,
    required BindingFormatter formatter,
    BindingFieldFormatter? fieldFormatter,
    Map<String, String> scalarSlots = const {},
    Map<String, BindingDatasetMapping> datasetSlots = const {},
    bool typedConditions = false,
    BindingRows Function(String id, BindingRows rows)? filterRows,
    this.rowLimit = 2000,
  }) {
    _require(
      expected.sameAs(snapshot.request) &&
          identical(sessionIdentity, snapshot.authorization.sessionIdentity) &&
          rowLimit >= 1 &&
          rowLimit <= 2000,
      'binding.projectionScope',
    );
    for (final entry in scalarSlots.entries) {
      final wire = DocumentDataRegistry.wireScalars[entry.key];
      final field = snapshot.registry.fields[entry.value];
      _require(
        wire != null &&
            !entry.key.startsWith('sample') &&
            field != null &&
            field.permits(expected) &&
            _compatible(field.type, wire),
        'binding.scalarSlot',
      );
      _scalars[entry.key] = _project(
        snapshot.scalar(entry.value),
        wire!,
        fieldFormatter == null ? formatter :
          (value, format) => fieldFormatter(entry.value, value, format, snapshot.scalars),
        typedConditions,
      );
      _labels[entry.key] = field!.labels.forLocale(locale);
    }
    for (final entry in datasetSlots.entries) {
      final wire = DocumentDataRegistry.wireDatasets.containsKey(entry.key)
          ? documentWireRowFields(entry.key) : null;
      final dataset = snapshot.registry.datasets[entry.value.id];
      _require(
        wire != null && dataset != null && dataset.permits(expected),
        'binding.datasetSlot',
      );
      final mapping = entry.value.columns;
      for (final column in mapping.entries) {
        final field = dataset!.columns[column.value];
        final type = wire![column.key];
        _require(
          type != null &&
              field != null &&
              field.permits(expected) &&
              _compatible(field.type, type),
          'binding.columnSlot',
        );
        _labels.putIfAbsent(column.key, () => field!.labels.forLocale(locale));
      }
      _inlineColumns[entry.key] = Set.unmodifiable(mapping.keys);
      final rows = snapshot.rows(entry.value.id);
      final result = filterRows?.call(entry.value.id, rows) ?? rows;
      _states[entry.key] = _issue(result.state);
      if (result.state == BindingState.available ||
          result.state == BindingState.empty ||
          result.state == BindingState.partial ||
          result.state == BindingState.truncated) {
        _rows[entry.key] = List.unmodifiable([
          for (final row in result.rows.take(rowLimit))
            Map<String, DocumentValue>.unmodifiable({
              for (final column in mapping.entries)
                column.key: _project(
                  row[column.value] ??
                      BindingCell.unavailable(BindingState.missing),
                  wire![column.key]!,
                  (value, format) {
                    final id = column.value;
                    if (id.startsWith('cf.')) {
                      final raw = value.value;
                      if (raw is BindingQuantity && raw.unitId == 'number') {
                        return format == DocumentValueFormat.signed && raw.scaled > BigInt.zero
                            ? '+' + raw.decimal : raw.decimal;
                      }
                      final label = row[id + '.label']?.value?.value;
                      if (label is String) return label;
                    }
                    return fieldFormatter?.call(id, value, format, row) ?? formatter(value, format);
                  },
                  typedConditions,
                  optionalInvalid: column.key.startsWith('cf.'),
                ),
            }),
        ]);
        if (result.rows.length > rowLimit) {
          _states[entry.key] = DocumentDataIssue.truncated;
        }
      }
    }
  }
  final BindingSnapshot snapshot;
  final String locale;
  @override
  final int rowLimit;
  final _scalars = <String, DocumentValue>{};
  final _rows = <String, List<DocumentDataRow>>{};
  final _states = <String, DocumentDataIssue?>{};
  final _labels = <String, String>{};
  final _inlineColumns = <String, Set<String>>{};

  /// Only slots authorized and mapped at snapshot projection.
  bool hasInlineScalar(String id) => _scalars.containsKey(id);
  bool hasInlineColumn(String dataset, String id) =>
      _inlineColumns[dataset]?.contains(id) ?? false;
  static DocumentRuntimeValue _project(
    BindingCell cell,
    DocumentValueType type,
    BindingFormatter format,
    bool typedConditions, {bool optionalInvalid = false}
  ) {
    if (cell.value == null) {
      // Preserve the exact incompatible diagnostic in snapshot rows. Optional
      // custom data is absent in output rather than a synthetic number/token.
      return DocumentRuntimeValue(type, '', issue:
          optionalInvalid && cell.state == BindingState.incompatible
              ? DocumentDataIssue.nullValue : _issue(cell.state));
    }
    final value = cell.value!;
    final result = DocumentRuntimeValue(
      type,
      format(value, DocumentValueFormat.standard),
      comparisonCurrency: value.value is BindingMoney
          ? (value.value as BindingMoney).code : null,
      compareToOperand: typedConditions
          ? (operand) => _compare(value, operand)
          : null,
      signedText: documentFormatAllowed(DocumentValueFormat.signed, type)
          ? format(value, DocumentValueFormat.signed)
          : null,
      codeText: documentFormatAllowed(DocumentValueFormat.code, type)
          ? format(value, DocumentValueFormat.code)
          : null,
    );
    if (!result.valid) {
      return DocumentRuntimeValue(
        type,
        '',
        issue: DocumentDataIssue.incompatible,
      );
    }
    return result;
  }

  static int? _compare(BindingValue value, DocumentValue operand) {
    final raw = value.value;
    return switch (raw) {
      final BindingMoney money
          when operand.currency == money.code && operand.precision != null =>
        (money.minor * BigInt.from(10).pow(operand.precision!)).compareTo(
          BigInt.from(operand.value as int) *
              BigInt.from(10).pow(money.precision),
        ),
      final BigInt number when operand.value is num =>
        _compareNumber(number, operand.value as num),
      final BindingQuantity quantity when operand.value is num =>
        _compareQuantity(quantity, operand.value as num),
      final String text when operand.value is String => text.compareTo(
        operand.value as String,
      ),
      final bool yes when operand.value == 'true' || operand.value == 'false' =>
        yes == (operand.value == 'true') ? 0 : 1,
      _ => null,
    };
  }

  // A fractional bounded literal is compared against its integer floor,
  // never by converting the potentially enormous source integer to double.
  static int _compareNumber(BigInt number, num operand) {
    final floor = operand.floor();
    final order = number.compareTo(BigInt.from(floor));
    return order == 0 && operand != floor ? -1 : order;
  }

  static int? _compareQuantity(BindingQuantity quantity, num operand) {
    final parts = RegExp(r'^(-?)(\d+)(?:\.(\d+))?(?:[eE]([+-]?\d+))?$')
        .firstMatch(operand.toString());
    if (parts == null) return null;
    final fraction = parts.group(3) ?? '';
    final exponent = int.parse(parts.group(4) ?? '0');
    final decimal = BigInt.parse('${parts.group(1)}${parts.group(2)}$fraction');
    final shift = quantity.scale + exponent - fraction.length;
    return shift >= 0
        ? quantity.scaled.compareTo(decimal * BigInt.from(10).pow(shift))
        : (quantity.scaled * BigInt.from(10).pow(-shift)).compareTo(decimal);
  }

  @override
  DocumentValue? scalar(String id) =>
      _scalars[id] ??
      (DocumentDataRegistry.wireScalars[id] == null
          ? null
          : DocumentRuntimeValue(
              DocumentDataRegistry.wireScalars[id]!,
              '',
              issue: DocumentDataIssue.unsupported,
            ));
  @override
  List<DocumentDataRow>? rows(String dataset) => _rows[dataset];
  @override
  DocumentDataIssue? datasetIssue(String id) =>
      _states.containsKey(id) ? _states[id] : DocumentDataIssue.unsupported;
  @override
  String format(
    DocumentValue value, {
    DocumentValueFormat format = DocumentValueFormat.standard,
  }) {
    if (value is! DocumentRuntimeValue || !value.valid) return missingLabel;
    return switch (format) {
      DocumentValueFormat.standard => value.standardText,
      DocumentValueFormat.signed => value.signedText ?? missingLabel,
      DocumentValueFormat.code => value.codeText ?? missingLabel,
    };
  }

  @override
  String label(String field) =>
      _labels[field] ?? issueLabel(DocumentDataIssue.unsupported);
  @override
  String get missingLabel => issueLabel(DocumentDataIssue.missing);
  @override
  String get emptyLabel => issueLabel(DocumentDataIssue.empty);
  @override
  String get truncatedLabel => issueLabel(DocumentDataIssue.truncated);
  @override
  String issueLabel(DocumentDataIssue issue) => (switch (issue) {
    DocumentDataIssue.missing => const BindingLabels(
      'اطلاعات موجود نیست',
      'معلومات نشته',
      'Data unavailable',
    ),
    DocumentDataIssue.nullValue => const BindingLabels('—', '—', '—'),
    DocumentDataIssue.denied => const BindingLabels(
      'دسترسی مجاز نیست',
      'لاسرسی نشته',
      'Access denied',
    ),
    DocumentDataIssue.empty => const BindingLabels(
      'ردیفی نیست',
      'کتار نشته',
      'No rows',
    ),
    DocumentDataIssue.partial => const BindingLabels(
      'اطلاعات ناقص',
      'نیمګړي معلومات',
      'Partial data',
    ),
    DocumentDataIssue.truncated => const BindingLabels(
      'سقف نمایش داده',
      'د ښودلو حد',
      'Data limit reached',
    ),
    DocumentDataIssue.unsupported => const BindingLabels(
      'پشتیبانی نمی‌شود',
      'نه ملاتړ کېږي',
      'Unsupported binding',
    ),
    DocumentDataIssue.incompatible => const BindingLabels(
      'اطلاعات ناسازگار',
      'نامتوافق معلومات',
      'Incompatible data',
    ),
    DocumentDataIssue.widthOverflow => const BindingLabels(
      'عرض کافی نیست',
      'پلنوالی بسنه نه کوي',
      'Insufficient width',
    ),
  }).forLocale(locale);
}

/// Check inline dependencies against the actual selected kind registry.
bool documentRichTextRegistryCompatible(DocumentLayoutDraft draft,BindingRegistry registry) {
  final keys=<String>{...registry.fields.keys,
    for(final dataset in registry.datasets.values)
      for(final id in dataset.columns.keys) '${dataset.id}/$id'};
  return keys.containsAll(documentRichTextDependencies(draft));
}
