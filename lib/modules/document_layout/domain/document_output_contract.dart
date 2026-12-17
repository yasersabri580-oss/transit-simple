// T07.01: transient output contracts; no persistence, pagination or paint.
import 'dart:async';

import 'document_data.dart';
import 'document_layout.dart';

enum OutputPurpose { preview, pdf, print }

enum OutputStage { resolve, layout, render, encode, finish }

enum OutputCoverage { complete, partial, denied, unknown, truncated }

enum OutputInputKind { synthetic, authorized }

enum OutputIssue {
  cancelled,
  invalidInput,
  incompleteCoverage,
  staleInput,
  invalidBatch,
  resourceLimit,
  invalidPage,
  unresolvedLayout,
  unsupported,
  outputFailure,
  oversizedElement,
  unsupportedBreak,
  nonConvergentPagination,
  oversizedRow,
  outputBusy,
  fileExists,
  accessDenied,
  diskFull,
  printerUnavailable,
  paperMismatch,
}

final class DocumentOutputException implements Exception {
  const DocumentOutputException(
    this.issue, {
    this.sourceId,
    this.pageIndex,
    this.geometryIssue,
    this.dataIssue,
    this.causeType,
    this.renderPhase,
    this.renderCode,
    this.paginationCode,
    this.rowOrdinal,
    this.cleanupPending = false,
    this.operationStage,
  });
  final OutputIssue issue;
  final int? sourceId, pageIndex;
  final DocumentGeometryIssue? geometryIssue;
  final DocumentDataIssue? dataIssue;
  /// Runtime type only; never retain the original exception payload.
  final String? causeType;
  final String? renderPhase, renderCode, paginationCode;
  final int? rowOrdinal;
  final String? operationStage;

  /// An independent cleanup problem must not erase the original issue.
  final bool cleanupPending;

  DocumentOutputException withCleanupPending() => withContext(cleanup: true);

  /// Preserve existing detailed diagnostics when outer boundaries add context.
  DocumentOutputException withContext({String? stage, int? page, bool cleanup = false}) => DocumentOutputException(
    issue,
    sourceId: sourceId,
    pageIndex: pageIndex ?? page,
    geometryIssue: geometryIssue,
    dataIssue: dataIssue,
    causeType: causeType,
    renderPhase: renderPhase,
    renderCode: renderCode,
    paginationCode: paginationCode,
    rowOrdinal: rowOrdinal,
    cleanupPending: cleanupPending || cleanup,
    operationStage: operationStage ?? stage,
  );

  // No business values, row IDs, paths or scope tokens in diagnostic strings.
  @override
  String toString() => 'DocumentOutputException(${issue.name})';
}

void _requireOutput(bool condition, OutputIssue issue) {
  if (!condition) throw DocumentOutputException(issue);
}

/// Cancellation is cooperative. Adapters must also observe the signal during
/// IO and release their lease/resources. No success may publish after cancel.
final class OutputCancellation {
  final _signal = Completer<void>();
  bool get isCancelled => _signal.isCompleted;
  Future<void> get whenCancelled => _signal.future;
  void cancel() {
    if (!_signal.isCompleted) _signal.complete();
  }

  void check() => _requireOutput(!isCancelled, OutputIssue.cancelled);
}

/// Non-persisted job settings; neither quality nor preview zoom affects layout.
final class DocumentOutputOptions {
  DocumentOutputOptions({required this.purpose, int? rasterDpi})
    : rasterDpi = rasterDpi ?? (purpose == OutputPurpose.preview ? 96 : 300) {
    _requireOutput(
      supportedDpi.contains(this.rasterDpi),
      OutputIssue.invalidInput,
    );
  }
  static const supportedDpi = {96, 150, 200, 203, 300, 450, 600};
  final OutputPurpose purpose;
  final int rasterDpi;
}

