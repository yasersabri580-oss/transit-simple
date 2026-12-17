import 'package:drift/drift.dart';
import 'package:transit/core/database/app_database.dart';
import 'auth_contract.dart';
import 'package:transit/core/sync/sync_status.dart';

/// The branch snapshot nested in a tenant returned by authentication.
class BranchModel {
  const BranchModel({
    required this.id,
    required this.tenantId,
    required this.branchCode,
    required this.branchName,
    required this.syncUuid,
    this.phone,
    this.email,
    this.address,
    this.isMain = false,
    this.isActive = true,
    this.syncStatus,
    this.createdAt,
    this.updatedAt,
    this.deletedAt,
  });

  final int id;
  final int tenantId;
  final String branchCode;
  final String branchName;
  final String? phone;
  final String? email;
  final String? address;
  final bool isMain;
  final bool isActive;
  final String syncUuid;
  final String? syncStatus;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? deletedAt;

  factory BranchModel.fromMap(Map<String, dynamic> map) => BranchModel(
    id: _asInt(map['id']),
    tenantId: _asInt(map['tenant_id']),
    branchCode: map['branch_code']?.toString() ?? '',
    branchName: map['branch_name']?.toString() ?? '',
    phone: map['phone']?.toString(),
    email: map['email']?.toString(),
    address: map['address']?.toString(),
    isMain: _asBool(map['is_main']),
    isActive: _asBool(map['is_active'], fallback: true),
    syncUuid: map['sync_uuid']?.toString() ?? '',
    syncStatus: map['sync_status']?.toString(),
    createdAt: AuthValues.date(map['created_at']),
    updatedAt: AuthValues.date(map['updated_at']),
    deletedAt: AuthValues.date(map['deleted_at']),
  );

  factory BranchModel.fromDrift(Branch branch) => BranchModel(
    id: branch.id,
    tenantId: branch.tenantId,
    branchCode: branch.branchCode,
    branchName: branch.branchName,
    phone: branch.phone,
    email: branch.email,
    address: branch.address,
    isMain: branch.isMain,
    isActive: branch.isActive,
    syncUuid: branch.syncUuid,
    syncStatus: branch.syncStatus.name,
    createdAt: branch.createdAt,
    updatedAt: branch.updatedAt,
    deletedAt: branch.deletedAt,
  );

  Map<String, dynamic> toMap() => <String, dynamic>{
    'id': id,
    'tenant_id': tenantId,
    'branch_code': branchCode,
    'branch_name': branchName,
    'phone': phone,
    'email': email,
    'address': address,
    'is_main': isMain,
    'is_active': isActive,
    'sync_uuid': syncUuid,
    'sync_status': syncStatus,
    'created_at': createdAt?.toIso8601String(),
    'updated_at': updatedAt?.toIso8601String(),
    'deleted_at': deletedAt?.toIso8601String(),
  };

  BranchesCompanion toCompanion({int? tenantId}) => BranchesCompanion(
    id: Value(id),
    tenantId: Value(tenantId ?? this.tenantId),
    branchCode: Value(branchCode),
    branchName: Value(branchName),
    phone: Value(phone),
    email: Value(email),
    address: Value(address),
    isMain: Value(isMain),
    isActive: Value(isActive),
    syncUuid: Value(syncUuid),
    syncStatus: const Value(SyncStatus.synced),
    deletedAt: Value(deletedAt),
    createdAt: createdAt == null ? const Value.absent() : Value(createdAt!),
    updatedAt: updatedAt == null ? const Value.absent() : Value(updatedAt!),
  );

  static int _asInt(Object? value) {
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static bool _asBool(Object? value, {bool fallback = false}) {
    if (value is bool) return value;
    if (value is num) return value != 0;
    return switch (value?.toString().toLowerCase()) {
      'true' || '1' => true,
      'false' || '0' => false,
      _ => fallback,
    };
  }
}
