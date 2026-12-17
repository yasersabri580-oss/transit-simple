// implement the TenantModel class here

import 'dart:convert';
import 'auth_currency_snapshot.dart';

import 'package:drift/drift.dart';
import 'package:transit/core/database/app_database.dart';
import 'package:transit/core/database/tables/constants/db_constants.dart';
import 'package:transit/modules/auth/data/model/auth_contract.dart';
import 'package:transit/core/sync/sync_status.dart';
import 'package:transit/modules/auth/data/model/branch_model.dart';
import 'package:transit/modules/auth/domain/entity/tenant_entity.dart';

class TenantModel extends TenantEntity {
  const TenantModel({
    required super.id,
    required super.tenantName,
    super.ownerName,
    super.plan,
    super.status,
    super.phone,
    super.email,
    super.address,
    super.lang,
    super.direction,
    super.dateType,
    super.syncUuid,
    super.syncStatus,
    super.createdAt,
    super.updatedAt,
    super.deletedAt,
    this.branches,
    this.hasAdditionalBranches,
    this.currencies,
  });

  /// Null means the response did not include a branch snapshot.
  final List<BranchModel>? branches;
  final bool? hasAdditionalBranches;
  final List<AuthCurrencySnapshot>? currencies;

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      if (currencies != null)
        'currencies': currencies!.map((c) => c.toMap()).toList(),
      'tenant_name': tenantName,
      'owner_name': ownerName,
      'phone': phone,
      'email': email,
      'address': address,
      'plan': plan,
      'lang': lang,
      'direction': direction,
      'date_type': dateType,
      'status': status,
      'created_at': createdAt?.toIso8601String(),
      'sync_uuid': syncUuid,
      'sync_status': syncStatus,
      'updated_at': updatedAt?.toIso8601String(),
      'deleted_at': deletedAt?.toIso8601String(),
      if (hasAdditionalBranches != null)
        'has_additional_branches': hasAdditionalBranches,
      if (branches != null)
        'branches': branches!.map((branch) => branch.toMap()).toList(),
    };
  }

  factory TenantModel.fromMap(Map<String, dynamic> map) {
    try {
      return TenantModel(
        id: AuthValues.integer(map['id']),
        tenantName: (AuthValues.text(map['tenant_name'])) ?? '',
        ownerName: AuthValues.text(map['owner_name']),
        phone: AuthValues.text(map['phone']),
        email: AuthValues.text(map['email']),
        address: AuthValues.text(map['address']),
        plan: AuthValues.text(map['plan']),
        lang: AuthValues.text(map['lang']),
        direction: AuthValues.text(map['direction']),
        dateType: AuthValues.text(map['date_type']),
        status: AuthValues.text(map['status']),
        syncUuid: AuthValues.text(map['sync_uuid']),
        syncStatus: AuthValues.text(map['sync_status']),
        createdAt: AuthValues.date(map['created_at']),
        updatedAt: AuthValues.date(map['updated_at']),
        deletedAt: AuthValues.date(map['deleted_at']),
        branches: _parseBranches(map),
        hasAdditionalBranches: map['has_additional_branches'] == null
            ? null
            : AuthValues.boolean(map['has_additional_branches']),
        currencies: map['currencies'] is List
            ? AuthValues.maps(
                map['currencies'],
              ).map(AuthCurrencySnapshot.fromMap).toList()
            : null,
      );
    } catch (e) {
      if (e is AuthContractFailure) rethrow;
      throw const AuthContractFailure('tenant');
    }
  }

  factory TenantModel.fromDrift(
    Tenant tenant, {
    List<BranchModel>? branches,
    bool? hasAdditionalBranches,
    List<AuthCurrencySnapshot>? currencies,
  }) => TenantModel(
    id: tenant.id,
    tenantName: tenant.tenantName,
    ownerName: tenant.ownerName,
    phone: tenant.phone,
    email: tenant.email,
    address: tenant.address,
    plan: tenant.plan.name,
    status: tenant.status.name,
    lang: tenant.lang.name,
    direction: tenant.direction.name,
    dateType: tenant.dateType.name,
    syncUuid: tenant.syncUuid,
    syncStatus: tenant.syncStatus.name,
    createdAt: tenant.createdAt,
    updatedAt: tenant.updatedAt,
    deletedAt: tenant.deletedAt,
    branches: branches,
    hasAdditionalBranches: hasAdditionalBranches,
    currencies: currencies,
  );

  static List<BranchModel>? _parseBranches(Map<String, dynamic> map) {
    if (!map.containsKey('branches')) return null;
    final value = map['branches'];
    if (value is! List) return const <BranchModel>[];

    return value.whereType<Map>().map((branch) {
      final normalized = branch.map(
        (key, value) => MapEntry(key.toString(), value),
      );
      return BranchModel.fromMap(normalized);
    }).toList();
  }

  TenantsCompanion toCompanion() {
    return TenantsCompanion(
      id: Value(id),
      tenantName: Value(tenantName),
      ownerName: Value(ownerName),
      phone: Value(phone),
      email: Value(email),
      address: Value(address),
      plan: Value(_stringToTenantPlan(plan ?? 'starter')),
      lang: Value(_stringToTenantLanguage(lang ?? 'fa')),
      direction: Value(_stringToTenantDirection(direction ?? 'rtl')),
      dateType: Value(_stringToTenantDateType(dateType ?? 'shamsi')),
      status: Value(_stringToTenantStatus(status ?? 'active')),
      syncUuid: Value(syncUuid),
      syncStatus: Value(_stringToTenantSyncStatus(syncStatus ?? 'synced')),
      createdAt: createdAt != null ? Value(createdAt!) : const Value.absent(),
      updatedAt: updatedAt != null ? Value(updatedAt!) : const Value.absent(),
      deletedAt: deletedAt != null ? Value(deletedAt!) : const Value.absent(),
    );
  }

  static TenantPlan _stringToTenantPlan(String value) {
    switch (value.toLowerCase()) {
      case 'trial':
        return TenantPlan.trial;
      case 'starter':
        return TenantPlan.starter;
      case 'business':
        return TenantPlan.business;
      case 'professional':
        return TenantPlan.professional;
      case 'enterprise':
        return TenantPlan.enterprise;
      default:
        return TenantPlan.starter;
    }
  }

  static TenantStatus _stringToTenantStatus(String value) {
    switch (value.toLowerCase()) {
      case 'active':
        return TenantStatus.active;
      case 'inactive':
        return TenantStatus.inactive;
      case 'suspended':
        return TenantStatus.suspended;
      case 'expired':
        return TenantStatus.expired;
      default:
        return TenantStatus.active;
    }
  }

  static TenantLanguage _stringToTenantLanguage(String value) {
    switch (value.toLowerCase()) {
      case 'fa':
        return TenantLanguage.fa;
      case 'ps':
        return TenantLanguage.ps;
      case 'pa':
        return TenantLanguage.pa;
      case 'en':
        return TenantLanguage.en;
      default:
        return TenantLanguage.fa;
    }
  }

  static TenantDirection _stringToTenantDirection(String value) {
    switch (value.toLowerCase()) {
      case 'ltr':
        return TenantDirection.ltr;
      case 'rtl':
        return TenantDirection.rtl;
      default:
        return TenantDirection.rtl;
    }
  }

  static TenantDateType _stringToTenantDateType(String value) {
    switch (value.toLowerCase()) {
      case 'gregorian':
        return TenantDateType.gregorian;
      case 'shamsi':
        return TenantDateType.shamsi;
      case 'lunar':
        return TenantDateType.lunar;
      default:
        return TenantDateType.shamsi;
    }
  }

  static SyncStatus _stringToTenantSyncStatus(String value) {
    switch (value.toLowerCase()) {
      case 'pending':
        return SyncStatus.pending;
      case 'synced':
        return SyncStatus.synced;
      case 'failed':
        return SyncStatus.failed;
      default:
        return SyncStatus.pending;
    }
  }

  String toJson() => json.encode(toMap());

  factory TenantModel.fromJson(String source) =>
      TenantModel.fromMap(json.decode(source) as Map<String, dynamic>);
}