/// Opaque identity represents a pinned, consistent source session and scope.
/// A token is not authorization: the future T06 adapter must revalidate the
/// tenant/branch/permissions/source/filter/order/cutoff before each read/export.
/// Synthetic input is only for isolated development and explicitly labeled UI.
final class DocumentOutputInput {
  DocumentOutputInput({
    required this.identity,
    required this.kind,
    required this.asOf,
    required this.coverage,
    this.pendingSync = false,
    this.sourceLabel,
    this.authorizedScopeIsCurrent,
    this.allowUnverifiedCoverage = false,
  }) {
    _requireOutput(asOf.isUtc, OutputIssue.invalidInput);
    _requireOutput(
      kind == OutputInputKind.synthetic || authorizedScopeIsCurrent != null,
      OutputIssue.invalidInput,
    );
  }
  final Object identity;
  final OutputInputKind kind;
  final DateTime asOf;
  final OutputCoverage coverage;
  final bool pendingSync;
  final String? sourceLabel;

  /// A real input must retain the captured business authorization, not merely
  /// an output-preference scope. Checked again around every output operation.
  final bool Function()? authorizedScopeIsCurrent;
  /// Explicit acknowledgement of unknown local device coverage only.
  /// Denied, partial and truncated selected data remain blocking.
  final bool allowUnverifiedCoverage;
  bool get canRender => coverage == OutputCoverage.complete ||
      (kind == OutputInputKind.authorized && allowUnverifiedCoverage &&
       coverage == OutputCoverage.unknown);

  bool get isCurrent => authorizedScopeIsCurrent?.call() ??
      (kind == OutputInputKind.synthetic);

  void requireComplete() {
    _requireOutput(isCurrent, OutputIssue.staleInput);
    _requireOutput(
      canRender,
      OutputIssue.incompleteCoverage,
    );
  }
}

final class DocumentOutputRequest {
  DocumentOutputRequest({
    required this.draft,
    required this.templateRevision,
    required this.input,
    required this.options,
    this.allowRichText = false,
  }) {
    _requireOutput(
      draft.portable != null &&
          draft.usesUniversalPaper &&
          templateRevision.trim().isNotEmpty &&
          (allowRichText || !draft.elements.any(documentElementHasRichText)),
      OutputIssue.invalidInput,
    );
  }
  final DocumentLayoutDraft draft;
  final String templateRevision;
  final DocumentOutputInput input;
  final DocumentOutputOptions options;
  final bool allowRichText;
}

/// One ordered dataset within the pinned input. Count is the authorized
/// population for the selected scope, not a guessed UI total. A legitimate
/// narrower report is a different source scope; partial is never complete.
final class OutputDatasetLease {
  OutputDatasetLease({
    required this.input,
    required this.datasetId,
    required this.rowCount,
  }) {
    input.requireComplete();
    _requireOutput(
      datasetId.trim().isNotEmpty && rowCount >= 0,
      OutputIssue.invalidInput,
    );
  }
  final DocumentOutputInput input;
  final String datasetId;
  final int rowCount;
}

/// Existing typed document values, not a new data model or financial formula.
/// The adapter must provide immutable values/formatting for the pinned session.
final class OutputOrderedRow {
  OutputOrderedRow({
    required this.identity,
    required this.ordinal,
    required DocumentDataRow values,
  }) : values = Map.unmodifiable(values) {
    _requireOutput(
      identity.isNotEmpty && ordinal > 0 && this.values.length <= 128,
      OutputIssue.invalidBatch,
    );
  }
  final String identity;
  final int ordinal; // Global, one-based within the dataset.
  final DocumentDataRow values;
}

final class OutputRowBatch {
  OutputRowBatch({
    required this.lease,
    required this.firstOrdinal,
    required Iterable<OutputOrderedRow> rows,
    required this.isLast,
  }) : rows = _bounded(rows) {
    _requireOutput(firstOrdinal > 0, OutputIssue.invalidBatch);
  }
  static const maxRows = 500;
  static const maxCells = 32000;
  static List<OutputOrderedRow> _bounded(Iterable<OutputOrderedRow> input) {
    final rows = <OutputOrderedRow>[];
    var cells = 0;
    for (final row in input) {
      cells += row.values.length;
      _requireOutput(
        rows.length < maxRows && cells <= maxCells,
        OutputIssue.resourceLimit,
      );
      rows.add(row);
    }
    return List.unmodifiable(rows);
  }

  final OutputDatasetLease lease;
  final int firstOrdinal;
  final List<OutputOrderedRow> rows;
  final bool isLast;
}

