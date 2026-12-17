import 'package:equatable/equatable.dart';

class PermissionEntity extends Equatable {
  final int id;
  final String name;
  final String module;
  final String action;
  final String? displayName;
  final String? createdAt;
  final String? updatedAt;
  final String? deletedAt;
  final int syncUuid;
  final String syncStatus;
  final String syncAction;

  const PermissionEntity({
    required this.id,
    required this.name,
    required this.module,
    required this.action,
    this.displayName,
    this.createdAt,
    this.updatedAt,
    this.deletedAt,
    required this.syncUuid,
    required this.syncStatus,
    required this.syncAction,
  });

  String get label => displayName ?? name;

  @override
  List<Object?> get props => [
    id,
    name,
    module,
    action,
    displayName,
    createdAt,
    updatedAt,
    deletedAt,
    syncUuid,
    syncStatus,
    syncAction,
  ];
}
