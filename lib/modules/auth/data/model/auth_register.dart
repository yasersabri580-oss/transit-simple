// ignore_for_file: public_member_api_docs, sort_constructors_first

import 'package:transit/modules/auth/data/model/auth_credential.dart';
import 'package:transit/modules/auth/data/model/tenant_model.dart';

class AuthRegister {
  TenantModel tenant;
  AuthCredential authCredential;
  AuthRegister({required this.tenant, required this.authCredential});

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      "tenant_name": tenant.tenantName,
      "owner_name": tenant.ownerName,
      "phone": tenant.phone,
      "email": tenant.email,
      "address": tenant.address,
      "lang": tenant.lang,
      "direction": tenant.direction,
      "date_type": tenant.dateType,
      "sync_uuid": tenant.syncUuid,
      "sync_status": tenant.syncStatus,
      "username": authCredential.email,
      "password": authCredential.password,
    };
  }
}
