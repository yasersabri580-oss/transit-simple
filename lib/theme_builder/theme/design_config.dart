/// Versioned decorative values accepted from the Design AI gateway.
/// Business colors are deliberately absent from this contract.
enum DesignSurface { approved, cool, warm, neutral }

enum DesignBorder { quiet, defined, none }

enum DesignButton { filled, tonal }

enum DesignIcons { leading, trailing }

enum DesignNavigation { standard, compact }

enum DesignRows { standard, separated }

enum DesignMotion { standard, gentle, still }

final class DesignConfig {
  const DesignConfig._({
    this.surface = DesignSurface.approved,
    this.border = DesignBorder.quiet,
    this.button = DesignButton.filled,
    this.icons = DesignIcons.leading,
    this.navigation = DesignNavigation.standard,
    this.rows = DesignRows.standard,
    this.motion = DesignMotion.standard,
    this.surfaceTint = .5,
    this.elevation = 1,
    this.shadowIntensity = .08,
    this.borderWidth = 1,
    this.borderContrast = .6,
    this.cardRadius = 16,
    this.controlRadius = 12,
    this.dialogRadius = 28,
    this.fieldGap = 16,
    this.cardGap = 12,
    this.sectionGap = 24,
    this.surfacePadding = 16,
    this.controlHeight = 48,
    this.textScale = 1,
    this.headingWeight = 600,
    this.iconSize = 22,
    this.chartStroke = 2.2,
  });

  static const schemaVersion = 1;
  static const approved = DesignConfig._();

  final DesignSurface surface;
  final DesignBorder border;
  final DesignButton button;
  final DesignIcons icons;
  final DesignNavigation navigation;
  final DesignRows rows;
  final DesignMotion motion;
  final double surfaceTint,
      elevation,
      shadowIntensity,
      borderWidth,
      borderContrast,
      cardRadius,
      controlRadius,
      dialogRadius,
      fieldGap,
      cardGap,
      sectionGap,
      surfacePadding,
      controlHeight,
      textScale,
      iconSize,
      chartStroke;
  final int headingWeight;

  factory DesignConfig.fromJson(Map<String, Object?> json) {
    if (json['schemaVersion'] != schemaVersion ||
        json.length != approved.toJson().length) {
      throw const FormatException('Unsupported design configuration');
    }
    T choice<T extends Enum>(String key, List<T> allowed) {
      for (final value in allowed) {
        if (value.name == json[key]) return value;
      }
      throw FormatException('Invalid design choice: $key');
    }

    double number(String key, double min, double max) {
      final value = json[key];
      if (value is! num || !value.isFinite || value < min || value > max) {
        throw FormatException('Out of range design value: $key');
      }
      return value.toDouble();
    }

    final config = DesignConfig._(
      surface: choice('surface', DesignSurface.values),
      border: choice('border', DesignBorder.values),
      button: choice('button', DesignButton.values),
      icons: choice('icons', DesignIcons.values),
      navigation: choice('navigation', DesignNavigation.values),
      rows: choice('rows', DesignRows.values),
      motion: choice('motion', DesignMotion.values),
      surfaceTint: number('surfaceTint', 0, 1),
      elevation: number('elevation', 0, 4),
      shadowIntensity: number('shadowIntensity', 0, .26),
      borderWidth: number('borderWidth', 1, 2),
      borderContrast: number('borderContrast', .55, 1),
      cardRadius: number('cardRadius', 8, 24),
      controlRadius: number('controlRadius', 6, 18),
      dialogRadius: number('dialogRadius', 16, 32),
      fieldGap: number('fieldGap', 12, 22),
      cardGap: number('cardGap', 8, 20),
      sectionGap: number('sectionGap', 20, 32),
      surfacePadding: number('surfacePadding', 12, 22),
      controlHeight: number('controlHeight', 48, 56),
      textScale: number('textScale', 1, 1.12),
      headingWeight: number('headingWeight', 500, 700).toInt(),
      iconSize: number('iconSize', 20, 24),
      chartStroke: number('chartStroke', 1.8, 3.2),
    );
    if (!const [500, 600, 700].contains(json['headingWeight']) ||
        config.controlRadius > config.cardRadius ||
        config.dialogRadius < config.cardRadius ||
        config.sectionGap < config.cardGap ||
        (config.border == DesignBorder.none &&
            (config.elevation == 0 || config.shadowIntensity < .08))) {
      throw const FormatException('Incompatible design values');
    }
    return config;
  }

  Map<String, Object> toJson() => {
    'schemaVersion': schemaVersion,
    'surface': surface.name,
    'border': border.name,
    'button': button.name,
    'icons': icons.name,
    'navigation': navigation.name,
    'rows': rows.name,
    'motion': motion.name,
    'surfaceTint': surfaceTint,
    'elevation': elevation,
    'shadowIntensity': shadowIntensity,
    'borderWidth': borderWidth,
    'borderContrast': borderContrast,
    'cardRadius': cardRadius,
    'controlRadius': controlRadius,
    'dialogRadius': dialogRadius,
    'fieldGap': fieldGap,
    'cardGap': cardGap,
    'sectionGap': sectionGap,
    'surfacePadding': surfacePadding,
    'controlHeight': controlHeight,
    'textScale': textScale,
    'headingWeight': headingWeight,
    'iconSize': iconSize,
    'chartStroke': chartStroke,
  };
}
