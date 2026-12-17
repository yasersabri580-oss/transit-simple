part of 'document_layout.dart';

/// Stable, locale-independent identifiers; the dimensions occur only here.
/// Width/height refer to unrotated physical paper, never to a viewport.
enum DocumentPaper {
  a4(210, 297), a5(148, 210),
  a0(841, 1189), a1(594, 841), a2(420, 594), a3(297, 420),
  a6(105, 148), a7(74, 105),
  isoB4(250, 353), isoB5(176, 250),
  letter(215.9, 279.4), legal(215.9, 355.6),
  thermal58(58, null), thermal80(80, null),
  label40x30(40, 30), label50x30(50, 30),
  label60x40(60, 40), label100x150(100, 150),
  custom(null, null), customLabel(null, null), customContinuous(null, null);

  const DocumentPaper(this.nominalWidthMm, this.nominalHeightMm);
  final double? nominalWidthMm, nominalHeightMm;

  /// Keep historical menus, intent contracts and V1–V4 wire values exact.
  static const legacyValues = [a4, a5];
  bool get isLegacy => legacyValues.contains(this);
  bool get isContinuous => this == thermal58 || this == thermal80 ||
      this == customContinuous;
  bool get isCustom => this == custom || this == customLabel ||
      this == customContinuous;
  double get widthMm => nominalWidthMm ??
      (throw StateError('Custom paper requires a physical specification'));
  double get heightMm => nominalHeightMm ??
      (throw StateError('Paper has no preset fixed height'));
}

enum DocumentPaperHeightMode { fixed, automatic }

/// Physical resource bounds for paper only. Existing V1–V4 element limits
/// and projected-node/text budgets remain unchanged.
abstract final class DocumentPaperLimits {
  static const double minDimensionMm = 20;
  static const double maxDimensionMm = 2000;
  static const double maxAreaMm2 = 2400000;
  static const double maxInsetMm = 1000;
}

/// Immutable physical paper contract, shared by legacy and universal drafts.
/// Insets are physical sides of the oriented page, not logical start/end.
/// Printable insets are optional design constraints, never printer detection.
class DocumentPaperSpec {
  factory DocumentPaperSpec({
    required DocumentPaper preset,
    double? widthMm,
    double? heightMm,
    DocumentPaperHeightMode? heightMode,
    DocumentInsets margins = const DocumentInsets(),
    DocumentInsets? printableInsets,
  }) {
    final mode = heightMode ?? (preset.isContinuous
        ? DocumentPaperHeightMode.automatic : DocumentPaperHeightMode.fixed);
    if ((mode == DocumentPaperHeightMode.automatic) != preset.isContinuous) {
      throw ArgumentError('Paper preset and height mode disagree');
    }
    final w = widthMm ?? preset.nominalWidthMm;
    final h = heightMm ?? preset.nominalHeightMm;
    if (w == null || !_validDimension(w) ||
        (preset.nominalWidthMm != null && w != preset.nominalWidthMm)) {
      throw ArgumentError('Invalid physical paper width');
    }
    if (mode == DocumentPaperHeightMode.fixed) {
      if (h == null || !_validDimension(h) ||
          (preset.nominalHeightMm != null && h != preset.nominalHeightMm) ||
          w * h > DocumentPaperLimits.maxAreaMm2) {
        throw ArgumentError('Invalid physical paper height or area');
      }
    } else if (h != null) {
      throw ArgumentError('Automatic paper must not declare a height');
    }
    _checkInsets(margins);
    if (printableInsets != null) _checkInsets(printableInsets);
    final result = DocumentPaperSpec._(preset, w, h, mode, margins, printableInsets);
    // At least one possible fixed orientation must have positive content.
    // The draft validates the actual chosen orientation without changing it.
    if (!result._fits(DocumentOrientation.portrait) &&
        (mode == DocumentPaperHeightMode.automatic ||
         !result._fits(DocumentOrientation.landscape))) {
      throw ArgumentError('Paper insets leave no content area');
    }
    return result;
  }

  const DocumentPaperSpec._(this.preset, this.baseWidthMm, this.baseHeightMm,
    this.heightMode, this.margins, this.printableInsets);

  final DocumentPaper preset;
  final double baseWidthMm;
  final double? baseHeightMm;
  final DocumentPaperHeightMode heightMode;
  final DocumentInsets margins;
  final DocumentInsets? printableInsets;

  bool get hasFixedHeight => heightMode == DocumentPaperHeightMode.fixed;
  static bool _validDimension(double v) => v.isFinite &&
      v >= DocumentPaperLimits.minDimensionMm &&
      v <= DocumentPaperLimits.maxDimensionMm;
  static void _checkInsets(DocumentInsets i) {
    for (final side in DocumentSide.values) {
      final v = i.at(side);
      if (!v.isFinite || v < 0 || v > DocumentPaperLimits.maxInsetMm) {
        throw ArgumentError('Invalid physical paper inset');
      }
    }
  }
  DocumentInsets get contentInsets {
    final p = printableInsets;
    if (p == null) return margins;
    return DocumentInsets(top: math.max(margins.top, p.top),
      right: math.max(margins.right, p.right),
      bottom: math.max(margins.bottom, p.bottom),
      left: math.max(margins.left, p.left));
  }
  bool _fits(DocumentOrientation orientation) {
    if (!hasFixedHeight && orientation == DocumentOrientation.landscape) {
      return false;
    }
    final w = orientation == DocumentOrientation.portrait
        ? baseWidthMm : baseHeightMm!;
    final h = orientation == DocumentOrientation.portrait
        ? baseHeightMm : baseWidthMm;
    final i = contentInsets;
    return w > i.left + i.right && (h == null || h > i.top + i.bottom);
  }
  void validateOrientation(DocumentOrientation orientation) {
    if (!_fits(orientation)) {
      throw ArgumentError('Invalid paper orientation or content area');
    }
  }
  double orientedWidthMm(DocumentOrientation orientation) {
    validateOrientation(orientation);
    return orientation == DocumentOrientation.portrait
        ? baseWidthMm : baseHeightMm!;
  }
  double? orientedHeightMm(DocumentOrientation orientation) {
    validateOrientation(orientation);
    return orientation == DocumentOrientation.portrait
        ? baseHeightMm : baseWidthMm;
  }
  double contentWidthMm(DocumentOrientation orientation) {
    final i = contentInsets;
    return orientedWidthMm(orientation) - i.left - i.right;
  }
  DocumentPhysicalRect physicalRect(DocumentOrientation orientation) {
    final h = orientedHeightMm(orientation);
    if (h == null) throw StateError('Continuous height is not resolved (T05.9.2)');
    return DocumentPhysicalRect(0, 0, orientedWidthMm(orientation), h);
  }
  DocumentPhysicalRect _insetRect(DocumentOrientation orientation, DocumentInsets i) {
    final rect = physicalRect(orientation);
    return DocumentPhysicalRect(i.left, i.top,
      rect.width - i.left - i.right, rect.height - i.top - i.bottom);
  }
  DocumentPhysicalRect marginRect(DocumentOrientation orientation) =>
      _insetRect(orientation, margins);
  DocumentPhysicalRect? printableRect(DocumentOrientation orientation) =>
      printableInsets == null ? null : _insetRect(orientation, printableInsets!);
  DocumentPhysicalRect contentRect(DocumentOrientation orientation) =>
      _insetRect(orientation, contentInsets);

  DocumentPaperSpec withPreset(DocumentPaper value) => DocumentPaperSpec(
    preset: value, margins: margins, printableInsets: printableInsets);
}
