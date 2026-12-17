abstract class UserEvent {}

class LoadUsersEvent extends UserEvent {
  final int? tenantId;
  final bool refreshFromServer;
  LoadUsersEvent({this.tenantId, this.refreshFromServer = false});
}

class WatchUsersEvent extends UserEvent {
  final int? tenantId;
  WatchUsersEvent({this.tenantId});
}

class CreateUserEvent extends UserEvent {
  final String? partyUuid;
  final String name;
  final String username;
  final String email;
  final String password;
  final String role;
  final String status;
  final String syncUuid;
  final String syncStatus;
  final int tenantId;
  CreateUserEvent({
    required this.name,
    this.partyUuid,
    required this.username,
    required this.email,
    required this.password,
    this.role = 'employee',
    this.status = 'active',
    required this.syncUuid,
    this.syncStatus = 'pending',
    required this.tenantId,
  });
}

class UpdateUserEvent extends UserEvent {
  final bool updatePartyLink;
  final String syncUuid;
  final String? partyUuid;
  final String name;
  final String username;
  final String email;
  final String? password;
  final String syncStatus;
  final String role;
  final String status;

  UpdateUserEvent({
    this.updatePartyLink = false,
    required this.syncUuid,
    required this.name,
    this.partyUuid,
    required this.username,
    required this.email,
    this.role = 'employee',
    this.status = 'active',
    this.password,
    required this.syncStatus,
  });
}

class DeleteUserEvent extends UserEvent {
  final String syncUuid;
  DeleteUserEvent({required this.syncUuid});
}
