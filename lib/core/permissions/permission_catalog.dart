/// Canonical, append-only names in the Go Transity catalog. Historical rows
/// remain in the database for installed clients and audit history, but are not
/// offered as new role grants. Unknown codes are denied by default.
const transityPermissionNames = <String>{
  'party.view',
  'party.create',
  'party.edit',
  'party.delete',
  'party.roles.manage',
  'vehicle.view',
  'vehicle.create',
  'vehicle.edit',
  'vehicle.delete',
  'vehicle.assignment.manage',
  'shipment.view',
  'shipment.create',
  'shipment.edit',
  'shipment.delete',
  'shipment.status.manage',
  'shipment_item.view',
  'shipment_item.create',
  'shipment_item.edit',
  'shipment_item.delete',
  'freight.view',
  'freight.assignment.manage',
  'freight.event.create',
  'freight.event.correct',
  'freight.pricing.manage',
  'freight.advance.manage',
  'freight.damage.manage',
  'trip.view',
  'trip.create',
  'trip.edit',
  'trip.delete',
  'trip.status.manage',
  'loading.view',
  'loading.create',
  'loading.edit',
  'loading.delete',
  'loading.worker.manage',
  'document.view',
  'document.upload',
  'document.edit',
  'document.delete',
  'document.download',
  // Server catalog IDs 189–192; no client-side grants are seeded.
  'document_layout.view',
  'document_layout.create',
  'document_layout.edit',
  'document_layout.delete',
  'account.view',
  'account.activity.view',
  'account.create',
  'account.edit',
  'account.deactivate',
  'treasury.view',
  'treasury.create',
  'treasury.edit',
  'treasury.transfer',
  'treasury.count',
  'receipt.view',
  'receipt.create',
  'receipt.correct',
  'receipt.reverse',
  'payment.view',
  'payment.create',
  'payment.correct',
  'payment.reverse',
  'expense.view',
  'expense.create',
  'expense.correct',
  'expense.reverse',
  'income.view',
  'income.create',
  'income.correct',
  'income.reverse',
  'settlement.view',
  'settlement.create',
  'settlement.correct',
  'currency.view',
  'currency.manage',
  'exchange_rate.view',
  'exchange_rate.create',
  'exchange_rate.edit',
  'exchange_rate.delete',
  'user.view',
  'user.create',
  'user.edit',
  'user.deactivate',
  'user.password.reset',
  'role.view',
  'role.manage',
  'role.assign',
  'permission.view',
  'permission.manage',
  'dashboard.view',
  'report.operational',
  'report.financial',
  'report.profit',
  'report.export',
  'company.view',
  'company.edit',
  'settings.manage',
  'approval.view',
  'approval.review',
  'approval.approve',
  'approval.reject',
  'audit.view',
  'audit.export',
  'session.view_all',
  'session.revoke',
  ...branchPermissionNames,
  ...notificationPermissionNames,
};

bool isTransityPermission(String name) =>
    transityPermissionNames.contains(name);

/// Older supported snapshots can still carry narrow self-service grants.
/// They are valid at runtime but are not new role-editor choices.
bool isEffectiveTransityPermission(String name) =>
    isTransityPermission(name) ||
    const {'party.self.view', 'account.self.view'}.contains(name);

