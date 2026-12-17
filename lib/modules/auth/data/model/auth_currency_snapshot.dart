import 'package:drift/drift.dart';
import 'package:transit/core/database/app_database.dart';
import 'package:transit/core/sync/sync_status.dart';
import 'auth_contract.dart';

/// Currency master identities are supplied by the server, never invented.
class AuthCurrencySnapshot {
  const AuthCurrencySnapshot({
    required this.id,
    required this.code,
    required this.name,
    required this.syncUuid,
    required this.decimalPlaces,
    required this.isDefault,
    required this.isActive,
    this.symbol,
  });
  final int id, decimalPlaces;
  final String code, name, syncUuid;
  final String? symbol;
  final bool isDefault, isActive;
  factory AuthCurrencySnapshot.fromMap(Map<String, dynamic> m) {
    final id = AuthValues.integer(m['id']);
    final code = AuthValues.text(m['code'])?.trim() ?? '';
    final name = AuthValues.text(m['name'])?.trim() ?? '';
    final uuid = AuthValues.text(m['sync_uuid']) ?? '';
    final precision = AuthValues.integer(m['decimal_places'], 2);
    if (id <= 0 ||
        !AuthValues.uuid(uuid) ||
        code.isEmpty ||
        code.length > 10 ||
        name.isEmpty ||
        name.length > 100 ||
        precision < 0 ||
        precision > 6 ||
        (AuthValues.text(m['symbol'])?.length ?? 0) > 20) {
      throw const AuthContractFailure('currency_snapshot');
    }
    return AuthCurrencySnapshot(
      id: id,
      code: code,
      name: name,
      syncUuid: uuid,
      decimalPlaces: precision,
      symbol: AuthValues.text(m['symbol']),
      isDefault: AuthValues.boolean(m['is_default']),
      isActive: AuthValues.boolean(m['is_active'], true),
    );
  }
  factory AuthCurrencySnapshot.fromDrift(Currency c) => AuthCurrencySnapshot(
    id: c.id,
    code: c.code,
    name: c.name,
    syncUuid: c.syncUuid,
    decimalPlaces: c.decimalPlaces,
    isDefault: c.isDefault,
    isActive: c.isActive,
    symbol: c.symbol,
  );
  Map<String, dynamic> toMap() => {
    'id': id,
    'code': code,
    'name': name,
    'symbol': symbol,
    'sync_uuid': syncUuid,
    'decimal_places': decimalPlaces,
    'is_default': isDefault,
    'is_active': isActive,
  };
  CurrenciesCompanion toCompanion() => CurrenciesCompanion(
    id: Value(id),
    code: Value(code),
    name: Value(name),
    symbol: Value(symbol),
    syncUuid: Value(syncUuid),
    decimalPlaces: Value(decimalPlaces),
    isDefault: Value(isDefault),
    isActive: Value(isActive),
    syncStatus: const Value(SyncStatus.synced),
    syncAction: const Value('none'),
  );
}
