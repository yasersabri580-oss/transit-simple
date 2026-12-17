/// Local presentation preferences, never a financial serialization format.
class NumberDisplayPreferences {
  const NumberDisplayPreferences({
    this.groupSeparator = ',',
    this.historicalTerms = const {},
    this.previousDetailLabels = const {},
    this.showPreviousDetailZeroCash = true,
    this.showPreviousDetailNoCash = true,
    this.decimalSeparator = '.',
    bool showBalanceAfterTransaction = false,
    bool? showPartyBalanceAfterTransaction,
    bool? showTreasuryBalanceAfterTransaction,
    this.partyBalanceBesideAmount = false,
  }) : showPartyBalanceAfterTransaction =
           showPartyBalanceAfterTransaction ?? showBalanceAfterTransaction,
       showTreasuryBalanceAfterTransaction =
           showTreasuryBalanceAfterTransaction ?? showBalanceAfterTransaction;

  final Map<String, Map<String, String>> historicalTerms;
  final Map<String, String> previousDetailLabels;
  final bool showPreviousDetailZeroCash, showPreviousDetailNoCash;

  static String defaultPreviousDetailLabel(String locale) => switch (language(locale)) {
    'en' => 'Previous account details',
    'ps' => 'د پخواني حساب جزئیات',
    _ => 'ریز حساب قبلی',
  };
  String previousDetailLabel(String locale) =>
      previousDetailLabels[language(locale)] ?? defaultPreviousDetailLabel(locale);
  static bool validPreviousDetailLabel(String value) => value.isEmpty || validTerm(value);
  NumberDisplayPreferences withPreviousDetailLabel(String locale, String? value) => copyWith(
    previousDetailLabels: {
      ...previousDetailLabels,
      if (value != null) language(locale): value,
    }..removeWhere((key, _) => key == language(locale) && value == null),
  );
  static String language(String locale) => locale.startsWith('en')
      ? 'en'
      : locale.startsWith('ps') || locale.startsWith('pa')
      ? 'ps'
      : 'fa';
  static Map<String, String> defaultHistoricalTerms(String locale) =>
      switch (language(locale)) {
        'fa' => {
          'base': 'بیلانس مشتری بعد از معامله',
          'debtor': 'بدهکار',
          'creditor': 'بستانکار',
          'zero': 'تصفیه‌شده',
        },
        'ps' => {
          'base': 'له معاملې وروسته د پېرودونکي بیلانس',
          'debtor': 'پوروړی',
          'creditor': 'پور ورکوونکی',
          'zero': 'تصفیه شوی',
        },
        _ => {
          'base': 'Customer balance after transaction',
          'debtor': 'Debtor',
          'creditor': 'Creditor',
          'zero': 'Settled',
        },
      };
  Map<String, String> terms(String locale) => {
    ...defaultHistoricalTerms(locale),
    ...?historicalTerms[language(locale)],
  };
  static bool validTerm(String value) =>
      value.trim().isNotEmpty &&
      value.trim() == value &&
      value.runes.length <= 100 &&
      !RegExp(r'[\x00-\x1f\x7f\u202a-\u202e\u2066-\u2069]').hasMatch(value);
  NumberDisplayPreferences withTerms(
    String locale,
    Map<String, String>? terms,
  ) => copyWith(
    historicalTerms: {
      ...historicalTerms,
      if (terms != null) language(locale): Map.unmodifiable(terms),
    }..removeWhere((key, _) => key == language(locale) && terms == null),
  );
  final String groupSeparator;
  final String decimalSeparator;
  final bool partyBalanceBesideAmount;
  final bool showPartyBalanceAfterTransaction;
  final bool showTreasuryBalanceAfterTransaction;
  bool get showBalanceAfterTransaction =>
      showPartyBalanceAfterTransaction || showTreasuryBalanceAfterTransaction;