/// Compatibility names identify operations; effective grants always use the
/// server's canonical permission names and stable IDs.
String canonicalPermission(String name) =>
    const {
      'party_role.manage': 'party.roles.manage',
      'vehicle_driver.view': 'vehicle.view',
      'vehicle_driver.create': 'vehicle.assignment.manage',
      'vehicle_driver.edit': 'vehicle.assignment.manage',
      'vehicle_driver.delete': 'vehicle.assignment.manage',
      'shipment_status.create': 'shipment.status.manage',
      'shipment_status.edit': 'shipment.status.manage',
      'shipment_status.delete': 'shipment.status.manage',
      'loading_operation.view': 'loading.view',
      'loading_operation.create': 'loading.create',
      'loading_operation.edit': 'loading.edit',
      'loading_operation.delete': 'loading.delete',
      'loading_worker.view': 'loading.view',
      'loading_worker.create': 'loading.worker.manage',
      'loading_worker.edit': 'loading.worker.manage',
      'loading_worker.delete': 'loading.worker.manage',
      'receive.view': 'receipt.view',
      'receive.create': 'receipt.create',
      'receive.edit': 'receipt.correct',
      'receive.delete': 'receipt.reverse',
      'payment.edit': 'payment.correct',
      'payment.delete': 'payment.reverse',
      'expense.edit': 'expense.correct',
      'expense.delete': 'expense.reverse',
      'shipment_status_history.create': 'shipment.status.manage',
      'shipment_status_history.edit': 'shipment.status.manage',
      'shipment_status_history.delete': 'shipment.status.manage',
      'shipment_status_history.view': 'shipment.view',
      'shipment_status.view': 'shipment.view',
      'freight_assignment.view': 'freight.view',
      'freight_assignment.create': 'freight.assignment.manage',
      'freight_event.view': 'freight.view',
      'freight_event.create': 'freight.event.create',
      'freight.sync': 'freight.view',
      'report.home': 'dashboard.view',
    }[name] ??
    name;

String financeCreationPermission(String kind) => switch (kind) {
  'receipt' ||
  'customerAdvance' ||
  'customerDeposit' ||
  'loanCollected' ||
  'driverReturn' => 'receipt.create',
  'payment' ||
  'loanGiven' ||
  'loanRepaid' ||
  'refundReceipt' ||
  'refundAdvance' ||
  'refundDeposit' => 'payment.create',
  'expense' ||
  'driverExpense' ||
  'driverOwnExpense' ||
  'contractorHire' ||
  'recoverableExpense' ||
  'depositExpense' => 'expense.create',
  'income' || 'invoice' => 'income.create',
  'driverAdvance' => 'freight.advance.manage',
  'applyAdvance' => 'settlement.create',
  'transfer' ||
  'remittance' ||
  'receiveRemittance' ||
  'cancelRemittance' => 'treasury.transfer',
  'treasuryCount' => 'treasury.count',
  'opening' || 'ownerCapital' || 'ownerLoan' => 'treasury.create',
  'creditNote' => 'income.correct',
  _ => 'financial.unsupported',
};

String freightActionPermission(String action, {bool trip = true}) =>
    switch (action) {
      'prepareCargo' || 'add_cargo' || 'assign' => 'freight.assignment.manage',
      'agreement' => 'freight.pricing.manage',
      'reverse' => 'freight.event.correct',
      'loss' || 'damage_review' => 'freight.damage.manage',
      'wage' ||
      'wages' ||
      'expense' ||
      'vehicleExpense' ||
      'recoverableExpense' ||
      'customerPaidCost' ||
      'hire' => 'expense.create',
      'income' || 'invoice' => 'income.create',
      'advance' => 'freight.advance.manage',
      'settlement' => 'settlement.create',
      'records' => 'report.financial',
      'history' || 'review' || 'none' => 'freight.view',
      'print_waybill' => 'document.view',
      'edit' => trip ? 'trip.edit' : 'shipment.edit',
      'finalize' => trip ? 'trip.status.manage' : 'shipment.status.manage',
      'close_trip' || 'cancel_trip' => 'trip.status.manage',
      'close_shipment' => 'shipment.status.manage',
      'route' => 'trip.edit',
      _ => 'freight.event.create',
    };

const branchPermissionNames = <String>{
  'branch.view',
  'branch.manage',
  'branch.switch',
  'user.branch.transfer',
  'branch_remittance.view',
  'branch_remittance.send',
  'branch_remittance.receive',
  'branch_remittance.return',
  'treasury.convert',
  'report.consolidated',
};

bool ownerOnlyPermission(String permission) =>
    permission.startsWith('approval.') ||
    const {'branch.switch', 'user.branch.transfer'}.contains(permission);

/// Reserved client vocabulary for the coordinated server rollout. The editor
/// never constructs permission rows or IDs from these names alone.
const notificationPermissionNames = <String>{
  'notification.view',
  'notification.receive_financial',
  'notification.receive_hawala',
  'notification.view_details',
};
