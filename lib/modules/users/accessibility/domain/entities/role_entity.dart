// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:equatable/equatable.dart';

/// A tenant role. [permissions] populated when fetched with full details.
class RoleEntity extends Equatable {
  final int id;
  final int tenantId;
  final String name;
  final String? displayName;
  final String? description;
  final String? createdAt;
  final String? updatedAt;
  final String? deletedAt;
  final String syncUuid;
  final String syncStatus;
  final String syncAction;

  const RoleEntity({
    required this.id,
    required this.tenantId,
    required this.name,
    this.displayName,
    this.description,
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
    tenantId,
    name,
    displayName,
    description,
    createdAt,
    updatedAt,
    deletedAt,
    syncUuid,
    syncStatus,
    syncAction,
  ];
}
