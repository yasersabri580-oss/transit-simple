import 'package:clock/clock.dart';
import 'package:transit/modules/parties/domain/validation/party_form_field_ids.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:transit/core/di/di.dart';
import 'package:transit/core/manager/tenant_manager.dart';
import 'package:transit/core/helper/date_conversion_helper.dart';
import 'package:transit/core/widgets/app_ui.dart';
import 'package:transit/l10n/app_localizations.dart';
import 'package:transit/modules/parties/domain/entities/party_entity.dart';
import 'package:transit/modules/parties/domain/policies/party_form_policy.dart';
import 'package:transit/modules/parties/presentation/bloc/parties_bloc.dart';
import 'package:transit/modules/parties/presentation/bloc/parties_state.dart';
import 'package:transit/modules/parties/presentation/widgets/party_create_form.dart';
import 'package:transit/modules/vehicles/domain/entities/vehicle_entity.dart';
import 'package:transit/modules/vehicles/domain/validation/vehicle_field_ids.dart';
import 'package:transit/modules/vehicles/domain/validation/fleet_dependency.dart';
import 'package:transit/modules/vehicles/presentation/bloc/vehicles_bloc.dart';
import 'package:transit/modules/vehicles/presentation/bloc/vehicles_state.dart';
import 'package:transit/modules/vehicles/presentation/widgets/fleet_reference_picker.dart';
import 'package:transit/modules/vehicles/presentation/widgets/vehicle_reference_label.dart';
import 'package:transit/modules/vehicles/presentation/widgets/vehicle_form.dart';
import 'package:transit/modules/vehicles/presentation/widgets/fleet_dependency_feedback.dart';
import '../../domain/entities/vehicle_driver_entity.dart';
import '../../domain/policies/work_period_policy.dart';
import '../../domain/validation/vehicle_driver_validators.dart';
import '../bloc/vehicle_drivers_bloc.dart';
import '../bloc/vehicle_drivers_event.dart';
import '../bloc/vehicle_drivers_state.dart';
import '../controllers/assignment_correction_coordinator.dart';
import 'vehicle_driver_strings.dart';
export 'vehicle_driver_strings.dart';

enum AssignmentFocusField { vehicle, driver, endDate }

Future<bool> showVehicleDriverForm(
  BuildContext context, {
  VehicleDriverEntity? assignment,
  String? initialVehicleUuid,
  VehicleEntity? initialVehicle,
  AssignmentFocusField? focusField,
  DateTime? nextWorkStarts,
}) async {
  final tenant = sl<TenantManager>().tenant?.id;
  final s = VehicleDriverStrings.of(context);
  if (tenant == null ||
      assignment != null && assignment.tenantId != tenant ||
      initialVehicle != null && initialVehicle.tenantId != tenant) {
    AppToast.error(s.noTenant);
    return false;
  }
  final bloc = context.read<VehicleDriversBloc>()
    ..add(const ResetVehicleDriverSaveEvent());
  final vehicles = context.read<VehiclesBloc>();
  final parties = context.read<PartiesBloc>();
  final key = GlobalKey<VehicleDriverFormState>();
  Widget form() => MultiBlocProvider(
    providers: [
      BlocProvider.value(value: bloc),
      BlocProvider.value(value: vehicles),
      BlocProvider.value(value: parties),
    ],
    child: VehicleDriverForm(
      key: key,
      tenantId: tenant,
      assignment: assignment,
      initialVehicle: initialVehicle,
      initialVehicleUuid: initialVehicleUuid,
      focusField: focusField,
      nextWorkStarts: nextWorkStarts,
      showActions: false,
    ),
  );
  Widget actions() => BlocBuilder<VehicleDriversBloc, VehicleDriversState>(
    bloc: bloc,
    builder: (context, state) => AppFormActionBar(
      compact: true,
      cancelLabel: s.cancel,
      saveLabel: assignment == null ? s.save : s.update,
      onCancel: () => key.currentState?.cancel(),
      onSave: () => key.currentState?.submit(),
      state: state.saveStatus == VehicleDriverSaveStatus.saving
          ? AppFormSaveState.saving
          : AppFormSaveState.idle,
    ),
  );
  final title = assignment == null ? s.addAssignment : s.editAssignment;
  final saved = ResponsiveHelper.of(context).isCompact
      ? await AppBottomSheet.show<bool>(
          context,
          title: title,
          expand: false,
          showClose: false,
          body: form(),
          actions: actions(),
        )
      : await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder: (_) => AppDialog(
            title: title,
            maxWidth: 760,
            content: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 600),
              child: SingleChildScrollView(child: form()),
            ),
            actions: [SizedBox(width: 680, child: actions())],
          ),
        );
  if (saved == true) AppToast.success(s.saved);
  return saved == true;
}

