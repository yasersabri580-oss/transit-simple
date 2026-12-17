import '../domain/repository/party_preferences_repository.dart';
import 'package:drift/drift.dart';
import 'package:transit/core/database/app_database.dart';

/// Display numbers deliberately do not enter Party API payloads: that API has
/// a tenant-unique party_code. Pins additionally belong to an individual user.
class PartyPreferences
    implements PartyPreferencesRepository, PartyVisibilityPreferencesRepository {
  final AppDatabase db;
  const PartyPreferences(this.db);
  static String numberKey(int tenant, String uuid) =>
      'party.number:$tenant:$uuid';
  static String pinPrefix(int tenant, String user) =>
      'party.pin:$tenant:$user:';

  static String hiddenPrefix(int tenant, String user) =>
      'party.hidden:$tenant:$user:';

  @override
  Stream<Set<String>> watchHidden(int tenant, String user) =>
      _watchFlags(tenant, hiddenPrefix(tenant, user));

  @override
  Future<void> setHidden(int tenant, String user, String uuid, bool hidden) =>
      _setFlag(tenant, user, uuid, hidden, hiddenPrefix(tenant, user));

  Future<void> saveNumber(int tenant, String uuid, String number) =>
      db.upsertAppSetting(key: numberKey(tenant, uuid), value: number);

  Future<String?> number(int tenant, String uuid) async =>
      (await db.getAppSetting(numberKey(tenant, uuid)))?.value;

  @override
  Stream<Set<String>> watchPins(int tenant, String user) =>
      _watchFlags(tenant, pinPrefix(tenant, user));

  Stream<Set<String>> _watchFlags(int tenant, String prefix) {
    // Joining live records makes tombstones/orphan settings harmless, including
    // after an offline deletion. No sync queue or business row is changed.
    return db
        .customSelect(
          '''SELECT p.sync_uuid FROM app_settings s
      JOIN parties p ON s.key = ? || p.sync_uuid
      WHERE p.tenant_id = ? AND p.deleted_at IS NULL AND s.value = '1' ''',
          variables: [Variable.withString(prefix), Variable.withInt(tenant)],
          readsFrom: {db.appSettings, db.parties},
        )
        .watch()
        .map((rows) => rows.map((r) => r.read<String>('sync_uuid')).toSet());
  }

  @override
  Future<void> setPinned(
    int tenant,
    String user,
    String uuid,
    bool pinned,
  ) => _setFlag(tenant, user, uuid, pinned, pinPrefix(tenant, user));

  Future<void> _setFlag(
    int tenant,
    String user,
    String uuid,
    bool enabled,
    String prefix,
  ) async {
    final party =
        await (db.select(db.parties)..where(
              (p) =>
                  p.tenantId.equals(tenant) &
                  p.syncUuid.equals(uuid) &
                  p.deletedAt.isNull(),
            ))
            .getSingleOrNull();
    if (party == null || user.isEmpty) throw StateError('wrong_scope');
    final key = '$prefix$uuid';
    if (enabled) {
      await db.upsertAppSetting(key: key, value: '1');
    } else {
      await db.deleteAppSetting(key);
    }
  }
}