/// Future production adapter: sequential, stable, globally ordered reads from
/// the exact lease. No offset queries over changing data, no per-batch sorting.
/// close() is mandatory even on error/cancel; no real adapter in T07.01.
abstract interface class DocumentOutputRows {
  OutputDatasetLease get lease;
  Future<OutputRowBatch> read(
    int firstOrdinal,
    OutputCancellation cancellation,
  );
  Future<void> close();
}

/// Lightweight sequential validation. Cross-batch duplicate *identities*
/// (even with new ordinals) require an exact bounded/spooled identity audit in
/// T07.03/T06 integration; this class only detects local duplicate identities,
/// global ordinal/count gaps/overlap, and lease/final-marker mismatch.
final class OutputBatchCursor {
  OutputBatchCursor(this.lease);
  final OutputDatasetLease lease;
  int _nextOrdinal = 1;
  bool _finished = false;
  int get nextOrdinal => _nextOrdinal;
  bool get finished => _finished;

  void accept(OutputRowBatch batch, OutputCancellation cancellation) {
    cancellation.check();
    lease.input.requireComplete();
    _requireOutput(identical(batch.lease, lease), OutputIssue.staleInput);
    _requireOutput(
      !_finished && batch.firstOrdinal == _nextOrdinal,
      OutputIssue.invalidBatch,
    );
    final count = batch.rows.length;
    final end = _nextOrdinal - 1 + count;
    _requireOutput(
      end <= lease.rowCount &&
          batch.isLast == (end == lease.rowCount) &&
          (count > 0 || (lease.rowCount == 0 && batch.isLast)),
      OutputIssue.invalidBatch,
    );
    final ids = <String>{};
    for (var i = 0; i < count; i++) {
      final row = batch.rows[i];
      _requireOutput(
        row.ordinal == _nextOrdinal + i && ids.add(row.identity),
        OutputIssue.invalidBatch,
      );
    }
    _nextOrdinal += count;
    _finished = batch.isLast;
  }

  void requireFinished() =>
      _requireOutput(_finished, OutputIssue.incompleteCoverage);
}

/// Runtime fragment identity references original authored node and, for a
/// dataset slice, global row ordinals. Its bounds come from shared geometry;
/// it is not a second layout solver. Repeated headers have distinct page IDs.
final class OutputFragment {
  OutputFragment({
    required this.sourceId,
    required this.bounds,
    this.datasetId,
    this.firstOrdinal,
    this.lastOrdinal,
    this.continuation = 0,
  }) {
    _requireOutput(
      bounds.x.isFinite &&
          bounds.y.isFinite &&
          bounds.width.isFinite &&
          bounds.height.isFinite &&
          bounds.width >= 0 &&
          bounds.height >= 0 &&
          continuation >= 0 &&
          ((datasetId == null && firstOrdinal == null && lastOrdinal == null) ||
              (datasetId != null &&
                  datasetId!.isNotEmpty &&
                  firstOrdinal != null &&
                  lastOrdinal != null &&
                  firstOrdinal! > 0 &&
                  lastOrdinal! >= firstOrdinal!)),
      OutputIssue.invalidPage,
    );
  }
  final int sourceId, continuation;
  final DocumentPhysicalRect bounds;
  final String? datasetId;
  final int? firstOrdinal, lastOrdinal;
}

/// Pinned typed rows for one authored dataset occurrence on a physical page.
/// Ordinals and identities are global within its lease; empty is intentional.
final class OutputPageDatasetSlice {
  OutputPageDatasetSlice({
    required this.sourceId,
    required this.datasetId,
    required Iterable<OutputOrderedRow> rows,
    required this.showTableHeader,
  }) : rows = _boundedRows(rows) {
    _requireOutput(datasetId.isNotEmpty, OutputIssue.invalidInput);
    for (var i = 1; i < this.rows.length; i++) {
      _requireOutput(
        this.rows[i].ordinal == this.rows[i - 1].ordinal + 1,
        OutputIssue.invalidBatch,
      );
    }
  }
  static List<OutputOrderedRow> _boundedRows(
    Iterable<OutputOrderedRow> source,
  ) {
    final result = <OutputOrderedRow>[];
    for (final row in source) {
      _requireOutput(result.length < 200, OutputIssue.resourceLimit);
      result.add(row);
    }
    return List.unmodifiable(result);
  }

