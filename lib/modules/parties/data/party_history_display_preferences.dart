import 'package:transit/core/database/app_database.dart';

/// Device-local party presentation choices.
class PartyHistoryDisplayPreferences {
  const PartyHistoryDisplayPreferences(this.db);

  final AppDatabase db;

  static String creatorKey(int tenantId, String userUuid) =>
      'party.history.creator:$tenantId:$userUuid';
  static String greetingKey(int tenantId, String userUuid, String partyUuid) =>
      'party.share.greeting:$tenantId:$userUuid:$partyUuid';

  static String statementModeKey(int tenantId, String userUuid) =>
      'party.history.statementMode:$tenantId:$userUuid';

  Future<bool?> statementMode(int tenantId, String userUuid) async {
    if (tenantId <= 0 || userUuid.isEmpty) return null;
    final value = (await db.getAppSetting(
      statementModeKey(tenantId, userUuid),
    ))?.value;
    return switch (value) {
      'cash' => true,
      'full' => false,
      _ => null,
    };
  }

  Future<void> setStatementMode(
    int tenantId,
    String userUuid,
    bool cashOnly,
  ) async {
    if (tenantId <= 0 || userUuid.isEmpty) return;
    await db.upsertAppSetting(
      key: statementModeKey(tenantId, userUuid),
      value: cashOnly ? 'cash' : 'full',
    );
  }

  Stream<bool> watch(int tenantId, String userUuid) {
    final creator = creatorKey(tenantId, userUuid);
    return (db.select(
      db.appSettings,
    )..where((setting) => setting.key.equals(creator))).watch().map((rows) {
      String? value(String key) =>
          rows.where((row) => row.key == key).firstOrNull?.value;
      return value(creator) != '0';
    });
  }

  Future<bool> showCreator(int tenantId, String userUuid) async =>
      (await db.getAppSetting(creatorKey(tenantId, userUuid)))?.value != '0';

  Future<void> setShowCreator(int tenantId, String userUuid, bool value) =>
      db.upsertAppSetting(
        key: creatorKey(tenantId, userUuid),
        value: value ? '1' : '0',
      );

  Future<String?> greeting(
    int tenantId,
    String userUuid,
    String partyUuid,
  ) async => (await db.getAppSetting(
    greetingKey(tenantId, userUuid, partyUuid),
  ))?.value;

  Future<void> setGreeting(
    int tenantId,
    String userUuid,
    String partyUuid,
    String? greeting,
  ) async {
    final key = greetingKey(tenantId, userUuid, partyUuid);
    final clean = greeting?.trim() ?? '';
    if (clean.isEmpty) {
      await db.deleteAppSetting(key);
    } else {
      await db.upsertAppSetting(key: key, value: clean);
    }
  }
}