class VehicleDriverForm extends StatefulWidget {
  const VehicleDriverForm({
    super.key,
    required this.tenantId,
    this.assignment,
    this.initialVehicleUuid,
    this.initialVehicle,
    this.focusField,
    this.nextWorkStarts,
    this.showActions = true,
  });
  final int tenantId;
  final VehicleDriverEntity? assignment;
  final String? initialVehicleUuid;
  final VehicleEntity? initialVehicle;
  final AssignmentFocusField? focusField;
  final DateTime? nextWorkStarts;
  final bool showActions;
  @override
  State<VehicleDriverForm> createState() => VehicleDriverFormState();
}

class VehicleDriverFormState extends State<VehicleDriverForm> {
  final _formKey = GlobalKey<FormState>();
  final _keys = {
    for (final id in ['vehicleUuid', 'partyUuid', 'assignedFrom', 'assignedTo'])
      id: GlobalKey(),
  };
  final _focus = {
    for (final id in ['vehicleUuid', 'partyUuid', 'assignedFrom', 'assignedTo'])
      id: FocusNode(),
  };
  String? _vehicleUuid, _partyUuid;
  VehicleEntity? _selectedVehicle;
  PartyEntity? _createdDriver;
  DateTime? _from, _to;
  bool _primary = false, _roleChosen = false, _datesOpen = false;
  bool _allowPop = false,
      _dirty = false,
      _submitting = false,
      _submitted = false;
  bool _correcting = false,
      _creatingDriver = false,
      _endedPriorWork = false,
      _rereadFailed = false;
  Map<String, String> _errors = {};
  late final Object _initialContent;
  Object get _draftContent => (_vehicleUuid, _partyUuid, _from, _to, _primary);