  final int sourceId;
  final String datasetId;
  final List<OutputOrderedRow> rows;
  final bool showTableHeader;
  int? get firstOrdinal => rows.isEmpty ? null : rows.first.ordinal;
  int? get lastOrdinal => rows.isEmpty ? null : rows.last.ordinal;
}

/// Frozen display cells and header labels from the final page provider.
/// Geometry's projected elements already carry resolved scalar/repeater text.
final class OutputTablePaintData {
  OutputTablePaintData(this.data, Iterable<DocumentResolvedCell> headers)
    : headers = List.unmodifiable(headers);
  final DocumentTableData data;
  final List<DocumentResolvedCell> headers;
}

DocumentResolvedCell documentOutputTableHeader(
  DocumentElement e,
  DocumentDataColumn column,
  DocumentDataProvider provider,
) => DocumentResolvedCell(
  column.title.isEmpty ? provider.label(column.field) : column.title,
  (e.data?.appearance ?? const DocumentCellStyle()).merge(column.header),
);

/// Account for extra formatted display cells as well as the raw-row
/// staging budget. These logical caps are not measured memory guarantees.
final class OutputPaintBudget {
  OutputPaintBudget({this.maxCells = 256000, this.maxUnits = 8000000});
  final int maxCells, maxUnits;
  int _cells = 0, _units = 0;
  void add(int sourceId, OutputTablePaintData table) {
    for (final cell in table.headers.followedBy(
      table.data.rows.expand((r) => r),
    )) {
      if(cell.inline?.canRender==false) throw DocumentOutputException(OutputIssue.incompleteCoverage,sourceId:sourceId);
      _cells += cell.inline?.runs.length ?? 1;
      _units += cell.text.length;
      if (_cells > maxCells || _units > maxUnits) {
        throw DocumentOutputException(
          OutputIssue.resourceLimit,
          sourceId: sourceId,
        );
      }
    }
    _units += table.data.message?.length ?? 0;
    if (_units > maxUnits) {
      throw DocumentOutputException(
        OutputIssue.resourceLimit,
        sourceId: sourceId,
      );
    }
  }

  void accept(DocumentOutputPage page) {
    for (final entry in page.tablePaintData.entries) {
      add(entry.key, entry.value);
    }
    for (final geometry in page.regions.values) {
      for (final element in geometry.elements.values) {
        if (!geometry.physicalPlacements.containsKey(element.id) || element.textRuns.isEmpty) continue;
        final inline = element.resolvedInlineText;
        if (inline == null || !inline.canRender) {
          throw DocumentOutputException(OutputIssue.incompleteCoverage, sourceId: geometry.sourceId(element.id));
        }
        for (final run in inline.runs) {
          _cells++;
          _units += run.text.length;
          if (_cells > maxCells || _units > maxUnits) {
            throw DocumentOutputException(OutputIssue.resourceLimit, sourceId: geometry.sourceId(element.id));
          }
        }
      }
    }
  }
}

/// The same legacy table columns/weights/styles, with no invented business rows.
/// Used by both output measurement and pinned paint; not a new table engine.
DocumentTableData documentOutputStaticTable(DocumentElement e, DocumentDataProvider provider) {
  final locale = provider is DocumentBlankOutputPolicy
      ? (provider as DocumentBlankOutputPolicy).outputLocale
      : 'en';
  String title(DocumentColumn c) {
    final authored = e.columnTitles[c];
    if (authored != null && authored.trim().isNotEmpty) return authored;
    final labels = switch(c) {
      DocumentColumn.item => ['Item', 'جنس', 'توکی'],
      DocumentColumn.quantity => ['Quantity', 'تعداد', 'شمېر'],
      DocumentColumn.unit => ['Unit', 'واحد', 'واحد'],
      DocumentColumn.description => ['Description', 'شرح', 'تشریح'],
    };
    return labels[locale.startsWith('fa') ? 1 :
      (locale.startsWith('pa') || locale.startsWith('ps')) ? 2 : 0];
  }
  return DocumentTableData([
    for (final c in e.columns) DocumentDataColumn(id: c.name, field: c.name,
      title: title(c), weight: e.columnWeights[c] ?? 1,
      header: const DocumentCellStyle(maxLines: 2, bold: true),
      body: const DocumentCellStyle(maxLines: 2)),
  ], const [], const {}, null);
}

