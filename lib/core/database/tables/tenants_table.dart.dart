import 'package:drift/drift.dart';
import 'package:transit/core/database/tables/constants/db_constants.dart';
import 'package:transit/core/sync/sync_status.dart';

@DataClassName('Tenant')
class Tenants extends Table {
  IntColumn get id => integer()();

  TextColumn get tenantName => text().withLength(min: 1, max: 200)();

  TextColumn get ownerName => text().withLength(max: 200).nullable()();

  TextColumn get plan =>
      textEnum<TenantPlan>().withDefault(const Constant('starter'))();

  TextColumn get status =>
      textEnum<TenantStatus>().withDefault(const Constant('active'))();

  TextColumn get phone => text().withLength(max: 50).nullable()();

  TextColumn get email => text().withLength(max: 150).nullable()();

  TextColumn get address => text().withLength(max: 500).nullable()();

  TextColumn get lang =>
      textEnum<TenantLanguage>().withDefault(const Constant('fa'))();

  TextColumn get direction =>
      textEnum<TenantDirection>().withDefault(const Constant('rtl'))();

  TextColumn get dateType =>
      textEnum<TenantDateType>().withDefault(const Constant('shamsi'))();

  TextColumn get syncUuid =>
      text().withLength(min: 36, max: 36).unique().nullable()();

  TextColumn get syncStatus =>
      textEnum<SyncStatus>().withDefault(const Constant('pending'))();

  DateTimeColumn get deletedAt => dateTime().nullable()();

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  List<String> get customConstraints => [
    """
        CHECK (
          plan IN (
            'trial',
            'starter',
            'business',
            'professional',
            'enterprise'
          )
        )
        """,
    """
        CHECK (
          status IN (
            'active',
            'inactive',
            'suspended',
            'expired'
          )
        )
        """,
    "CHECK (lang IN ('fa', 'ps', 'pa', 'en'))",
    "CHECK (direction IN ('ltr', 'rtl'))",
    "CHECK (date_type IN ('gregorian', 'shamsi', 'lunar'))",
  ];
}
