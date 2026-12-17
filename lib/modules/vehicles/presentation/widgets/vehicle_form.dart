import 'package:go_router/go_router.dart';
import 'fleet_dependency_feedback.dart';
import '../../domain/validation/fleet_dependency.dart';
import 'dart:async';
import 'package:transit/core/preferences/adaptive_form_preferences.dart';
import 'package:transit/core/preferences/form_preference_scope.dart';
import 'package:transit/modules/parties/domain/policies/party_form_policy.dart';
import 'vehicle_reference_label.dart';
import 'package:transit/l10n/app_localizations.dart';
import 'package:transit/modules/parties/domain/entities/party_entity.dart';
import 'package:transit/modules/parties/presentation/widgets/party_create_form.dart';
import 'package:transit/modules/vehicles/domain/catalog/vehicle_suggestion_engine.dart';
import 'package:transit/modules/vehicles/domain/validation/vehicle_code_generator.dart';
import 'package:transit/modules/vehicles/domain/validation/vehicle_field_ids.dart';
import 'package:transit/modules/vehicles/domain/validation/vehicle_form_validator.dart';
import 'fleet_reference_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:transit/core/di/di.dart';
import 'package:transit/core/manager/tenant_manager.dart';
import 'package:transit/core/widgets/app_ui.dart';
import 'package:transit/modules/parties/presentation/bloc/parties_bloc.dart';
import 'package:transit/modules/parties/presentation/bloc/parties_state.dart';
import 'package:transit/modules/vehicles/domain/entities/vehicle_entity.dart';
import 'package:transit/modules/vehicles/domain/validation/vehicle_validators.dart';
import 'package:transit/modules/vehicles/presentation/bloc/vehicles_bloc.dart';
import 'package:transit/modules/vehicles/presentation/bloc/vehicles_event.dart';
import 'package:transit/modules/vehicles/presentation/bloc/vehicles_state.dart';

Future<void> showVehicleCreateForm(BuildContext context) =>
    showVehicleForm(context);

Future<void> showVehicleEditForm(BuildContext context, VehicleEntity vehicle) =>
    showVehicleForm(context, vehicle: vehicle);

Future<void> showVehicleForm(
  BuildContext context, {
  VehicleEntity? vehicle,
  VehicleFieldId? focusField,
}) async {
  final strings = VehicleStrings.of(context);
  final tenantId = sl<TenantManager>().tenant?.id;
  if (tenantId == null || (vehicle != null && vehicle.tenantId != tenantId)) {
    AppToast.error(strings.noTenant);
    return;
  }

  final vehiclesBloc = context.read<VehiclesBloc>();
  final partiesBloc = context.read<PartiesBloc>();
  String? initialVehicleNo;
  if (vehicle == null) {
    try {
      initialVehicleNo = await vehiclesBloc.suggestVehicleNumber(tenantId);
    } catch (_) {
      AppToast.error(
        strings.t(
          'Local vehicle numbers are unavailable. Retry from the list.',
          'شماره‌های محلی موتر در دسترس نیست؛ از فهرست دوباره تلاش کنید.',
          'ځايي شمېرې نشته؛ له لړلیک څخه بیا هڅه وکړئ.',
        ),
      );
      return;
    }
    if (!context.mounted) return;
  }
  final preferences = formPreferenceScope(tenantId);
  var optionalOpen = false;
  if (vehicle == null && preferences != null) {
    try {
      optionalOpen = (await preferences.read('vehicle.technical')).open;
    } catch (_) {}
    if (!context.mounted) return;
  }
  final formKey = GlobalKey<VehicleFormState>();
  final editing = vehicle != null;
  vehiclesBloc.add(const ResetVehicleSaveEvent());

  Widget form() => MultiBlocProvider(
    providers: [
      BlocProvider.value(value: vehiclesBloc),
      BlocProvider.value(value: partiesBloc),
    ],
    child: VehicleForm(
      key: formKey,
      tenantId: tenantId,
      vehicle: vehicle,
      initialVehicleNo: initialVehicleNo,
      preferences: preferences,
      optionalInitiallyOpen: optionalOpen,
      focusField: focusField,
      showActions: false,
    ),
  );

  Widget actions() => BlocBuilder<VehiclesBloc, VehiclesState>(
    bloc: vehiclesBloc,
    builder: (context, state) => AppFormActionBar(
      compact: true,
      cancelLabel: strings.cancel,
      saveLabel: editing ? strings.update : strings.save,
      onCancel: () => formKey.currentState?.cancel(),
      onSave: () => formKey.currentState?.submit(),
      state: state.saveStatus == VehicleSaveStatus.saving
          ? AppFormSaveState.saving
          : AppFormSaveState.idle,
    ),
  );
  final saved = ResponsiveHelper.of(context).isCompact
      ? await AppBottomSheet.show<bool>(
          context,
          title: editing ? strings.editVehicle : strings.addVehicle,
          showClose: false,
          expand: false,
          body: form(),
          actions: actions(),
        )
      : await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder: (_) => AppDialog(
            title: editing ? strings.editVehicle : strings.addVehicle,
            icon: editing ? Icons.edit_outlined : Icons.add_road_outlined,
            maxWidth: 820,
            actions: [SizedBox(width: 740, child: actions())],
            content: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 680),
              child: SingleChildScrollView(child: form()),
            ),
          ),
        );

  if (saved == true) {
    AppToast.success(editing ? strings.updated : strings.created);
  }
}

