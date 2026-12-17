/// Business permissions that require another permission to use their normal
/// screen. Keep this contract in sync with the Go authorization package.
/// Financial create actions are deliberately absent. They must never imply
/// unrestricted financial history access; posting context needs separate
/// authorization and reference data.
const permissionPrerequisites = <String, Set<String>>{
  'notification.receive_financial': {'notification.view'},
  'notification.receive_hawala': {'notification.view'},
  'notification.view_details': {'notification.view'},
  'branch.manage': {'branch.view'},
  'branch.switch': {'branch.view'},
  'user.branch.transfer': {'branch.view', 'user.view'},
  'branch_remittance.view': {'branch.view'},
  'branch_remittance.send': {'branch_remittance.view', 'treasury.view'},
  'branch_remittance.receive': {'branch_remittance.view', 'treasury.view'},
  'branch_remittance.return': {'branch_remittance.view', 'treasury.view'},
  'treasury.convert': {'treasury.view'},
  'report.consolidated': {'report.financial', 'report.profit'},
  'party.create': {'party.view'},
  'party.edit': {'party.view'},
  'party.delete': {'party.view'},
  'party.roles.manage': {'party.view'},
  'vehicle.create': {'vehicle.view'},
  'vehicle.edit': {'vehicle.view'},
  'vehicle.delete': {'vehicle.view'},
  'vehicle.assignment.manage': {'vehicle.view'},
  'shipment.create': {'shipment.view'},
  'shipment.edit': {'shipment.view'},
  'shipment.delete': {'shipment.view'},
  'shipment.status.manage': {'shipment.view'},
  'shipment_item.create': {'shipment_item.view'},
  'shipment_item.edit': {'shipment_item.view'},
  'shipment_item.delete': {'shipment_item.view'},
  'trip.create': {'trip.view'},
  'trip.edit': {'trip.view'},
  'trip.delete': {'trip.view'},
  'trip.status.manage': {'trip.view'},
  'loading.create': {'loading.view'},
  'loading.edit': {'loading.view'},
  'loading.delete': {'loading.view'},
  'loading.worker.manage': {'loading.view'},
  'document.upload': {'document.view'},
  'document.edit': {'document.view'},
  'document.delete': {'document.view'},
  'document.download': {'document.view'},
  'account.create': {'account.view'},
  'account.edit': {'account.view'},
  'account.deactivate': {'account.view'},
  'currency.manage': {'currency.view'},
  'exchange_rate.create': {'exchange_rate.view'},
  'exchange_rate.edit': {'exchange_rate.view'},
  'exchange_rate.delete': {'exchange_rate.view'},
  'freight.assignment.manage': {'freight.view'},
  'freight.event.create': {'freight.view'},
  'freight.event.correct': {'freight.view'},
  'freight.pricing.manage': {'freight.view'},
  'freight.advance.manage': {'freight.view'},
  'freight.damage.manage': {'freight.view'},
  'user.create': {'user.view'},
  'user.edit': {'user.view'},
  'user.deactivate': {'user.view'},
  'user.password.reset': {'user.view'},
  'role.manage': {'role.view'},
  'role.assign': {'role.view'},
  'permission.view': {'role.view'},
  'permission.manage': {'permission.view'},
};

/// The input remains the explicit assignment. This closure is for effective
/// authorization and presentation; derived grants are never persisted as if
/// an administrator had selected them explicitly.
Set<String> effectivePermissions(
  Iterable<String> explicit, {
  Map<String, Set<String>> prerequisites = permissionPrerequisites,
}) {
  final result = <String>{...explicit};
  final pending = result.toList();
  for (var index = 0; index < pending.length; index++) {
    for (final required in prerequisites[pending[index]] ?? const <String>{}) {
      if (result.add(required)) pending.add(required);
    }
  }
  return result;
}

Set<String> requiringPermissions(String permission, Iterable<String> explicit) {
  return {
    for (final selected in explicit)
      if (selected != permission &&
          effectivePermissions({selected}).contains(permission))
        selected,
  };
}
