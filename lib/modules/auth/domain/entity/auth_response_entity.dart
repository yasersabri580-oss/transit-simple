import 'package:transit/modules/auth/domain/entity/auth_session_entity.dart';
import 'package:transit/modules/auth/domain/entity/auth_user_entity.dart';
import 'package:transit/modules/auth/domain/entity/tenant_entity.dart';
import 'package:transit/modules/users/accessibility/data/models/accessbility_response_model.dart';

class AuthResponseEntity {
  final AuthSessionEntity session;
  final AuthUserEntity user;
  final TenantEntity tenant;
  final AccessbilityResponseModel accessibilityResponse;
  AuthResponseEntity({
    required this.user,
    required this.session,
    required this.tenant,
    required this.accessibilityResponse,
  });
}