  NumberDisplayPreferences copyWith({
    bool? partyBalanceBesideAmount,
    bool? showPartyBalanceAfterTransaction,
    bool? showTreasuryBalanceAfterTransaction,
    Map<String, Map<String, String>>? historicalTerms,
    Map<String, String>? previousDetailLabels,
    bool? showPreviousDetailZeroCash,
    bool? showPreviousDetailNoCash,
  }) => NumberDisplayPreferences(
    groupSeparator: groupSeparator,
    partyBalanceBesideAmount: partyBalanceBesideAmount ?? this.partyBalanceBesideAmount,
    historicalTerms: historicalTerms ?? this.historicalTerms,
    previousDetailLabels: previousDetailLabels ?? this.previousDetailLabels,
    showPreviousDetailZeroCash: showPreviousDetailZeroCash ?? this.showPreviousDetailZeroCash,
    showPreviousDetailNoCash: showPreviousDetailNoCash ?? this.showPreviousDetailNoCash,
    decimalSeparator: decimalSeparator,
    showPartyBalanceAfterTransaction:
        showPartyBalanceAfterTransaction ??
        this.showPartyBalanceAfterTransaction,
    showTreasuryBalanceAfterTransaction:
        showTreasuryBalanceAfterTransaction ??
        this.showTreasuryBalanceAfterTransaction,
  );

  static const defaults = NumberDisplayPreferences();
  static const groupingChoices = [',', '.', ' ', '٬', '_', '#', ''];
  static const decimalChoices = ['.', ',', '٫'];

  // Accept visible punctuation and symbols, not digits, letters, signs,
  // control characters or invisible formatting characters.
  static bool validSymbol(String value) {
    if (value.runes.length != 1) return false;
    final rune = value.runes.single;
    final asciiPunctuation =
        (rune >= 33 && rune <= 47) ||
        (rune >= 58 && rune <= 64) ||
        (rune >= 91 && rune <= 96) ||
        (rune >= 123 && rune <= 126);
    const otherSymbols = '؉؊،؛؟٪٫٬۔·•‧∙';
    return (asciiPunctuation || otherSymbols.contains(value)) &&
        !['-', '+', '−', '±', '≈', '%', '‰', '٪', '؉', '؊'].contains(value);
  }

  bool get isValid =>
      previousDetailLabels.entries.every((e) =>
          ['fa', 'ps', 'en'].contains(e.key) && validPreviousDetailLabel(e.value)) &&
      historicalTerms.entries.every(
        (entry) =>
            ['fa', 'ps', 'en'].contains(entry.key) &&
            entry.value.entries.every(
              (term) =>
                  ['base', 'debtor', 'creditor', 'zero'].contains(term.key) &&
                  validTerm(term.value),
            ),
      ) &&
      (groupSeparator.isEmpty ||
          groupSeparator == ' ' ||
          validSymbol(groupSeparator)) &&
      validSymbol(decimalSeparator) &&
      groupSeparator != decimalSeparator;

  factory NumberDisplayPreferences.fromJson(Object? json) {
    if (json is! Map) return defaults;
    final group = json['groupSeparator'];
    final decimal = json['decimalSeparator'];
    final balance = json['showBalanceAfterTransaction'];
    final overrides = <String, Map<String, String>>{};
    final rawTerms = json['historicalTerms'];
    if (rawTerms is Map) {
      for (final locale in ['fa', 'ps', 'en']) {
        final raw = rawTerms[locale];
        if (raw is Map) {
          final terms = <String, String>{};
          for (final key in ['base', 'debtor', 'creditor', 'zero']) {
            final term = raw[key];
            if (term is String && validTerm(term.trim()))
              terms[key] = term.trim();
          }
          if (terms.isNotEmpty) overrides[locale] = Map.unmodifiable(terms);
        }
      }
    }
    final previousLabels = <String, String>{};
    final rawPreviousLabels = json['previousDetailLabels'];
    if (rawPreviousLabels is Map) {
      for (final locale in ['fa', 'ps', 'en']) {
        final value = rawPreviousLabels[locale];
        if (value is String && validPreviousDetailLabel(value)) previousLabels[locale] = value;
      }
    }
    final result = NumberDisplayPreferences(
      previousDetailLabels: Map.unmodifiable(previousLabels),
      showPreviousDetailZeroCash: json['showPreviousDetailZeroCash'] != false,
      showPreviousDetailNoCash: json['showPreviousDetailNoCash'] != false,
      historicalTerms: Map.unmodifiable(overrides),
      groupSeparator: group is String ? group : defaults.groupSeparator,
      decimalSeparator: decimal is String ? decimal : defaults.decimalSeparator,
      showBalanceAfterTransaction: balance is bool ? balance : false,
      partyBalanceBesideAmount: json['partyBalanceBesideAmount'] == true,
      showPartyBalanceAfterTransaction:
          json['showPartyBalanceAfterTransaction'] is bool
          ? json['showPartyBalanceAfterTransaction'] as bool
          : null,
      showTreasuryBalanceAfterTransaction:
          json['showTreasuryBalanceAfterTransaction'] is bool
          ? json['showTreasuryBalanceAfterTransaction'] as bool
          : null,
    );
    return result.isValid ? result : defaults;
  }