class VehicleForm extends StatefulWidget {
  const VehicleForm({
    super.key,
    required this.tenantId,
    this.vehicle,
    this.initialVehicleNo,
    this.preferences,
    this.optionalInitiallyOpen = false,
    this.focusField,
    this.showActions = true,
  });

  final int tenantId;
  final VehicleEntity? vehicle;
  final String? initialVehicleNo;
  final AdaptiveFormPreferences? preferences;
  final bool optionalInitiallyOpen;
  final VehicleFieldId? focusField;
  final bool showActions;

  @override
  State<VehicleForm> createState() => VehicleFormState();
}

class VehicleFormState extends State<VehicleForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _vehicleNo;
  late final TextEditingController _plateNo;
  late final TextEditingController _make;
  late final TextEditingController _model;
  late final TextEditingController _year;
  late final TextEditingController _chassisNo;
  late final TextEditingController _engineNo;
  late final TextEditingController _capacity;
  late final TextEditingController _wheelCount;
  late final TextEditingController _notes;
  String _type = 'truck';
  String _capacityUnit = 'ton';
  String _status = 'active';
  String _ownershipType = 'company_owned';
  DateTime? _registeredAt;
  String? _ownerUuid;
  bool _dirty = false;
  late final Object _initialContent;
  Object get _draftContent => (
    VehicleValidators.numberForEdit(_vehicleNo.text, original: widget.vehicle?.vehicleNo),
    _plateNo.text.trim(),
    _type,
    _wheelCount.text.trim(),
    _make.text.trim(),
    _model.text.trim(),
    _year.text.trim(),
    _chassisNo.text.trim(),
    _engineNo.text.trim(),
    _capacity.text.trim(),
    _capacityUnit,
    _ownershipType,
    _ownerUuid,
    _registeredAt,
    _status,
    _notes.text.trim(),
  );
  bool _technicalOpen = false;
  bool _editingNumber = false;
  bool _allowPop = false;
  bool _submitting = false;
  bool _submitted = false;
  PartyEntity? _createdOwner;
  final _fieldKeys = {for (final id in VehicleFieldId.values) id: GlobalKey()};
  final _focus = {for (final id in VehicleFieldId.values) id: FocusNode()};
  Map<VehicleFieldId, VehicleValidationIssue> _errors = {};

  Map<VehicleFieldId, VehicleValidationIssue> _validate() =>
      VehicleFormValidator.validate(
        text: {
          VehicleFieldId.vehicleNo: _vehicleNo.text,
          VehicleFieldId.plateNo: _plateNo.text,
          VehicleFieldId.make: _make.text,
          VehicleFieldId.model: _model.text,
          VehicleFieldId.year: _year.text,
          VehicleFieldId.chassisNo: _chassisNo.text,
          VehicleFieldId.engineNo: _engineNo.text,
          VehicleFieldId.capacity: _capacity.text,
          VehicleFieldId.wheelCount: _wheelCount.text,
          VehicleFieldId.notes: _notes.text,
        },
        ownershipType: _ownershipType,
        ownerUuid: _ownerUuid,
        existing: context.read<VehiclesBloc>().state.vehicles,
        tenantId: widget.tenantId,
        editingUuid: widget.vehicle?.syncUuid,
        originalVehicleNo: widget.vehicle?.vehicleNo,
        vehicleType: _type,
        status: _status,
        capacityUnit: _capacityUnit,
      );

  Future<void> _reveal(VehicleFieldId id) async {
    if (_technicalFields.contains(id)) setState(() => _technicalOpen = true);
    if (id == VehicleFieldId.vehicleNo) setState(() => _editingNumber = true);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final target = _fieldKeys[id]?.currentContext;
      if (!mounted || target == null) return;
      await Scrollable.ensureVisible(
        target,
        alignment: .15,
        duration: const Duration(milliseconds: 220),
      );
      if (mounted) _focus[id]?.requestFocus();
    });
  }

  Future<void> _addOwner() async {
    await showPartyCreateForm(
      context,
      initialPartyType: 'vehicle_owner',
      onSaved: (party) {
        if (!mounted ||
            party.tenantId != widget.tenantId ||
            !party.hasRole(PartyRole.vehicleOwner)) {
          return;
        }
        setState(() {
          _createdOwner = party;
          _ownerUuid = party.syncUuid;
          _markDirty();
        });
      },
    );
  }

  void _catalogChanged() {
    if (mounted) setState(() {});
  }

  Widget _suggestions(
    TextEditingController controller,
    List<String> values,
    String label,
    VehicleFieldId id,
    bool saving,
  ) => RawAutocomplete<String>(
    textEditingController: controller,
    focusNode: _focus[id]!,
    optionsBuilder: (value) => saving
        ? const Iterable<String>.empty()
        : values.where(
            (option) => option.toLowerCase().contains(value.text.toLowerCase()),
          ),
    onSelected: (_) => _markDirty(),
    fieldViewBuilder: (context, controller, focus, onSubmitted) => AppTextField(
      key: _fieldKeys[id],
      controller: controller,
      focusNode: focus,
      label: label,
      labelAbove: true,
      enabled: !saving,
      maxLength: 100,
      showCounter: false,
      validator: (_) =>
          VehicleStrings.of(context).validationMessage(_errors[id]),
    ),
    optionsViewBuilder: (context, select, options) => Align(
      alignment: AlignmentDirectional.topStart,
      child: Material(
        elevation: 4,
        borderRadius: BorderRadius.circular(AppRadius.medium),
        color: Theme.of(context).colorScheme.surfaceContainerHigh,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 300, maxHeight: 200),
          child: ListView(
            shrinkWrap: true,
            padding: EdgeInsets.zero,
            children: [
              for (final option in options)
                ListTile(title: Text(option), onTap: () => select(option)),
            ],
          ),
        ),
      ),
    ),
  );

  @override
  void initState() {
    super.initState();
    final vehicle = widget.vehicle;
    _vehicleNo = TextEditingController(
      text: VehicleValidators.readableNumber(
        vehicle?.vehicleNo ?? widget.initialVehicleNo ?? _nextVehicleNo(),
      ),
    );
    _plateNo = TextEditingController(text: vehicle?.plateNo);
    _make = TextEditingController(text: vehicle?.make);
    _model = TextEditingController(text: vehicle?.model);
    _year = TextEditingController(text: vehicle?.year?.toString());
    _chassisNo = TextEditingController(text: vehicle?.chassisNo);
    _engineNo = TextEditingController(text: vehicle?.engineNo);
    _capacity = TextEditingController(text: vehicle?.capacity?.toString());
    _wheelCount = TextEditingController(text: vehicle?.wheelCount?.toString());
    _notes = TextEditingController(text: vehicle?.notes);
    _make.addListener(_catalogChanged);
    _model.addListener(_catalogChanged);
    _type = vehicle?.vehicleType?.toLowerCase() ?? 'truck';
    _capacityUnit = vehicle?.capacityUnit ?? 'ton';
    _status = vehicle?.status ?? 'active';
    _ownershipType = vehicle?.ownershipType ?? 'company_owned';
    _registeredAt = vehicle?.registeredAt;
    _ownerUuid = vehicle?.ownerPartyUuid ?? vehicle?.owner?.syncUuid;
    _technicalOpen = widget.optionalInitiallyOpen || _hasTechnical;
    if (widget.focusField != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _reveal(widget.focusField!);
      });
    }
    _initialContent = _draftContent;
    for (final controller in [
      _vehicleNo,
      _plateNo,
      _make,
      _model,
      _year,
      _chassisNo,
      _engineNo,
      _capacity,
      _wheelCount,
      _notes,
    ]) {
      var lastText = controller.text;
      controller.addListener(() {
        if (controller.text == lastText) return;
        lastText = controller.text;
        _markDirty();
      });
    }
  }

  @override
  void dispose() {
    for (final controller in [
      _vehicleNo,
      _plateNo,
      _make,
      _model,
      _year,
      _chassisNo,
      _engineNo,
      _capacity,
      _wheelCount,
      _notes,
    ]) {
      controller.dispose();
    }
    for (final node in _focus.values) {
      node.dispose();
    }
    super.dispose();
  }

  void _markDirty() {
    _dirty = true;
    if (_submitted && mounted) setState(() => _errors = _validate());
  }

  String _nextVehicleNo() => VehicleCodeGenerator().generate(
    context
        .read<VehiclesBloc>()
        .state
        .vehicles
        .where((v) => v.tenantId == widget.tenantId)
        .map((v) => v.vehicleNo),
  );

  String? _optional(TextEditingController controller) {
    final value = controller.text.trim();
    return value.isEmpty ? null : value;
  }

  Future<void> cancel() async {
    if (_submitting) return;
    if (context.read<VehiclesBloc>().state.saveStatus ==
        VehicleSaveStatus.saving) {
      return;
    }
    if (_dirty && _draftContent != _initialContent) {
      final strings = VehicleStrings.of(context);
      final result = await AppDialogs.unsavedChanges(
        context,
        title: strings.discardTitle,
        message: strings.discardMessage,
        continueEditingLabel: strings.continueEditing,
        discardLabel: strings.discard,
      );
      if (!mounted || result != AppUnsavedChangesResult.discard) return;
    }
    setState(() => _allowPop = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.of(context).pop(false);
    });
  }

  void submit() {
    if (_submitting ||
        context.read<VehiclesBloc>().state.saveStatus ==
            VehicleSaveStatus.saving) {
      return;
    }
    setState(() {
      _submitted = true;
      _errors = _validate();
    });
    _formKey.currentState?.validate();
    if (_errors.isNotEmpty) {
      _reveal(_errors.keys.first);
      return;
    }
    if (widget.vehicle != null && _draftContent == _initialContent) {
      _closeSaved();
      return;
    }
    _submitting = true;
    final current = widget.vehicle;
    final parties = context.read<PartiesBloc>().state.parties;
    final owner =
        parties.where((party) => party.syncUuid == _ownerUuid).firstOrNull ??
        (_createdOwner?.syncUuid == _ownerUuid ? _createdOwner : null);
    final vehicle = VehicleEntity(
      id: current?.id ?? 0,
      tenantId: current?.tenantId ?? widget.tenantId,
      vehicleNo: VehicleValidators.numberForEdit(_vehicleNo.text, original: current?.vehicleNo),
      plateNo: VehicleValidators.normalizeOptional(_plateNo.text),
      vehicleType: _type,
      wheelCount: int.tryParse(VehicleValidators.normalizeDigits(_wheelCount.text).trim()),
      make: VehicleValidators.normalizeOptional(_make.text),
      model: VehicleValidators.normalizeOptional(_model.text),
      year: int.tryParse(VehicleValidators.normalizeDigits(_year.text).trim()),
      chassisNo: VehicleValidators.normalizeChassisNo(_chassisNo.text),
      engineNo: VehicleValidators.normalizeOptional(_engineNo.text),
      capacity: double.tryParse(
        VehicleValidators.normalizeDigits(
          _capacity.text,
        ).trim().replaceAll(',', '.'),
      ),
      capacityUnit: _capacity.text.trim().isEmpty ? null : _capacityUnit,
      ownerPartyId:
          owner?.id ?? (_ownerUuid != null ? current?.ownerPartyId : null),
      ownerPartyUuid: _ownerUuid,
      ownershipType: _ownershipType,
      registeredAt: _registeredAt,
      owner: _ownerUuid == current?.owner?.syncUuid ? current?.owner : null,
      status: _status,
      notes: _optional(_notes),
      syncUuid: current?.syncUuid ?? '',
      syncStatus: current?.syncStatus ?? 'pending',
      syncAction: current == null ? 'insert' : 'update',
      deletedAt: current?.deletedAt,
      createdAt: current?.createdAt,
      updatedAt: current?.updatedAt,
    );
    context.read<VehiclesBloc>().add(
      current == null
          ? CreateVehicleEvent(vehicle)
          : UpdateVehicleEvent(vehicle),
    );
  }

  static const _technicalFields = {
    VehicleFieldId.make,
    VehicleFieldId.model,
    VehicleFieldId.year,
    VehicleFieldId.chassisNo,
    VehicleFieldId.engineNo,
    VehicleFieldId.notes,
  };
  bool get _hasTechnical =>
      [
        _make,
        _model,
        _year,
        _chassisNo,
        _engineNo,
        _notes,
      ].any((c) => c.text.trim().isNotEmpty) ||
      _registeredAt != null;
  void _closeSaved() {
    if (!Navigator.of(context).canPop()) return;
    setState(() => _allowPop = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.of(context).pop(true);
    });
  }

  Widget _input(
    VehicleFieldId id,
    TextEditingController controller,
    String label,
    bool saving, {
    int? maxLength,
    bool number = false,
  }) => AppTextField(
    key: _fieldKeys[id],
    focusNode: _focus[id],
    labelAbove: true,
    label: label,
    controller: controller,
    enabled: !saving,
    maxLength: maxLength,
    showCounter: false,
    numericPresentation: id == VehicleFieldId.capacity || id == VehicleFieldId.wheelCount,
    keyboardType: number
        ? TextInputType.numberWithOptions(decimal: id != VehicleFieldId.wheelCount)
        : null,
    validator: (_) {
      final strings = VehicleStrings.of(context);
      final issue = _errors[id];
      if (id == VehicleFieldId.wheelCount && issue != null) {
        return strings.t('Enter a whole number from 1 to 64', 'عدد صحیح از ۱ تا ۶۴ وارد کنید', 'له ۱ څخه تر ۶۴ پورې بشپړ عدد ولیکئ');
      }
      return strings.validationMessage(issue);
    },
  );
  Widget _select(
    VehicleFieldId id,
    String value,
    String label,
    Iterable<String> values,
    String Function(String) text,
    bool saving,
    void Function(String) change,
  ) => AppDropdown<String>(
    key: _fieldKeys[id],
    focusNode: _focus[id],
    labelAbove: true,
    value: value,
    label: label,
    enabled: !saving,
    items: [
      for (final v in {...values, value})
        AppSelectItem(value: v, label: text(v)),
    ],
    validator: (_) => VehicleStrings.of(context).validationMessage(_errors[id]),
    onChanged: (v) {
      if (v != null) {
        setState(() {
          change(v);
          _markDirty();
        });
      }
    },
  );
  Widget _ownerSelector(VehicleStrings strings, bool saving) =>
      BlocBuilder<PartiesBloc, PartiesState>(
        builder: (context, state) {
          final owners = {
            for (final p in state.parties.where(
              (p) =>
                  p.tenantId == widget.tenantId &&
                  p.deletedAt == null &&
                  (p.isActive || p.syncUuid == _ownerUuid) &&
                  (_ownershipType == 'company_owned' ||
                      p.hasRole(PartyRole.vehicleOwner) ||
                      p.syncUuid == _ownerUuid),
            ))
              p.syncUuid: p,
          };
          if (_createdOwner case final owner?) owners[owner.syncUuid] = owner;
          final items = [
            for (final p in owners.values)
              AppSelectItem(
                value: p.syncUuid,
                label: p.name,
                subtitle: PartyFormPolicy.readableNumber(p),
              ),
          ];
          if (_ownerUuid != null && !owners.containsKey(_ownerUuid)) {
            items.add(
              AppSelectItem(
                value: _ownerUuid!,
                label:
                    widget.vehicle?.owner?.name ??
                    strings.t(
                      'Owner unavailable',
                      'مالک در دسترس نیست',
                      'مالک شتون نه لري',
                    ),
              ),
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FleetReferencePicker(
                key: _fieldKeys[VehicleFieldId.owner],
                focusNode: _focus[VehicleFieldId.owner],
                value: _ownerUuid,
                label: strings.owner,
                required: _ownershipType != 'company_owned',
                enabled: !saving,
                items: items,
                loading: state.isLoading && items.isEmpty,
                validator: (_) =>
                    strings.validationMessage(_errors[VehicleFieldId.owner]),
                onChanged: (v) => setState(() {
                  _ownerUuid = v;
                  _markDirty();
                }),
              ),
              AppButton(
                label: strings.t(
                  '+ Add owner',
                  '+ افزودن مالک',
                  '+ مالک زیاتول',
                ),
                variant: AppButtonVariant.text,
                onPressed: saving ? null : _addOwner,
              ),
            ],
          );
        },
      );

  @override
  Widget build(BuildContext context) {
    final strings = VehicleStrings.of(context);
    return BlocConsumer<VehiclesBloc, VehiclesState>(
      listenWhen: (previous, current) =>
          previous.saveStatus != current.saveStatus,
      listener: (context, state) {
        if (state.saveStatus == VehicleSaveStatus.failure ||
            state.saveStatus == VehicleSaveStatus.idle) {
          _submitting = false;
        }
        if (state.saveStatus == VehicleSaveStatus.failure &&
            state.saveError is VehicleValidationException) {
          final issue = (state.saveError as VehicleValidationException).issue;
          final field = switch (issue) {
            VehicleValidationIssue.duplicateVehicleNo ||
            VehicleValidationIssue.invalidFormat ||
            VehicleValidationIssue.required => VehicleFieldId.vehicleNo,
            VehicleValidationIssue.duplicatePlateNo => VehicleFieldId.plateNo,
            VehicleValidationIssue.duplicateChassisNo =>
              VehicleFieldId.chassisNo,
            VehicleValidationIssue.invalidYear => VehicleFieldId.year,
            VehicleValidationIssue.negative => VehicleFieldId.capacity,
            VehicleValidationIssue.ownerRequired => VehicleFieldId.owner,
            _ => null,
          };
          if (field != null) {
            setState(() {
              _submitted = true;
              _errors[field] = issue;
            });
            _formKey.currentState?.validate();
            _reveal(field);
          }
        }
        if (state.saveStatus == VehicleSaveStatus.success && _submitting) {
          final preferences = widget.preferences;
          if (preferences != null) {
            unawaited(
              preferences
                  .recordSaved(
                    'vehicle.technical',
                    hasOptionalValues: _hasTechnical,
                  )
                  .catchError((Object _) {}),
            );
          }
          _closeSaved();
        }
      },
      builder: (context, state) {
        final saving = state.saveStatus == VehicleSaveStatus.saving;
        return PopScope<Object?>(
          canPop: _allowPop,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) cancel();
          },
          child: Form(
            key: _formKey,
            autovalidateMode: _submitted
                ? AutovalidateMode.onUserInteraction
                : AutovalidateMode.disabled,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (state.saveStatus == VehicleSaveStatus.failure &&
                    state.saveError is FleetDependencyException)
                  FleetDependencyFeedback(
                    issue: state.saveError as FleetDependencyException,
                    onReturn: () {
                      context.read<VehiclesBloc>().add(
                        const ResetVehicleSaveEvent(),
                      );
                      _reveal(VehicleFieldId.status);
                    },
                  ),
                if (state.saveStatus == VehicleSaveStatus.failure &&
                    state.saveError is! FleetDependencyException) ...[
                  AppValidationSummary(
                    title: strings.saveFailed,
                    errors: [
                      if (state.saveError case VehicleValidationException(
                        :final issue,
                      ))
                        strings.validationMessage(issue) ??
                            strings.saveFailedMessage
                      else
                        strings.saveFailedMessage,
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                ],
                for (final field in [
                  VehicleFieldId.vehicleNo,
                  VehicleFieldId.plateNo,
                  VehicleFieldId.chassisNo,
                ])
                  if ([
                    VehicleValidationIssue.duplicateVehicleNo,
                    VehicleValidationIssue.duplicatePlateNo,
                    VehicleValidationIssue.duplicateChassisNo,
                  ].contains(_errors[field]))
                    if (VehicleFormValidator.duplicateRecord(
                          field: field,
                          value: field == VehicleFieldId.vehicleNo
                              ? _vehicleNo.text
                              : field == VehicleFieldId.plateNo
                              ? _plateNo.text
                              : _chassisNo.text,
                          existing: state.vehicles,
                          tenantId: widget.tenantId,
                          editingUuid: widget.vehicle?.syncUuid,
                        )
                        case final matching?)
                      ActionableFeedback(
                        title: strings.validationMessage(_errors[field])!,
                        explanation: VehicleReferenceLabel.item(
                          matching,
                          AppLocalizations.of(context)!,
                        ).label,
                        actionLabel: strings.t(
                          'View matching vehicle',
                          'دیدن موتر ثبت‌شده',
                          'ثبت شوی موټر کتل',
                        ),
                        onAction: () async {
                          await context.push(
                            '/fleet/vehicles/${Uri.encodeComponent(matching.syncUuid)}',
                          );
                          if (mounted) setState(() => _errors = _validate());
                        },
                        secondaryLabel: strings.t(
                          'Correct this value',
                          'اصلاح این مقدار',
                          'دا ارزښت سمول',
                        ),
                        onSecondary: () => _reveal(field),
                      ),
                AppFormSummary(
                  inline: true,
                  label: strings.vehicleNo,
                  value: _vehicleNo.text,
                  editLabel: strings.t(
                    'Change number',
                    'تغییر شماره',
                    'شمېره بدلول',
                  ),
                  onEdit: saving
                      ? null
                      : () => _reveal(VehicleFieldId.vehicleNo),
                ),
                Offstage(
                  offstage:
                      !_editingNumber &&
                      _errors[VehicleFieldId.vehicleNo] == null,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: AppTextField(
                      key: _fieldKeys[VehicleFieldId.vehicleNo],
                      focusNode: _focus[VehicleFieldId.vehicleNo],
                      labelAbove: true,
                      label: strings.vehicleNo,
                      controller: _vehicleNo,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        TextInputFormatter.withFunction((oldValue, newValue) {
                          final digits = VehicleValidators.normalizeDigits(
                            newValue.text,
                          );
                          if (RegExp(r'[^0-9]').hasMatch(digits)) {
                            return oldValue;
                          }
                          return digits == newValue.text
                              ? newValue
                              : newValue.copyWith(
                                  text: digits,
                                  composing: TextRange.empty,
                                );
                        }),
                      ],
                      enabled: !saving,
                      readOnly: !_editingNumber,
                      required: true,
                      textDirection: TextDirection.ltr,
                      maxLength: 9,
                      showCounter: false,
                      errorText: strings.validationMessage(
                        _errors[VehicleFieldId.vehicleNo],
                      ),
                      suffixIcon: IconButton(
                        tooltip: strings.t(
                          'Change number',
                          'تغییر شماره',
                          'شمېره بدلول',
                        ),
                        onPressed: saving
                            ? null
                            : () {
                                setState(() => _editingNumber = true);
                                _focus[VehicleFieldId.vehicleNo]!
                                    .requestFocus();
                              },
                        icon: const Icon(Icons.edit_outlined),
                      ),
                    ),
                  ),
                ),
                AppResponsiveFormLayout(
                  compactColumns: 1,
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    _select(
                      VehicleFieldId.type,
                      _type,
                      strings.type,
                      VehicleValidators.vehicleTypes,
                      strings.vehicleType,
                      saving,
                      (v) => _type = v,
                    ),
                    _input(
                      VehicleFieldId.wheelCount,
                      _wheelCount,
                      strings.wheelCount,
                      saving,
                      maxLength: 2,
                      number: true,
                    ),
                    _input(
                      VehicleFieldId.plateNo,
                      _plateNo,
                      strings.plateNo,
                      saving,
                      maxLength: 100,
                    ),
                    _select(
                      VehicleFieldId.ownershipType,
                      _ownershipType,
                      strings.ownershipType,
                      VehicleValidators.ownershipTypes,
                      strings.ownershipTypeValue,
                      saving,
                      (v) => _ownershipType = v,
                    ),
                    if (_ownershipType != 'company_owned' || _ownerUuid != null)
                      AppFormItem(
                        span: 2,
                        child: _ownerSelector(strings, saving),
                      ),
                    AppFormItem(
                      span: 2,
                      child: AppResponsiveFormLayout(
                        compactColumns:
                            MediaQuery.textScalerOf(context).scale(14) > 20
                            ? 1
                            : 2,
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.sm,
                        children: [
                          _input(
                            VehicleFieldId.capacity,
                            _capacity,
                            strings.capacity,
                            saving,
                            number: true,
                          ),
                          _select(
                            VehicleFieldId.capacityUnit,
                            _capacityUnit,
                            strings.unit,
                            VehicleValidators.capacityUnits,
                            (v) => v == 'kg'
                                ? strings.t('Kilograms', 'کیلوگرام', 'کیلوګرام')
                                : strings.t('Metric tons', 'تُن', 'ټن'),
                            saving,
                            (v) => _capacityUnit = v,
                          ),
                        ],
                      ),
                    ),
                    AppFormItem(
                      span: 2,
                      child: Focus(
                        key: _fieldKeys[VehicleFieldId.status],
                        focusNode: _focus[VehicleFieldId.status],
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              strings.status,
                              style: Theme.of(context).textTheme.labelLarge,
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            IgnorePointer(
                              ignoring: saving,
                              child: AppSegmentedControl<String>(
                                enabled: !saving,
                                items: [
                                  for (final value in {
                                    'active',
                                    'maintenance',
                                    'inactive',
                                    _status,
                                  })
                                    AppSelectItem(
                                      value: value,
                                      label: strings.vehicleStatus(value),
                                    ),
                                ],
                                selected: {_status},
                                onSelectionChanged: (values) => setState(() {
                                  _status = values.single;
                                  _markDirty();
                                }),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                ProgressiveSection(
                  title: strings.t(
                    'Add technical and other details',
                    'افزودن مشخصات تخنیکی و معلومات دیگر',
                    'تخنیکي او نور معلومات زیاتول',
                  ),
                  expanded:
                      _technicalOpen ||
                      _errors.keys.any(_technicalFields.contains),
                  onChanged: (v) => setState(() => _technicalOpen = v),
                  child: AppResponsiveFormLayout(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [
                      _suggestions(
                        _make,
                        VehicleSuggestionEngine.makes(_type),
                        strings.make,
                        VehicleFieldId.make,
                        saving,
                      ),
                      _suggestions(
                        _model,
                        VehicleSuggestionEngine.models(_type, _make.text),
                        strings.model,
                        VehicleFieldId.model,
                        saving,
                      ),
                      _input(
                        VehicleFieldId.year,
                        _year,
                        strings.t(
                          'Manufacturing year (Gregorian)',
                          'سال ساخت (میلادی)',
                          'د جوړېدو کال (میلادي)',
                        ),
                        saving,
                        number: true,
                      ),
                      _input(
                        VehicleFieldId.chassisNo,
                        _chassisNo,
                        strings.chassisNo,
                        saving,
                        maxLength: 150,
                      ),
                      _input(
                        VehicleFieldId.engineNo,
                        _engineNo,
                        strings.engineNo,
                        saving,
                        maxLength: 150,
                      ),
                      AppDatePicker(
                        labelAbove: true,
                        label: strings.registeredAt,
                        calendarType: CalendarType.shamsiAfg,
                        value: _registeredAt,
                        enabled: !saving,
                        onChanged: (v) => setState(() {
                          _registeredAt = v;
                          _markDirty();
                        }),
                      ),
                      AppFormItem(
                        span: 2,
                        child: AppMultilineField(
                          labelAbove: true,
                          controller: _notes,
                          enabled: !saving,
                          label: strings.notes,
                          minLines: 2,
                          maxLines: 4,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                if (widget.showActions)
                  AppFormActionBar(
                    compact: true,
                    stackOnCompact: false,
                    cancelLabel: strings.cancel,
                    saveLabel: widget.vehicle == null
                        ? strings.save
                        : strings.update,
                    onCancel: saving ? null : cancel,
                    onSave: saving ? null : submit,
                    state: saving
                        ? AppFormSaveState.saving
                        : state.saveStatus == VehicleSaveStatus.failure
                        ? AppFormSaveState.failed
                        : AppFormSaveState.idle,
                    statusLabel: saving
                        ? strings.saving
                        : state.saveStatus == VehicleSaveStatus.failure
                        ? strings.saveFailed
                        : null,
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class VehicleStrings {
  const VehicleStrings(this.languageCode);

  factory VehicleStrings.of(BuildContext context) =>
      VehicleStrings(Localizations.localeOf(context).languageCode);

  final String languageCode;
  bool get _en => languageCode == 'en';
  bool get _pa => languageCode == 'pa' || languageCode == 'ps';
  String t(String en, String fa, String pa) => _en ? en : (_pa ? pa : fa);

  String get vehicles => lookupAppLocalizations(
    Locale(
      _pa
          ? 'pa'
          : _en
          ? 'en'
          : 'fa',
    ),
  ).nav_vehicles;
  String get description => t(
    'Manage fleet identity, ownership, capacity and availability',
    'مشخصات، مالکیت، ظرفیت و دسترسی وسایط را مدیریت کنید',
    'د وسایطو پېژندنه، مالکیت، ظرفیت او شتون اداره کړئ',
  );
  String get addVehicle => t('Add vehicle', 'افزودن موتر', 'واسطه زیاتول');
  String get editVehicle => t('Edit vehicle', 'ویرایش موتر', 'واسطه سمول');
  String get formDescription => t(
    'Changes are saved locally and synchronized when online.',
    'تغییرات محلی ذخیره و هنگام اتصال همگام می‌شوند.',
    'بدلونونه ځايي خوندي او د انلاین کېدو پر مهال همغږي کېږي.',
  );
  String get identity =>
      t('Vehicle identity', 'مشخصات واسطه', 'د واسطې پېژندنه');
  String get specifications =>
      t('Specifications', 'مشخصات تخنیکی', 'تخنیکي ځانګړنې');
  String get ownership =>
      t('Ownership and notes', 'مالکیت و یادداشت', 'مالکیت او یادښت');
  String get vehicleNo => t('Vehicle number', 'شماره موتر', 'د واسطې شمېره');
  String get plateNo => t('Plate number', 'نمبر پلیت', 'پلېټ شمېره');
  String get type => t('Type', 'نوع', 'ډول');
  String get wheelCount => t('Wheel count (optional)', 'تعداد تایر (اختیاری)', 'د ټایرونو شمېر (اختیاري)');
  String get status => t('Status', 'وضعیت', 'حالت');
  String get make => t('Make', 'برند', 'جوړوونکی');
  String get model => t('Model', 'مدل', 'ماډل');
  String get year => t(
    'Manufacturing year (Gregorian)',
    'سال ساخت (میلادی)',
    'د جوړېدو کال (میلادي)',
  );
  String get chassisNo => t('Chassis number', 'شماره شاسی', 'د شاسي شمېره');
  String get engineNo => t('Engine number', 'شماره انجن', 'د انجن شمېره');
  String get capacity => t('Capacity', 'ظرفیت', 'ظرفیت');
  String capacityUnitLabel(String value) =>
      value == 'kg' ? t('kg', 'کیلوگرام', 'کیلوګرام') : t('ton', 'تُن', 'ټن');
  String get unit => t('Unit', 'واحد', 'واحد');
  String get owner => t('Owner', 'مالک', 'مالک');
  String get ownershipType => t('Ownership type', 'نوع مالکیت', 'د مالکیت ډول');
  String get registeredAt => t('Registered at', 'تاریخ ثبت', 'د ثبت نېټه');
  String get notes => t('Notes', 'یادداشت', 'یادښت');
  String get optional => t('Optional', 'اختیاری', 'اختیاري');
  String get save => t('Save vehicle', 'ذخیره واسطه', 'واسطه خوندي کول');
  String get update =>
      t('Save changes', 'ذخیرهٔ تغییرات', 'بدلونونه خوندي کول');
  String get cancel => t('Cancel', 'لغو', 'لغوه');
  String get saving => t('Saving…', 'در حال ذخیره…', 'خوندي کېږي…');
  String get saveFailed => t('Could not save', 'ذخیره نشد', 'خوندي نه شو');
  String get saveFailedMessage => t(
    'Review the details and try again.',
    'جزئیات را بررسی و دوباره تلاش کنید.',
    'معلومات وګورئ او بیا هڅه وکړئ.',
  );
  String get requiredField => t('Required', 'الزامی', 'اړین');
  String get invalidYear =>
      t('Enter a valid year', 'سال ساخت معتبر وارد کنید.', 'سم کال ولیکئ');
  String? validationMessage(VehicleValidationIssue? issue) => switch (issue) {
    null => null,
    VehicleValidationIssue.required => requiredField,
    VehicleValidationIssue.invalidFormat => t(
      'Use the format VH-000001',
      'از قالب VH-000001 استفاده کنید',
      'د VH-000001 بڼه وکاروئ',
    ),
    VehicleValidationIssue.tooLong => t(
      'Value is too long',
      'مقدار بیش از حد طولانی است',
      'ارزښت ډېر اوږد دی',
    ),
    VehicleValidationIssue.invalidValue => t(
      'Invalid value',
      'مقدار نامعتبر',
      'ناسم ارزښت',
    ),
    VehicleValidationIssue.invalidYear => invalidYear,
    VehicleValidationIssue.negative => t(
      'Cannot be negative',
      'نمی‌تواند منفی باشد',
      'منفي کېدای نشي',
    ),
    VehicleValidationIssue.ownerRequired => t(
      'Select an owner for this ownership type',
      'برای این نوع مالکیت، مالک را انتخاب کنید',
      'د دې مالکیت ډول لپاره مالک وټاکئ',
    ),
    VehicleValidationIssue.duplicateVehicleNo => t(
      'Vehicle number already exists',
      'شماره واسطه از قبل موجود است',
      'د واسطې شمېره مخکې شته',
    ),
    VehicleValidationIssue.duplicatePlateNo => t(
      'Plate number already exists',
      'شماره پلیت از قبل موجود است',
      'د پلېټ شمېره مخکې شته',
    ),
    VehicleValidationIssue.duplicateChassisNo => t(
      'Chassis number already exists',
      'شماره شاسی از قبل موجود است',
      'د شاسي شمېره مخکې شته',
    ),
  };
  String get noTenant => t(
    'No company is selected',
    'شرکت انتخاب نشده است',
    'شرکت نه دی ټاکل شوی',
  );
  String get created =>
      t('Vehicle added', 'واسطه افزوده شد', 'واسطه زیاته شوه');
  String get updated =>
      t('Vehicle updated', 'واسطه به‌روز شد', 'واسطه تازه شوه');
  String get discardTitle =>
      t('Discard changes?', 'تغییرات لغو شود؟', 'بدلونونه لغوه شي؟');
  String get discardMessage => t(
    'Your unsaved changes will be lost.',
    'تغییرات ذخیره‌نشده از بین می‌روند.',
    'نه خوندي شوي بدلونونه به له منځه ولاړ شي.',
  );
  String get continueEditing =>
      t('Continue editing', 'ادامه ویرایش', 'سمون ته دوام');
  String get discard => t('Discard', 'لغو تغییرات', 'بدلونونه لغوه کول');

  String vehicleType(String value) => VehicleReferenceLabel.type(
    value,
    lookupAppLocalizations(
      Locale(
        _pa
            ? 'pa'
            : _en
            ? 'en'
            : 'fa',
      ),
    ),
  );

  String ownershipTypeValue(String value) => switch (value) {
    'company_owned' => t('Company owned', 'ملکیت شرکت', 'د شرکت ملکیت'),
    'third_party_owned' => t(
      'Third-party owned',
      'ملکیت شخص ثالث',
      'د درېیم لوري ملکیت',
    ),
    'leased' => t('Leased', 'اجاره‌ای', 'په اجاره'),
    'contracted' => t('Contracted', 'قراردادی', 'قراردادي'),
    _ => value,
  };

  String vehicleStatus(String value) => switch (value) {
    'active' => t('Active', 'فعال', 'فعال'),
    'maintenance' => t('Maintenance', 'تحت ترمیم', 'ترمیم کې'),
    _ => t('Inactive', 'غیرفعال', 'غیرفعال'),
  };
}