/// No provider is retained in the paint plan.
Map<int, OutputTablePaintData> documentPinOutputTables(
  Iterable<DocumentGeometry> regions,
  DocumentDataProvider provider,
) {
  final tables = <int, OutputTablePaintData>{};
  final budget = OutputPaintBudget(maxCells: 32000, maxUnits: 1000000);
  for (final g in regions) {
    for (final e in g.elements.values) {
      if (!g.physicalPlacements.containsKey(e.id) ||
          e.kind != DocumentElementKind.table ||
          (e.data?.dataset == null && !documentBlankOutput(provider)))
        continue;
      final data = e.data?.dataset == null
          ? documentOutputStaticTable(e, provider) : documentTableData(e.data!, provider,elementStyle:e.style);
      if (data.issues.any((i) => documentBlankOutput(provider)
          ? documentBlockingOutputIssue(i) : i != DocumentDataIssue.empty)) {
        throw DocumentOutputException(
          OutputIssue.incompleteCoverage,
          sourceId: g.sourceId(e.id),
        );
      }
      final id = g.sourceId(e.id);
      final frozen = OutputTablePaintData(
        data,
        data.columns.map((c) => documentOutputTableHeader(e, c, provider)),
      );
      budget.add(id, frozen);
      if (tables.containsKey(id)) {
        throw DocumentOutputException(
          OutputIssue.unresolvedLayout,
          sourceId: id,
        );
      }
      tables[id] = frozen;
    }
  }
  return Map.unmodifiable(tables);
}

/// Page-local result of future canonical layout. Geometry retains projected
/// source IDs, measured text constraints and grid borders for the shared paint
/// path. No whole-document list/bitmap requirement in this boundary.
final class DocumentOutputPage {
  DocumentOutputPage({
    required this.index,
    required this.widthMm,
    required this.heightMm,
    required Map<DocumentRegion, DocumentGeometry> regions,
    required Iterable<OutputFragment> fragments,
    Map<int, OutputPageDatasetSlice> datasetSlices = const {},
    Map<int, OutputTablePaintData> tablePaintData = const {},
  }) : regions = Map.unmodifiable(regions),
       fragments = _bounded(fragments),
       datasetSlices = Map.unmodifiable(datasetSlices),
       tablePaintData = Map.unmodifiable(tablePaintData) {
    _requireOutput(
      index >= 0 &&
          widthMm.isFinite &&
          heightMm.isFinite &&
          widthMm > 0 &&
          heightMm > 0 &&
          widthMm <= DocumentPaperLimits.maxDimensionMm &&
          heightMm <= DocumentPaperLimits.maxDimensionMm &&
          widthMm * heightMm <= DocumentPaperLimits.maxAreaMm2,
      OutputIssue.invalidPage,
    );
  }
  static List<OutputFragment> _bounded(Iterable<OutputFragment> source) {
    final result = <OutputFragment>[];
    for (final fragment in source) {
      _requireOutput(result.length < 4096, OutputIssue.resourceLimit);
      result.add(fragment);
    }
    return List.unmodifiable(result);
  }

  final int index; // Zero-based; displayed page number = index + 1.
  final double widthMm, heightMm;
  final Map<DocumentRegion, DocumentGeometry> regions;
  final List<OutputFragment> fragments;
  final Map<int, OutputPageDatasetSlice> datasetSlices;
  final Map<int, OutputTablePaintData> tablePaintData;
}

/// Future preview/PDF/print must consume one pinned plan. Plan implementation
/// may spool or lazily replay; pageCount is final (no provisional PDF numbers).
abstract interface class DocumentOutputPlan {
  DocumentOutputRequest get request;
  int get pageCount;
  Future<DocumentOutputPage> page(int index, OutputCancellation cancellation);
  Future<void> close();
}
