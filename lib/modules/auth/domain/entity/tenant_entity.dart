// ignore_for_file: public_member_api_docs, sort_constructors_first

class TenantEntity {
  final int id;
  final String tenantName;
  final String? ownerName;
  final String? plan;
  final String? status;
  final String? phone;
  final String? email;
  final String? address;
  final String? lang;
  final String? direction;
  final String? dateType;
  final String? syncUuid;
  final String? syncStatus;
  final DateTime? deletedAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const TenantEntity({
    required this.id,
    required this.tenantName,
    this.ownerName,
    this.plan,
    this.status,
    this.phone,
    this.email,
    this.address,
    this.lang,
    this.direction,
    this.dateType,
    this.syncUuid,
    this.syncStatus,
    this.deletedAt,
    this.createdAt,
    this.updatedAt,
  });
}