  Map<String, Object> toJson() => {
    'historicalTerms': historicalTerms,
    'previousDetailLabels': previousDetailLabels,
    'showPreviousDetailZeroCash': showPreviousDetailZeroCash,
    'showPreviousDetailNoCash': showPreviousDetailNoCash,
    'groupSeparator': groupSeparator,
    'decimalSeparator': decimalSeparator,
    'showBalanceAfterTransaction': showBalanceAfterTransaction,
    'partyBalanceBesideAmount': partyBalanceBesideAmount,
    'showPartyBalanceAfterTransaction': showPartyBalanceAfterTransaction,
    'showTreasuryBalanceAfterTransaction': showTreasuryBalanceAfterTransaction,
  };
}

/// Formats exact canonical decimal strings without converting to double.
/// Rounding belongs to the existing precision-aware caller.
class NumberFormattingService {
  const NumberFormattingService(this.preferences);
  final NumberDisplayPreferences preferences;

  String formatCanonical(String canonical) {
    if (!preferences.isValid) throw ArgumentError('Invalid number separators');
    final match = RegExp(r'^(-?)([0-9]+)(?:\.([0-9]+))?$')
        .firstMatch(canonical);
    if (match == null || match.end != canonical.length) {
      throw FormatException('Expected canonical decimal', canonical);
    }
    final integer = match.group(2)!;
    final group = preferences.groupSeparator;
    final out = StringBuffer(match.group(1)!);
    for (var i = 0; i < integer.length; i++) {
      if (i > 0 && (integer.length - i) % 3 == 0) out.write(group);
      out.write(integer[i]);
    }
    final fraction = match.group(3);
    if (fraction != null) {
      out.write(preferences.decimalSeparator);
      out.write(fraction);
    }
    return out.toString();
  }

  static bool _digits(String value, {int? min, int? max}) {
    if (value.isEmpty ||
        (min != null && value.length < min) ||
        (max != null && value.length > max))
      return false;
    return value.codeUnits.every((c) => c >= 48 && c <= 57);
  }

  /// Strict complete-value parser for later input adapters; never guesses
  /// separator conventions or silently removes malformed grouping.
  String parseDisplay(String value) {
    if (!preferences.isValid) throw ArgumentError('Invalid number separators');
    var normalized = value;
    for (var i = 0; i < 10; i++) {
      normalized = normalized
          .replaceAll(String.fromCharCode(0x06f0 + i), '$i')
          .replaceAll(String.fromCharCode(0x0660 + i), '$i');
    }
    final sign = normalized.startsWith('-') ? '-' : '';
    if (sign.isNotEmpty) normalized = normalized.substring(1);
    final parts = normalized.split(preferences.decimalSeparator);
    if (parts.length > 2) throw FormatException('Invalid decimal', value);
    final group = preferences.groupSeparator;
    var integer = parts.first;
    if (group.isNotEmpty && integer.contains(group)) {
      final groups = integer.split(group);
      if (!_digits(groups.first, min: 1, max: 3) ||
          groups.skip(1).any((g) => !_digits(g, min: 3, max: 3))) {
        throw FormatException('Invalid grouping', value);
      }
      integer = groups.join();
    }
    if (!_digits(integer) || (parts.length == 2 && !_digits(parts.last))) {
      throw FormatException('Invalid number', value);
    }
    return parts.length == 2 ? '$sign$integer.' + parts.last : '$sign$integer';
  }
}