  VehicleDriverStrings get s => VehicleDriverStrings.of(context);
  AssignmentCorrectionCoordinator get _coordinator =>
      AssignmentCorrectionCoordinator(
        context.read<VehicleDriversBloc>(),
        widget.tenantId,
      );
  @override
  void initState() {
    super.initState();
    final current = widget.assignment;
    _vehicleUuid =
        current?.vehicleUuid ??
        widget.initialVehicleUuid ??
        widget.initialVehicle?.syncUuid;
    _selectedVehicle = widget.initialVehicle;
    _partyUuid = current?.partyUuid;
    _from = current != null
        ? current.assignedFrom
        : DateUtils.dateOnly(clock.now());
    _to = current?.assignedTo;
    _datesOpen =
        current != null || widget.focusField == AssignmentFocusField.endDate;
    _primary =
        current?.isPrimary ??
        (context.read<VehicleDriversBloc>().state.vehicleDriversLoaded &&
            WorkPeriodPolicy.suggestPrimary(
              _value(),
              context.read<VehicleDriversBloc>().state.vehicleDrivers,
            ));
    _initialContent = _draftContent;
    if (widget.focusField != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _reveal(switch (widget.focusField!) {
            AssignmentFocusField.vehicle => 'vehicleUuid',
            AssignmentFocusField.driver => 'partyUuid',
            AssignmentFocusField.endDate => 'assignedTo',
          });
        }
      });
    }
  }

  @override
  void dispose() {
    for (final focus in _focus.values) {
      focus.dispose();
    }
    super.dispose();
  }

  VehicleDriverEntity _value() {
    final old = widget.assignment;
    return VehicleDriverEntity(
      id: old?.id ?? 0,
      tenantId: widget.tenantId,
      vehicleUuid: _vehicleUuid ?? '',
      partyUuid: _partyUuid ?? '',
      assignedFrom: _from,
      assignedTo: _to,
      isPrimary: _primary,
      syncUuid: old?.syncUuid ?? '',
      syncStatus: old?.syncStatus ?? 'pending',
      syncAction: old == null ? 'insert' : 'update',
      createdAt: old?.createdAt,
      updatedAt: old?.updatedAt,
      deletedAt: old?.deletedAt,
      vehicle: old?.vehicle,
      driver: old?.driver,
    );
  }

  VehicleDriverValidationResult _validation() =>
      VehicleDriverValidators.validate(
        _value(),
        existing: context.read<VehicleDriversBloc>().state.vehicleDrivers,
      );
  void _changed() {
    _dirty = true;
    if (_submitted) {
      _errors = {
        for (final e in _validation().fieldErrors.entries)
          e.key: s.validationMessage(e.value),
      };
    }
  }

  void _reveal(String field) {
    if (field == 'assignedTo' || field == 'assignedFrom') {
      setState(() => _datesOpen = true);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = _keys[field]?.currentContext;
      if (!mounted || target == null) return;
      _focus[field]?.requestFocus();
      Scrollable.ensureVisible(
        target,
        alignment: .15,
        duration: const Duration(milliseconds: 220),
      );
    });
  }

  void _close(bool saved) {
    if (!Navigator.of(context).canPop()) return;
    setState(() => _allowPop = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.of(context).pop(saved);
    });
  }

  Future<void> cancel() async {
    if (_submitting || _correcting) return;
    if ((_dirty && _draftContent != _initialContent) || _endedPriorWork) {
      final result = await AppDialogs.unsavedChanges(
        context,
        title: s.discardTitle,
        message: _endedPriorWork ? s.transferAbandon : s.discardMessage,
        continueEditingLabel: s.continueEditing,
        discardLabel: s.discard,
      );
      if (!mounted || result != AppUnsavedChangesResult.discard) return;
    }
    _close(false);
  }

  Future<void> submit() async {
    if (_submitting || _correcting || _allowPop) return;
    if (_rereadFailed) return;
    if (widget.assignment != null && _draftContent == _initialContent) {
      _close(false);
      return;
    }
    final validation = _validation();
    setState(() {
      _submitted = true;
      _errors = {
        for (final e in validation.fieldErrors.entries)
          e.key: s.validationMessage(e.value),
      };
    });
    _formKey.currentState?.validate();
    if (_errors.isNotEmpty) {
      _reveal(_errors.keys.first);
      return;
    }
    _submitting = true;
    var confirmed = false;
    if (validation.existingPrimary case final old?) {
      confirmed = await AppDialogs.confirm(
        context,
        title: s.replacePrimaryTitle,
        message: s.replacePrimaryMessage(_driverName(old)),
        cancelLabel: s.cancel,
        confirmLabel: s.replacePrimaryConfirm,
      );
      if (!mounted || !confirmed) {
        _submitting = false;
        return;
      }
    }
    if (!mounted) return;
    final value = _value();
    context.read<VehicleDriversBloc>().add(
      widget.assignment == null
          ? CreateVehicleDriverEvent(
              value,
              primaryReplacementConfirmed: confirmed,
            )
          : UpdateVehicleDriverEvent(
              value,
              primaryReplacementConfirmed: confirmed,
            ),
    );
  }

  String _driverName(VehicleDriverEntity assignment) =>
      context
          .read<PartiesBloc>()
          .state
          .parties
          .where(
            (p) =>
                p.tenantId == widget.tenantId &&
                p.syncUuid == assignment.partyUuid,
          )
          .firstOrNull
          ?.name ??
      (assignment.driver?.name.isNotEmpty == true
          ? assignment.driver!.name
          : s.existingPrimary);
  String _vehicleLabel(VehicleDriverEntity assignment) {
    final vehicle = context
        .read<VehiclesBloc>()
        .state
        .vehicles
        .where(
          (v) =>
              v.tenantId == widget.tenantId &&
              v.syncUuid == assignment.vehicleUuid,
        )
        .firstOrNull;
    final l = AppLocalizations.of(context)!;
    if (vehicle != null) return VehicleReferenceLabel.name(vehicle, l);
    final snapshot = assignment.vehicle;
    return VehicleReferenceLabel.summary(
      l,
      number: snapshot?.vehicleNo,
      vehicleType: snapshot?.vehicleType,
      wheelCount: snapshot?.wheelCount,
      make: snapshot?.make,
      model: snapshot?.model,
      plate: snapshot?.plateNo,
    );
  }

  String _date(DateTime? value) => value == null
      ? s.unspecified
      : DateConversionHelper.format(value, CalendarType.shamsiAfg);
  Future<void> _correct(VehicleDriverEntity conflict) async {
    if (_correcting || _submitting) return;
    setState(() => _correcting = true);
    FocusManager.instance.primaryFocus?.unfocus();
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;
    try {
      final outcome = await _coordinator.correct(
        conflict,
        (exact) => showVehicleDriverForm(
          context,
          assignment: exact,
          focusField: AssignmentFocusField.endDate,
          nextWorkStarts: _from,
        ),
      );
      if (!mounted) return;
      setState(() {
        _endedPriorWork |= outcome.endedPriorWork;
        _rereadFailed = !outcome.revalidated;
        _errors = {
          for (final e in _validation().fieldErrors.entries)
            e.key: s.validationMessage(e.value),
        };
      });
    } finally {
      if (mounted) setState(() => _correcting = false);
    }
  }

  Future<void> _addDriver() async {
    if (_creatingDriver || _submitting) return;
    setState(() => _creatingDriver = true);
    FocusManager.instance.primaryFocus?.unfocus();
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;
    try {
      await showPartyCreateForm(
        context,
        initialPartyType: 'driver',
        onSaved: (party) {
          if (!mounted ||
              party.tenantId != widget.tenantId ||
              !party.hasRole(PartyRole.driver)) {
            return;
          }
          setState(() {
            _createdDriver = party;
            _partyUuid = party.syncUuid;
            _changed();
          });
        },
      );
    } finally {
      if (mounted) setState(() => _creatingDriver = false);
    }
  }

  @override
  Widget build(
    BuildContext context,
  ) => BlocConsumer<VehicleDriversBloc, VehicleDriversState>(
    listenWhen: (a, b) => a.saveStatus != b.saveStatus,
    listener: (context, state) {
      if (!_submitting || _correcting) return;
      if (state.saveStatus == VehicleDriverSaveStatus.success) {
        _close(true);
        return;
      }
      if (state.saveStatus == VehicleDriverSaveStatus.failure) {
        _submitting = false;
        if (state.saveError is VehicleDriverValidationException) {
          setState(
            () => _errors = {
              for (final e in _validation().fieldErrors.entries)
                e.key: s.validationMessage(e.value),
            },
          );
          if (_errors.isNotEmpty) _reveal(_errors.keys.first);
        }
      }
    },
    builder: (context, state) {
      final saving =
          _submitting && state.saveStatus == VehicleDriverSaveStatus.saving;
      final conflict = _validation().conflictingAssignment;
      return PopScope<Object?>(
        canPop: _allowPop,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) cancel();
        },
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (state.saveStatus == VehicleDriverSaveStatus.failure &&
                  !_correcting)
                if (state.saveError is FleetDependencyException)
                  FleetDependencyFeedback(
                    issue: state.saveError as FleetDependencyException,
                    onReturn: () => context.read<VehicleDriversBloc>().add(
                      const ResetVehicleDriverSaveEvent(),
                    ),
                  )
                else if (conflict == null)
                  AppValidationSummary(
                    title: s.saveFailed,
                    errors: [s.saveFailedMessage],
                  ),
              BlocBuilder<VehiclesBloc, VehiclesState>(
                builder: (context, vehicles) {
                  final l = AppLocalizations.of(context)!;
                  final byUuid = {
                    for (final v in vehicles.vehicles.where(
                      (v) =>
                          v.tenantId == widget.tenantId && v.deletedAt == null,
                    ))
                      v.syncUuid: v,
                  };
                  if (_selectedVehicle case final v?) {
                    byUuid.putIfAbsent(v.syncUuid, () => v);
                  }
                  final snapshot = widget.assignment?.vehicle;
                  if (snapshot != null) {
                    byUuid.putIfAbsent(
                      snapshot.syncUuid,
                      () => VehicleEntity(
                        tenantId: widget.tenantId,
                        syncUuid: snapshot.syncUuid,
                        vehicleNo: snapshot.vehicleNo,
                        plateNo: snapshot.plateNo,
                        vehicleType: snapshot.vehicleType,
                        wheelCount: snapshot.wheelCount,
                        make: snapshot.make,
                        model: snapshot.model,
                      ),
                    );
                  }
                  final today = WorkPeriodPolicy.day(clock.now());
                  final vehiclesWithDriver = {
                    for (final item in state.vehicleDrivers)
                      if (item.tenantId == widget.tenantId &&
                          item.deletedAt == null &&
                          (item.assignedFrom == null ||
                              !WorkPeriodPolicy.day(
                                item.assignedFrom!,
                              ).isAfter(today)) &&
                          (item.assignedTo == null ||
                              !WorkPeriodPolicy.day(
                                item.assignedTo!,
                              ).isBefore(today)))
                        item.vehicleUuid,
                  };
                  final items = [
                    for (final v in byUuid.values)
                      VehicleReferenceLabel.item(
                        v,
                        l,
                        badge: state.vehicleDriversLoaded
                            ? vehiclesWithDriver.contains(v.syncUuid)
                                  ? s.hasDriver
                                  : s.noDriver
                            : null,
                        badgeTone: vehiclesWithDriver.contains(v.syncUuid)
                            ? AppStatusTone.info
                            : AppStatusTone.neutral,
                      ),
                  ];
                  if (_vehicleUuid != null &&
                      !byUuid.containsKey(_vehicleUuid)) {
                    items.add(
                      AppSelectItem(
                        value: _vehicleUuid!,
                        label: l.vehicle_missing,
                      ),
                    );
                  }
                  final selected = byUuid[_vehicleUuid];
                  return Column(
                    children: [
                      FleetReferencePicker(
                        key: _keys['vehicleUuid'],
                        focusNode: _focus['vehicleUuid'],
                        value: _vehicleUuid,
                        label: s.vehicle,
                        required: true,
                        enabled: !saving,
                        items: items,
                        loading: vehicles.isLoading && items.isEmpty,
                        validator: (_) => _errors['vehicleUuid'],
                        onChanged: (value) => setState(() {
                          _vehicleUuid = value;
                          _selectedVehicle = byUuid[value];
                          if (widget.assignment == null && !_roleChosen) {
                            _primary = WorkPeriodPolicy.suggestPrimary(
                              _value(),
                              state.vehicleDrivers,
                            );
                          }
                          _changed();
                        }),
                      ),
                      if (selected != null && selected.status != 'active')
                        ActionableFeedback(
                          title: s.inactiveVehicle,
                          explanation: s.inactiveExplanation,
                          actionLabel: s.changeVehicleStatus,
                          onAction: saving
                              ? null
                              : () async {
                                  await showVehicleForm(
                                    context,
                                    vehicle: selected,
                                    focusField: VehicleFieldId.status,
                                  );
                                  if (mounted) {
                                    setState(() {
                                      _selectedVehicle = context
                                          .read<VehiclesBloc>()
                                          .state
                                          .vehicles
                                          .where(
                                            (v) =>
                                                v.syncUuid ==
                                                    selected.syncUuid &&
                                                v.tenantId == widget.tenantId,
                                          )
                                          .firstOrNull;
                                    });
                                  }
                                },
                          secondaryLabel: s.chooseVehicle,
                          onSecondary: () => _reveal('vehicleUuid'),
                        ),
                    ],
                  );
                },
              ),
              const SizedBox(height: AppSpacing.sm),
              BlocBuilder<PartiesBloc, PartiesState>(
                builder: (context, parties) {
                  final byUuid = {
                    for (final p in parties.parties.where(
                      (p) =>
                          p.tenantId == widget.tenantId &&
                          p.deletedAt == null &&
                          (p.isActive && p.hasRole(PartyRole.driver) ||
                              p.syncUuid == widget.assignment?.partyUuid),
                    ))
                      p.syncUuid: p,
                  };
                  if (_createdDriver case final p?) byUuid[p.syncUuid] = p;
                  final availability = {
                    for (final p in byUuid.values)
                      p.syncUuid: _availability(p, state.vehicleDrivers),
                  };
                  final items = [
                    for (final p in byUuid.values)
                      AppSelectItem(
                        value: p.syncUuid,
                        label: p.name,
                        tone: availability[p.syncUuid]!.tone,
                        subtitle: [
                          PartyFormPolicy.readableNumber(p),
                          availability[p.syncUuid]!.label,
                        ].where((v) => v.isNotEmpty).join(' · '),
                        searchTerms: [
                          p.phone ?? '',
                          p.phone2 ?? '',
                          PartyFormPolicy.readableNumber(p),
                        ],
                      ),
                  ];
                  if (_partyUuid != null && !byUuid.containsKey(_partyUuid)) {
                    items.add(
                      AppSelectItem(
                        value: _partyUuid!,
                        label:
                            widget.assignment?.driver?.name.isNotEmpty == true
                            ? widget.assignment!.driver!.name
                            : s.driverUnavailable,
                      ),
                    );
                  }
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      FleetReferencePicker(
                        key: _keys['partyUuid'],
                        focusNode: _focus['partyUuid'],
                        value: _partyUuid,
                        label: s.driver,
                        labelAction: AppButton(
                          size: AppButtonSize.compact,
                          wrapLabel: true,
                          label: AppLocalizations.of(
                            context,
                          )!.assignment_add_driver,
                          variant: AppButtonVariant.text,
                          onPressed: saving || _creatingDriver
                              ? null
                              : _addDriver,
                        ),
                        required: true,
                        enabled: !saving,
                        items: items,
                        loading: parties.isLoading && items.isEmpty,
                        validator: (_) => _errors['partyUuid'],
                        onChanged: (v) => setState(() {
                          _partyUuid = v;
                          _changed();
                        }),
                      ),
                      if (byUuid[_partyUuid] case final selected?)
                        if (!selected.isActive ||
                            !selected.hasRole(PartyRole.driver))
                          ActionableFeedback(
                            title: s.driverUnavailable,
                            explanation: s.t(
                              'Review this person’s active status and driver role.',
                              'فعال بودن و نقش راننده را در مشخصات این شخص بررسی کن.',
                              'د دې کس فعال حالت او د موټرچلوونکي دنده وګورئ.',
                            ),
                            actionLabel: s.t(
                              'Review driver details',
                              'بررسی مشخصات راننده',
                              'د موټرچلوونکي معلومات کتل',
                            ),
                            onAction: saving
                                ? null
                                : () => showPartyEditForm(
                                    context,
                                    selected,
                                    focusField: selected.isActive
                                        ? PartyFormFieldId.roles
                                        : PartyFormFieldId.active,
                                  ),
                            secondaryLabel: s.chooseDriver,
                            onSecondary: () => _reveal('partyUuid'),
                          ),
                    ],
                  );
                },
              ),
              if (conflict != null)
                ActionableFeedback(
                  title: s.workingWith(
                    _driverName(conflict),
                    _vehicleLabel(conflict),
                  ),
                  explanation: s.conflictPeriod(
                    _date(conflict.assignedFrom),
                    conflict.assignedTo == null
                        ? s.untilNotice
                        : _date(conflict.assignedTo),
                  ),
                  actionLabel: s.endPrevious(_vehicleLabel(conflict)),
                  onAction: saving || _correcting
                      ? null
                      : () => _correct(conflict),
                  secondaryLabel: s.chooseDriver,
                  onSecondary: () {
                    setState(() {
                      _partyUuid = null;
                      _changed();
                    });
                    _reveal('partyUuid');
                  },
                ),
              if (_endedPriorWork)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                  child: Text(s.previousEnded),
                ),
              if (_rereadFailed)
                ActionableFeedback(
                  title: s.saveFailed,
                  explanation: s.reloadRequired,
                  actionLabel: s.retry,
                  onAction: () async {
                    final ok = await _coordinator.revalidate();
                    if (mounted) setState(() => _rereadFailed = !ok);
                  },
                ),
              const SizedBox(height: AppSpacing.xs),
              Text(s.driverRole, style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: AppSpacing.xs),
              IgnorePointer(
                ignoring: saving,
                child: AppSegmentedControl<bool>(
                  enabled: !saving,
                  items: [
                    AppSelectItem(value: true, label: s.primaryShort),
                    AppSelectItem(value: false, label: s.secondaryShort),
                  ],
                  selected: {_primary},
                  onSelectionChanged: (v) => setState(() {
                    _primary = v.single;
                    _roleChosen = true;
                    _changed();
                  }),
                ),
              ),
              ProgressiveSection(
                title:
                    '${_date(_from)} — ${_to == null ? s.untilNotice : _date(_to)}',
                summary: s.periodDescription(_from, _to, clock.now()),
                expanded:
                    _datesOpen ||
                    _errors.containsKey('assignedTo') ||
                    _errors.containsKey('assignedFrom'),
                onChanged: (v) => setState(() => _datesOpen = v),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (widget.nextWorkStarts != null)
                      Text(
                        s.inclusiveBoundary(
                          _date(
                            WorkPeriodPolicy.precedingDay(
                              widget.nextWorkStarts!,
                            ),
                          ),
                        ),
                      ),
                    Focus(
                      focusNode: _focus['assignedFrom'],
                      child: AppDatePicker(
                        labelAbove: true,
                        key: _keys['assignedFrom'],
                        label: s.from,
                        calendarType: CalendarType.shamsiAfg,
                        value: _from,
                        enabled: !saving,
                        onChanged: (v) => setState(() {
                          _from = v;
                          _changed();
                        }),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Focus(
                      focusNode: _focus['assignedTo'],
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(AppRadius.medium),
                          border:
                              widget.focusField == AssignmentFocusField.endDate
                              ? Border.all(
                                  color: Theme.of(context).colorScheme.primary,
                                  width: 2,
                                )
                              : null,
                        ),
                        child: AppDatePicker(
                          labelAbove: true,
                          key: _keys['assignedTo'],
                          label: s.to,
                          calendarType: CalendarType.shamsiAfg,
                          value: _to,
                          firstDate: _from,
                          enabled: !saving,
                          errorText: _errors['assignedTo'],
                          onChanged: (v) => setState(() {
                            _to = v;
                            _changed();
                          }),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (widget.showActions)
                AppFormActionBar(
                  compact: true,
                  cancelLabel: s.cancel,
                  saveLabel: widget.assignment == null ? s.save : s.update,
                  onCancel: cancel,
                  onSave: submit,
                  state: saving
                      ? AppFormSaveState.saving
                      : AppFormSaveState.idle,
                ),
            ],
          ),
        ),
      );
    },
  );
  ({String label, AppStatusTone? tone}) _availability(
    PartyEntity party,
    Iterable<VehicleDriverEntity> rows,
  ) {
    if (!party.isActive || !party.hasRole(PartyRole.driver)) {
      return (label: s.driverUnavailable, tone: AppStatusTone.danger);
    }
    if (!context.read<VehicleDriversBloc>().state.vehicleDriversLoaded) {
      return (label: s.checkingPeriods, tone: null);
    }
    final proposed = _value();
    final test = VehicleDriverEntity(
      tenantId: proposed.tenantId,
      vehicleUuid: proposed.vehicleUuid,
      partyUuid: party.syncUuid,
      assignedFrom: _from,
      assignedTo: _to,
      syncUuid: proposed.syncUuid,
    );
    if (VehicleDriverValidators.invalidPeriod(_from, _to)) {
      return (label: s.invalidRange, tone: null);
    }
    final conflict = WorkPeriodPolicy.conflict(test, rows);
    return conflict == null
        ? (label: s.available, tone: AppStatusTone.success)
        : (
            label: s.vehicleDuringPeriod(_vehicleLabel(conflict)),
            tone: AppStatusTone.danger,
          );
  }
}
