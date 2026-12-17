import 'package:transit/core/preferences/adaptive_form_preferences.dart';
import 'package:transit/core/preferences/form_preference_scope.dart';
import '../../domain/policies/party_form_policy.dart';
import 'dart:async';
import '../../domain/validation/party_contact.dart';
import '../../domain/validation/party_information_issue.dart';
import 'party_information_warnings.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:transit/core/di/di.dart';
import 'package:transit/core/manager/tenant_manager.dart';
import 'package:transit/core/shell/desktop_shell.dart';
import 'package:transit/core/widgets/app_ui.dart';
import 'package:transit/modules/parties/domain/entities/party_entity.dart';
import 'package:transit/modules/parties/data/models/party_model.dart';
import 'package:transit/modules/parties/domain/validation/party_code_generator.dart';
import 'package:transit/modules/parties/domain/validation/party_form_validator.dart';
import 'package:transit/modules/parties/domain/validation/party_form_field_ids.dart';
import 'package:uuid/uuid.dart';
import 'package:transit/modules/parties/presentation/bloc/parties_bloc.dart';
import 'package:transit/modules/parties/presentation/bloc/parties_event.dart';
import 'package:transit/modules/parties/presentation/bloc/parties_state.dart';

final _openPartyForms = Expando<bool>();

Future<void> showPartyCreateForm(
  BuildContext context, {
  String initialPartyType = 'customer',
  ValueChanged<PartyEntity>? onSaved,
}) => showPartyForm(
  context,
  initialPartyType: initialPartyType,
  onSaved: onSaved,
);

Future<void> showPartyEditForm(
  BuildContext context,
  PartyEntity party, {
  bool focusPhone = false,
  PartyFormFieldId? focusField,
}) => showPartyForm(
  context,
  party: party,
  focusPhone: focusPhone,
  focusField: focusField,
);

Future<void> showPartyForm(
  BuildContext context, {
  PartyEntity? party,
  bool focusPhone = false,
  PartyFormFieldId? focusField,
  String initialPartyType = 'customer',
  ValueChanged<PartyEntity>? onSaved,
}) async {
  final strings = PartyCreateStrings.of(context);
  final tenantId = sl<TenantManager>().tenant?.id;
  if (tenantId == null || (party != null && party.tenantId != tenantId)) {
    AppToast.error(strings.noTenant);
    return;
  }

  final bloc = context.read<PartiesBloc>();
  if (_openPartyForms[bloc] == true) return;
  _openPartyForms[bloc] = true;
  try {
    final preferences = formPreferenceScope(tenantId);
    var optionalOpen = party != null && PartyFormPolicy.hasAdditional(party);
    if (party == null && preferences != null) {
      try {
        optionalOpen = (await preferences.read('party.additional')).open;
      } catch (_) {
        /* UI defaults must not block data entry. */
      }
      if (!context.mounted) return;
    }
    final formKey = GlobalKey<_PartyCreateFormState>();
    final editing = party != null;
    bloc.add(const ResetPartySaveEvent());
    final saved = ResponsiveHelper.of(context).isCompact
        ? await AppBottomSheet.show<bool>(
            context,
            title: editing ? strings.editParty : strings.addParty,
            showClose: false,
            expand: false,
            body: BlocProvider.value(
              value: bloc,
              child: PartyCreateForm(
                key: formKey,
                tenantId: tenantId,
                preferences: preferences,
                optionalInitiallyOpen: optionalOpen,
                focusPhone: focusPhone,
                focusField: focusField,
                party: party,
                initialPartyType: initialPartyType,
                showActions: false,
              ),
            ),
            actions: BlocProvider.value(
              value: bloc,
              child: _PartyFormActions(
                editing: editing,
                onCancel: () => formKey.currentState?.cancel(),
                onSave: () => formKey.currentState?.submit(),
              ),
            ),
          )
        : await showDialog<bool>(
            context: context,
            barrierDismissible: false,
            builder: (_) => BlocProvider.value(
              value: bloc,
              child: BlocBuilder<PartiesBloc, PartiesState>(
                buildWhen: (previous, current) =>
                    previous.saveStatus != current.saveStatus,
                builder: (context, state) {
                  final saving = state.saveStatus == PartySaveStatus.saving;
                  final form = PartyCreateForm(
                    key: formKey,
                    tenantId: tenantId,
                    preferences: preferences,
                    optionalInitiallyOpen: optionalOpen,
                    focusPhone: focusPhone,
                    focusField: focusField,
                    party: party,
                    initialPartyType: initialPartyType,
                    showActions: false,
                  );
                  if (ResponsiveHelper.of(context).isExpanded) {
                    return DesktopFormShell(
                      title: editing ? strings.editParty : strings.addParty,
                      icon: editing
                          ? Icons.edit_outlined
                          : Icons.person_add_alt_1_outlined,
                      onClose: saving
                          ? null
                          : () => formKey.currentState?.cancel(),
                      maxWidth: 840,
                      maxHeight: 760,
                      footer: _PartyFormActions(
                        editing: editing,
                        onCancel: () => formKey.currentState?.cancel(),
                        onSave: () => formKey.currentState?.submit(),
                      ),
                      child: form,
                    );
                  }
                  return AppDialog(
                    title: editing ? strings.editParty : strings.addParty,
                    icon: editing
                        ? Icons.edit_outlined
                        : Icons.person_add_alt_1_outlined,
                    maxWidth: 720,
                    content: ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 620),
                      child: SingleChildScrollView(
                        child: form,
                      ),
                    ),
                    actions: [
                      AppButton(
                        label: strings.cancel,
                        variant: AppButtonVariant.text,
                        onPressed: saving
                            ? null
                            : () => formKey.currentState?.cancel(),
                      ),
                      AppButton(
                        label: editing ? strings.update : strings.save,
                        icon: Icons.save_outlined,
                        loading: saving,
                        onPressed: saving
                            ? null
                            : () => formKey.currentState?.submit(),
                      ),
                    ],
                  );
                },
              ),
            ),
          );

    if (saved == true) {
      final selected = bloc.state.selectedParty;
      if (selected != null) onSaved?.call(selected);
      AppToast.success(
        editing ? strings.updatedMessage : strings.createdMessage,
      );
    }
  } finally {
    _openPartyForms[bloc] = false;
  }
}

class PartyCreateForm extends StatefulWidget {
  const PartyCreateForm({
    super.key,
    required this.tenantId,
    this.party,
    this.preferences,
    this.optionalInitiallyOpen = false,
    this.focusPhone = false,
    this.focusField,
    this.showActions = true,
    this.initialPartyType = 'customer',
  });

  final int tenantId;
  final PartyEntity? party;
  final AdaptiveFormPreferences? preferences;
  final bool optionalInitiallyOpen;
  final bool focusPhone;
  final PartyFormFieldId? focusField;
  final bool showActions;
  final String initialPartyType;

  @override
  State<PartyCreateForm> createState() => _PartyCreateFormState();
}

class _PartyCreateFormState extends State<PartyCreateForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _codeController;
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _phone2Controller;
  late final String _apiCode;
  Timer? _warningDebounce;
  late final TextEditingController _cityController;
  late final TextEditingController _emailController;
  late final TextEditingController _addressController;
  late final TextEditingController _notesController;
  late final TextEditingController _driverCodeController;
  late final TextEditingController _licenseNoController;
  Set<PartyRole> _roles = {PartyRole.customer};
  bool _editingNumber = false;
  String _partyKind = 'individual';
  bool _isActive = true;
  bool _dirty = false;
  late final PartyEntity _initialDraft;
  bool _optionalOpen = false;
  bool _driverOpen = false;
  bool _allowPop = false;
  DateTime? _licenseExpiry;
  late final String _draftUuid;
  bool _submitted = false;
  bool _submitting = false;
  final _fieldKeys = {
    for (final id in PartyFormFieldId.values) id: GlobalKey(),
  };
  final _focus = {for (final id in PartyFormFieldId.values) id: FocusNode()};
  Map<PartyFormFieldId, String> _errors = {};

  @override
  void initState() {
    super.initState();
    final party = widget.party;
    _draftUuid = party?.syncUuid ?? const Uuid().v4();
    _codeController = TextEditingController(
      text: party == null ? null : PartyFormPolicy.readableNumber(party),
    );
    _nameController = TextEditingController(text: party?.name);
    _phoneController = TextEditingController(text: party?.phone);
    _phone2Controller = TextEditingController(text: party?.phone2);
    _cityController = TextEditingController(text: party?.city);
    _emailController = TextEditingController(text: party?.email);
    _addressController = TextEditingController(text: party?.address);
    _notesController = TextEditingController(text: party?.notes);
    _roles = PartyFormPolicy.initialRoles(party, widget.initialPartyType);
    _optionalOpen =
        widget.optionalInitiallyOpen ||
        (party != null &&
            (PartyFormPolicy.hasAdditional(party) || !party.isActive));
    _driverOpen =
        party?.licenseNo?.isNotEmpty == true || party?.licenseExpiry != null;
    _apiCode =
        party?.partyCode ??
        const PartyCodeGenerator().generate(_roles.first, uuid: _draftUuid);
    if (party == null) {
      _codeController.text = const PartyNumberGenerator().suggest(
        context
            .read<PartiesBloc>()
            .state
            .parties
            .where((p) => p.tenantId == widget.tenantId)
            .map((p) => p.displayCode),
      );
    }
    if (widget.focusPhone || widget.focusField != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _reveal(widget.focusField ?? PartyFormFieldId.phone);
      });
    }
    _partyKind = party?.partyKind ?? 'individual';
    _isActive = party?.isActive ?? true;
    _driverCodeController = TextEditingController(text: party?.driverCode);
    _licenseNoController = TextEditingController(text: party?.licenseNo);
    _licenseExpiry = party?.licenseExpiry;
    if (party == null &&
        _roles.contains(PartyRole.driver) &&
        _driverCodeController.text.isEmpty) {
      _driverCodeController.text = const DriverCodeGenerator().generate(
        uuid: _draftUuid,
      );
    }
    _initialDraft = _value();
    for (final controller in [
      _codeController,
      _nameController,
      _phoneController,
      _phone2Controller,
      _cityController,
      _emailController,
      _addressController,
      _notesController,
      _driverCodeController,
      _licenseNoController,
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
    _codeController.dispose();
    _nameController.dispose();
    _phoneController.dispose();
    _phone2Controller.dispose();
    _warningDebounce?.cancel();
    _cityController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _notesController.dispose();
    _driverCodeController.dispose();
    _licenseNoController.dispose();
    for (final node in _focus.values) {
      node.dispose();
    }
    super.dispose();
  }

  String? _optional(TextEditingController controller) {
    final value = controller.text.trim();
    return value.isEmpty ? null : value;
  }

  void _markDirty() {
    _dirty = true;
    _warningDebounce?.cancel();
    _warningDebounce = Timer(const Duration(milliseconds: 250), () {
      if (mounted) setState(() {});
    });
    if (_submitted && mounted) {
      setState(() => _errors = const PartyFormValidator().validate(_value()));
    }
  }

  String? _error(PartyFormFieldId id) {
    final error = _errors[id];
    if (error == null) return null;
    return PartyCreateStrings.of(context).validation(error, id);
  }

  Future<void> _reveal(PartyFormFieldId id) async {
    if (id == PartyFormFieldId.code) setState(() => _editingNumber = true);
    if ([
      PartyFormFieldId.phone2,
      PartyFormFieldId.city,
      PartyFormFieldId.email,
      PartyFormFieldId.address,
      PartyFormFieldId.active,
    ].contains(id)) {
      setState(() => _optionalOpen = true);
    }
    if ([
      PartyFormFieldId.driverCode,
      PartyFormFieldId.license,
      PartyFormFieldId.expiry,
    ].contains(id)) {
      setState(() => _driverOpen = true);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final target = _fieldKeys[id]?.currentContext;
      if (target == null || !mounted) return;
      await Scrollable.ensureVisible(
        target,
        alignment: .15,
        duration: const Duration(milliseconds: 220),
      );
      if (mounted &&
          ![
            PartyFormFieldId.roles,
            PartyFormFieldId.kind,
            PartyFormFieldId.expiry,
          ].contains(id)) {
        _focus[id]?.requestFocus();
      }
    });
  }

  Future<void> cancel() async {
    final saving =
        context.read<PartiesBloc>().state.saveStatus == PartySaveStatus.saving;
    if (_submitting || saving) return;
    if (_dirty && !PartyFormPolicy.sameEditableData(_initialDraft, _value())) {
      final strings = PartyCreateStrings.of(context);
      final result = await AppDialogs.unsavedChanges(
        context,
        title: widget.party == null
            ? strings.discardTitle
            : strings.discardEditTitle,
        message: widget.party == null
            ? strings.discardMessage
            : strings.discardEditMessage,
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

  PartyEntity _value() {
    final current = widget.party;
    return PartyEntity(
      id: current?.id ?? 0,
      tenantId: current?.tenantId ?? widget.tenantId,
      partyCode: _apiCode,
      displayNumber:
          widget.party != null &&
              widget.party!.displayNumber == null &&
              _codeController.text.trim().isEmpty
          ? null
          : _codeController.text.trim(),
      roles: _roles.toList(growable: false),
      driverCode: _optional(_driverCodeController),
      licenseNo: _optional(_licenseNoController),
      licenseExpiry: _licenseExpiry,
      partyKind: _partyKind,
      name: _nameController.text.trim(),
      nationalId: current?.nationalId,
      phone: _optional(_phoneController),
      phone2: _optional(_phone2Controller),
      email: _optional(_emailController),
      address: _optional(_addressController),
      city: _optional(_cityController),
      country: current?.country,
      notes: _optional(_notesController),
      isActive: _isActive,
      syncUuid: _draftUuid,
      partyType: current?.partyType,
      syncStatus: current?.syncStatus ?? 'pending',
      syncAction: current == null ? 'insert' : 'update',
      deletedAt: current?.deletedAt,
      createdAt: current?.createdAt,
      updatedAt: current?.updatedAt,
    );
  }

  void submit() {
    final bloc = context.read<PartiesBloc>();
    if (_submitting || bloc.state.saveStatus == PartySaveStatus.saving) return;
    if (widget.party != null &&
        PartyFormPolicy.sameEditableData(_initialDraft, _value())) {
      _closeSaved();
      return;
    }
    final party = _value();
    setState(() {
      _submitted = true;
      _errors = const PartyFormValidator().validate(party);
    });
    if (_errors.isNotEmpty) {
      _reveal(_errors.keys.first);
      return;
    }
    _submitting = true;
    bloc.add(
      widget.party == null ? CreatePartyEvent(party) : UpdatePartyEvent(party),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = PartyCreateStrings.of(context);
    return BlocListener<PartiesBloc, PartiesState>(
      listenWhen: (previous, current) =>
          previous.saveStatus != current.saveStatus,
      listener: (context, state) {
        if (state.saveStatus == PartySaveStatus.failure ||
            state.saveStatus == PartySaveStatus.idle) {
          _submitting = false;
          final error = state.saveError.toString();
          if (error.contains('duplicate_driver_code') ||
              error.contains('duplicate_license')) {
            final id = error.contains('duplicate_license')
                ? PartyFormFieldId.license
                : PartyFormFieldId.driverCode;
            setState(
              () => _errors[id] = error.contains('duplicate_license')
                  ? 'duplicate_license'
                  : 'duplicate_driver_code',
            );
            _reveal(id);
          }
        }
        if (state.saveStatus != PartySaveStatus.success || !_submitting) return;
        final preferences = widget.preferences;
        if (preferences != null) {
          unawaited(
            preferences
                .recordSaved(
                  'party.additional',
                  hasOptionalValues: PartyFormPolicy.hasAdditional(
                    state.selectedParty ?? _value(),
                  ),
                )
                .catchError((Object _) {}),
          );
        }
        _closeSaved();
      },
      child: BlocBuilder<PartiesBloc, PartiesState>(
        buildWhen: (previous, current) =>
            previous.saveStatus != current.saveStatus ||
            previous.saveError != current.saveError ||
            previous.parties != current.parties,
        builder: (context, state) {
          final saving = state.saveStatus == PartySaveStatus.saving;
          final compact = ResponsiveHelper.of(context).isCompact;
          final driverRoleBlocked =
              state.saveError is StateError &&
              (state.saveError as StateError).message.toString().contains(
                'End active vehicle assignments and trips',
              );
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
                  if (state.saveStatus == PartySaveStatus.failure) ...[
                    if (driverRoleBlocked)
                      ActionableFeedback(
                        title:
                            '${widget.party?.name ?? _nameController.text}: ${strings.driverInformation}',
                        explanation: strings.saveErrorMessage(state.saveError),
                        actionLabel: strings.t(
                          'Keep the driver role',
                          'نگهداشتن نقش راننده',
                          'د موټرچلوونکي دنده ساتل',
                        ),
                        onAction: () {
                          setState(() {
                            _roles.add(PartyRole.driver);
                            _markDirty();
                          });
                          context.read<PartiesBloc>().add(
                            const ResetPartySaveEvent(),
                          );
                          _reveal(PartyFormFieldId.roles);
                        },
                      )
                    else
                      AppValidationSummary(
                        title: strings.saveFailed,
                        errors: [strings.saveErrorMessage(state.saveError)],
                      ),
                    SizedBox(height: compact ? AppSpacing.xs : AppSpacing.md),
                  ],
                  if (widget.party is PartyModel &&
                      (widget.party as PartyModel).unsupportedRoles.isNotEmpty)
                    AppValidationSummary(
                      title: strings.legacyRoleWarning,
                      errors: (widget.party as PartyModel).unsupportedRoles,
                    ),
                  if (widget.party?.roles.any((r) => !r.isOfficial) == true)
                    Text(strings.legacyRoleWarning),
                  PartyInformationWarnings(
                    onCorrect: (type) => _reveal(
                      type == PartyIssueType.number
                          ? PartyFormFieldId.code
                          : PartyFormFieldId.phone,
                    ),
                    excludeUuid: _draftUuid,
                    issues: PartyInformationIssues.forDraft(
                      _value(),
                      state.parties,
                    ),
                    onView: (party) => AppBottomSheet.show<void>(
                      context,
                      title: party.name,
                      body: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${strings.code}: ${PartyFormPolicy.readableNumber(party)}',
                          ),
                          Text(party.phone ?? party.phone2 ?? ''),
                          Text(party.city ?? ''),
                        ],
                      ),
                    ),
                  ),
                  AppFormSummary(
                    inline: true,
                    label: strings.code,
                    value: _codeController.text,
                    editLabel: strings.t('Change', 'تغییر', 'بدلول'),
                    onEdit: saving
                        ? null
                        : () => _reveal(PartyFormFieldId.code),
                  ),
                  Offstage(
                    offstage:
                        !_editingNumber &&
                        _error(PartyFormFieldId.code) == null,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: _input(
                        PartyFormFieldId.code,
                        _codeController,
                        strings.code,
                        saving,
                        required:
                            widget.party == null ||
                            widget.party?.displayNumber != null,
                        maxLength: 50,
                      ),
                    ),
                  ),
                  Semantics(
                    label: strings.kind,
                    child: AppSegmentedControl<String>(
                      key: _fieldKeys[PartyFormFieldId.kind],
                      selected: {_partyKind},
                      enabled: !saving,
                      items: [
                        for (final kind in const [
                          'individual',
                          'company',
                          'organization',
                        ])
                          AppSelectItem(
                            value: kind,
                            label: strings.partyKind(kind),
                          ),
                      ],
                      onSelectionChanged: (values) => setState(() {
                        _partyKind = values.single;
                        _markDirty();
                      }),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  AppResponsiveFormLayout(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [
                      _input(
                        PartyFormFieldId.name,
                        _nameController,
                        strings.name,
                        saving,
                        required: true,
                        maxLength: 200,
                        autofocus: !widget.focusPhone,
                      ),
                      _input(
                        PartyFormFieldId.phone,
                        _phoneController,
                        strings.phone,
                        saving,
                        phone: true,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  _roleSelector(strings, saving, compact),
                  const SizedBox(height: AppSpacing.sm),
                  ProgressiveSection(
                    title: strings.t(
                      'Add address and other details',
                      'افزودن آدرس و مشخصات دیگر',
                      'پته او نور معلومات زیاتول',
                    ),
                    summary: strings.t(
                      'City, address, second phone, email and notes',
                      'شهر، آدرس، شماره تماس دوم، ایمیل و یادداشت',
                      'ښار، پته، دوهم تلیفون، برېښنالیک او یادښتونه',
                    ),
                    expanded:
                        _optionalOpen ||
                        _errors.keys.any(
                          (id) => [
                            PartyFormFieldId.phone2,
                            PartyFormFieldId.city,
                            PartyFormFieldId.address,
                            PartyFormFieldId.email,
                            PartyFormFieldId.active,
                          ].contains(id),
                        ),
                    onChanged: (value) => setState(() => _optionalOpen = value),
                    child: AppResponsiveFormLayout(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: [
                        _input(
                          PartyFormFieldId.city,
                          _cityController,
                          strings.city,
                          saving,
                          maxLength: 100,
                        ),
                        _input(
                          PartyFormFieldId.phone2,
                          _phone2Controller,
                          strings.phone2,
                          saving,
                          phone: true,
                        ),
                        _input(
                          PartyFormFieldId.address,
                          _addressController,
                          strings.address,
                          saving,
                          maxLength: 500,
                        ),
                        _input(
                          PartyFormFieldId.email,
                          _emailController,
                          strings.email,
                          saving,
                          maxLength: 150,
                        ),
                        AppFormItem(
                          span: 2,
                          child: AppMultilineField(
                            labelAbove: true,
                            controller: _notesController,
                            enabled: !saving,
                            label: strings.notes,
                            minLines: 2,
                            maxLines: 4,
                          ),
                        ),
                        AppFormItem(
                          span: 2,
                          child: Focus(
                            key: _fieldKeys[PartyFormFieldId.active],
                            focusNode: _focus[PartyFormFieldId.active],
                            child: AppSwitch(
                              value: _isActive,
                              label: strings.active,
                              enabled: !saving,
                              onChanged: (value) => setState(() {
                                _isActive = value;
                                _markDirty();
                              }),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (_roles.contains(PartyRole.driver)) ...[
                    ProgressiveSection(
                      title: strings.driverInformation,
                      expanded:
                          _driverOpen ||
                          _errors.keys.any(
                            (id) => [
                              PartyFormFieldId.driverCode,
                              PartyFormFieldId.license,
                              PartyFormFieldId.expiry,
                            ].contains(id),
                          ),
                      onChanged: (value) => setState(() => _driverOpen = value),
                      child: Column(
                        children: [
                          AppResponsiveFormLayout(
                            compactColumns: 1,
                            spacing: compact ? AppSpacing.xs : AppSpacing.md,
                            runSpacing: compact ? AppSpacing.xs : AppSpacing.md,
                            children: [
                              AppTextField(
                                key: _fieldKeys[PartyFormFieldId.driverCode],
                                focusNode: _focus[PartyFormFieldId.driverCode],
                                errorText: _error(PartyFormFieldId.driverCode),
                                enabled: !saving,
                                controller: _driverCodeController,
                                labelAbove: true,
                                label: strings.driverCode,
                              ),
                              AppTextField(
                                key: _fieldKeys[PartyFormFieldId.license],
                                focusNode: _focus[PartyFormFieldId.license],
                                errorText: _error(PartyFormFieldId.license),
                                enabled: !saving,
                                controller: _licenseNoController,
                                labelAbove: true,
                                label: strings.licenseNo,
                                helperText: strings.licenseExample,
                              ),
                              AppFormItem(
                                span: 2,
                                child: AppDatePicker(
                                  labelAbove: true,
                                  key: _fieldKeys[PartyFormFieldId.expiry],
                                  label: strings.licenseExpiry,
                                  errorText: _error(PartyFormFieldId.expiry),
                                  calendarType: CalendarType.shamsiAfg,
                                  value: _licenseExpiry,
                                  enabled: !saving,
                                  onChanged: (value) => setState(() {
                                    _licenseExpiry = value;
                                    _markDirty();
                                  }),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: compact ? AppSpacing.xxs : AppSpacing.sm),
                  ],
                  if (widget.showActions) ...[
                    const SizedBox(height: AppSpacing.sm),
                    _PartyFormActions(
                      editing: widget.party != null,
                      onCancel: cancel,
                      onSave: submit,
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _input(
    PartyFormFieldId id,
    TextEditingController controller,
    String label,
    bool saving, {
    bool required = false,
    bool phone = false,
    int? maxLength,
    bool autofocus = false,
  }) => AppTextField(
    key: _fieldKeys[id],
    focusNode: _focus[id],
    errorText: _error(id),
    labelAbove: true,
    label: label,
    controller: controller,
    enabled: !saving,
    required: required,
    maxLength: maxLength,
    showCounter: false,
    autofocus: autofocus,
    textDirection: phone || id == PartyFormFieldId.code
        ? TextDirection.ltr
        : null,
    keyboardType: phone
        ? TextInputType.phone
        : id == PartyFormFieldId.code
        ? TextInputType.number
        : id == PartyFormFieldId.email
        ? TextInputType.emailAddress
        : null,
    inputFormatters: id == PartyFormFieldId.code
        ? [
            TextInputFormatter.withFunction((oldValue, newValue) {
              final digits = PartyContact.digits(newValue.text);
              if (RegExp(r'[^0-9]').hasMatch(digits)) return oldValue;
              return digits == newValue.text
                  ? newValue
                  : newValue.copyWith(
                      text: digits,
                      composing: TextRange.empty,
                    );
            }),
          ]
        : null,
    textInputAction: TextInputAction.next,
  );

  Widget _roleSelector(PartyCreateStrings strings, bool saving, bool compact) {
    return AppFormSummary(
      key: _fieldKeys[PartyFormFieldId.roles],
      label: strings.t('Roles', 'نقش طرف', 'د اړخ رولونه'),
      value: _roles.isEmpty
          ? strings.selectRoles
          : _roles.map((role) => strings.partyType(role.value)).join('، '),
      errorText: _error(PartyFormFieldId.roles),
      editLabel: strings.t('Change', 'تغییر', 'بدلول'),
      onEdit: saving
          ? null
          : () async {
              FocusScope.of(context).unfocus();
              final draft = {..._roles};
              final result = await AppBottomSheet.present<Set<PartyRole>>(
                context,
                builder: (sheetContext) => StatefulBuilder(
                  builder: (context, sheetSetState) => AppBottomSheet(
                    title: strings.selectRoles,
                    expand: false,
                    bodyPadding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xs,
                    ),
                    body: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (final role in PartyRole.officialValues)
                          CheckboxListTile(
                            dense: true,
                            title: Text(strings.partyType(role.value)),
                            value: draft.contains(role),
                            controlAffinity: ListTileControlAffinity.trailing,
                            onChanged: (value) => sheetSetState(() {
                              if (value == true) {
                                draft.add(role);
                              } else {
                                draft.remove(role);
                              }
                            }),
                          ),
                      ],
                    ),
                    actions: AppFormActionBar(
                      compact: true,
                      cancelLabel: strings.cancel,
                      saveLabel: strings.t(
                        'Apply roles',
                        'تأیید نقش‌ها',
                        'رولونه تاییدول',
                      ),
                      onCancel: () => Navigator.pop(sheetContext),
                      onSave: draft.isEmpty
                          ? null
                          : () => Navigator.pop(sheetContext, draft),
                    ),
                  ),
                ),
              );
              if (!mounted || result == null) return;
              setState(() {
                _roles = result;
                if (_roles.contains(PartyRole.driver) &&
                    _driverCodeController.text.isEmpty) {
                  _driverCodeController.text = const DriverCodeGenerator()
                      .generate(uuid: _draftUuid);
                }
                _markDirty();
              });
            },
    );
  }

  void _closeSaved() {
    if (!mounted || !Navigator.of(context).canPop()) return;
    setState(() => _allowPop = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.of(context).pop(true);
    });
  }
}

class _PartyFormActions extends StatelessWidget {
  const _PartyFormActions({
    required this.editing,
    required this.onCancel,
    required this.onSave,
  });

  final bool editing;
  final VoidCallback onCancel;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final strings = PartyCreateStrings.of(context);
    return BlocBuilder<PartiesBloc, PartiesState>(
      buildWhen: (previous, current) =>
          previous.saveStatus != current.saveStatus,
      builder: (context, state) {
        final saving = state.saveStatus == PartySaveStatus.saving;
        return AppFormActionBar(
          compact: true,
          cancelLabel: strings.cancel,
          saveLabel: editing ? strings.update : strings.save,
          onCancel: saving ? null : onCancel,
          onSave: saving ? null : onSave,
          state: saving ? AppFormSaveState.saving : AppFormSaveState.idle,
        );
      },
    );
  }
}

class PartyCreateStrings {
  const PartyCreateStrings(this.languageCode);

  factory PartyCreateStrings.of(BuildContext context) =>
      PartyCreateStrings(Localizations.localeOf(context).languageCode);

  final String languageCode;
  bool get _en => languageCode == 'en';
  bool get _pa => languageCode == 'pa' || languageCode == 'ps';
  String t(String en, String fa, String pa) => _en ? en : (_pa ? pa : fa);

  String get pendingSync =>
      t('Needs synchronization', 'نیازمند همگام‌سازی', 'همغږۍ ته اړتیا لري');
  String operation(String value) => switch (value) {
    'insert' => t('Create', 'ایجاد', 'جوړول'),
    'update' => t('Update', 'ویرایش', 'سمول'),
    'delete' => t('Delete', 'حذف', 'ړنګول'),
    _ => value,
  };
  String get selectRoles =>
      t('Select roles', 'انتخاب نقش‌ها', 'رولونه غوره کړئ');
  String get legacyRoleWarning => t(
    'Legacy roles are retained locally; they cannot be submitted as new roles.',
    'نقش‌های قدیمی محلی حفظ می‌شوند؛ ثبت جدید آن‌ها مجاز نیست.',
    'زاړه رولونه ساتل کېږي؛ نوی ثبت یې اجازه نه لري.',
  );
  String get licenseExample => t(
    'Example only: HRT-DL-1403-0001',
    'نمونه راهنما: HRT-DL-1403-0001',
    'یوازې بېلګه: HRT-DL-1403-0001',
  );
  String validation(String error, PartyFormFieldId id) {
    if (error.startsWith('length:')) {
      return t(
        'Maximum ${error.split(':').last} characters.',
        'حداکثر ${error.split(':').last} کاراکتر.',
        'تر ${error.split(':').last} تورو پورې.',
      );
    }
    return switch (error) {
      'required' =>
        id == PartyFormFieldId.name
            ? t(
                'Enter the party name.',
                'نام طرف حساب را وارد کنید.',
                'د اړخ نوم ولیکئ.',
              )
            : t(
                'Enter the party code.',
                'کد طرف حساب را وارد کنید.',
                'د اړخ کوډ ولیکئ.',
              ),
      'roles' => t(
        'Select at least one role.',
        'حداقل یک نقش انتخاب کنید.',
        'لږ تر لږه یو رول غوره کړئ.',
      ),
      'phone' => t(
        'Invalid phone number.',
        'شماره تلفن درست نیست.',
        'د تلیفون شمېره سمه نه ده.',
      ),
      'email' => invalidEmail,
      'duplicate_driver_code' => t(
        'Driver code already exists.',
        'کد راننده تکراری است؛ کد دیگری انتخاب کنید.',
        'د موټرچلوونکي کوډ تکراري دی.',
      ),
      'duplicate_license' => t(
        'This licence belongs to another driver.',
        'این شماره جواز قبلاً برای راننده دیگری ثبت شده است.',
        'دا جواز بل موټرچلوونکي ته ثبت شوی دی.',
      ),
      _ => t(
        'Check this value.',
        'این مقدار را بررسی کنید.',
        'دا ارزښت وګورئ.',
      ),
    };
  }

  String get editParty => t('Edit party', 'ویرایش طرف حساب', 'اړخ سمول');
  String get editFormDescription => t(
    'Update the party details; changes are saved locally and synchronized later.',
    'اطلاعات طرف حساب را ویرایش کنید؛ تغییرات محلی ذخیره و بعداً همگام می‌شوند.',
    'د اړخ معلومات سم کړئ؛ بدلونونه په سیمه‌ییز ډول خوندي او وروسته همغږي کېږي.',
  );
  String get update =>
      t('Save changes', 'ذخیرهٔ تغییرات', 'بدلونونه خوندي کول');
  String get discardEditTitle => t(
    'Discard party changes?',
    'تغییرات طرف حساب کنار گذاشته شود؟',
    'د اړخ بدلونونه پرېښودل شي؟',
  );
  String get discardEditMessage => t(
    'Your unsaved changes will be lost.',
    'تغییرات ذخیره‌نشده از بین می‌روند.',
    'ستاسو ناخوندي بدلونونه به له منځه ولاړ شي.',
  );
  String get updatedMessage => t(
    'Party changes saved locally.',
    'تغییرات طرف حساب به‌صورت محلی ذخیره شد.',
    'د اړخ بدلونونه په سیمه‌ییز ډول خوندي شول.',
  );

  String get addParty => t('Add party', 'افزودن طرف حساب', 'اړخ زیاتول');
  String get formDescription => t(
    'Create a party now; it will synchronize when a connection is available.',
    'طرف حساب را اکنون ایجاد کنید؛ هنگام دسترسی به اینترنت همگام می‌شود.',
    'اړخ اوس جوړ کړئ؛ د انټرنېټ په شتون کې به همغږی شي.',
  );
  String get basicInformation =>
      t('Basic information', 'اطلاعات اصلی', 'بنسټیز معلومات');
  String get contactInformation =>
      t('Contact information', 'اطلاعات تماس', 'د اړیکې معلومات');
  String get requiredHint => t(
    'Fields marked with * are required.',
    'فیلدهای ستاره‌دار الزامی اند.',
    'ستوري لرونکي ځایونه اړین دي.',
  );
  String get name => t('Name', 'نام', 'نوم');
  String get code => t('Party number', 'شماره طرف', 'د اړخ شمېره');
  String get type => t('Type', 'نوع', 'ډول');
  String get kind => t('Person or company', 'شخص یا شرکت', 'شخص یا شرکت');
  String get localNumberHint => t(
    'Local number on this device; editable, duplicates allowed.',
    'شماره محلی این دستگاه؛ قابل ویرایش و تکرار.',
    'د دې وسیلې محلي شمېره؛ سمون او تکرار شونی دی.',
  );
  String get copyNumber => t('Copy number', 'کپی شماره', 'شمېره کاپي کول');
  String get phone2 => t('Second phone', 'شماره دوم', 'دوهم تلیفون');
  String get duplicateNumber =>
      t('Repeated party number', 'شماره طرف تکراری', 'تکراري د اړخ شمېره');
  String get duplicatePhone =>
      t('Shared phone number', 'شماره تماس مشترک', 'ګډه تلیفون شمېره');
  String get duplicateAllowed => t(
    'Review these records. You can still save; records stay separate.',
    'این اشخاص را بررسی کنید. ثبت مجاز است و رکوردها مستقل می‌مانند.',
    'دا اړخونه وګورئ. ثبت شونی دی؛ ریکارډونه جلا پاتې کېږي.',
  );
  String get phone => t('Phone', 'تلفن', 'تلیفون');
  String get email => t('Email', 'ایمیل', 'برېښنالیک');
  String get city => t('City', 'شهر', 'ښار');
  String get address => t('Address', 'آدرس', 'پته');
  String get notes => t('Notes', 'یادداشت‌ها', 'یادښتونه');
  String get active => t('Active', 'فعال', 'فعال');
  String get activeDescription => t(
    'Inactive parties remain in history but are not used for new work.',
    'طرف‌های غیرفعال در سوابق می‌مانند اما برای کار جدید استفاده نمی‌شوند.',
    'غیرفعال اړخونه په تاریخچه کې پاتې کېږي، خو په نوي کار کې نه کارول کېږي.',
  );
  String get driverInformation =>
      t('Driver information', 'اطلاعات راننده', 'د موټرچلوونکي معلومات');
  String get driverInformationHint => t(
    'Driver details are saved with the party.',
    'اطلاعات راننده همراه با طرف حساب ذخیره می‌شود.',
    'د موټرچلوونکي معلومات له اړخ سره خوندي کېږي.',
  );
  String get driverCode => t('Driver code', 'کد راننده', 'د موټرچلوونکي کوډ');
  String get licenseNo => t('License number', 'شماره جواز', 'د جواز شمېره');
  String get licenseExpiry => t('License expiry', 'انقضای جواز', 'د جواز پای');
  String get save => t('Save', 'ذخیره', 'خوندي کول');
  String get cancel => t('Cancel', 'لغو', 'لغوه');
  String get discardTitle => t(
    'Discard new party?',
    'طرف حساب جدید کنار گذاشته شود؟',
    'نوی اړخ پرېښودل شي؟',
  );
  String get discardMessage => t(
    'The information you entered will be lost.',
    'اطلاعات واردشده از بین می‌رود.',
    'ستاسو لیکل شوي معلومات به له منځه ولاړ شي.',
  );
  String get continueEditing =>
      t('Continue editing', 'ادامه ویرایش', 'سمون ته دوام ورکړئ');
  String get discard => t('Discard', 'کنار گذاشتن', 'پرېښودل');
  String get saving =>
      t('Saving locally…', 'در حال ذخیره محلی…', 'په سیمه‌ییز ډول خوندي کېږي…');
  String get saveFailed =>
      t('Could not save party', 'طرف حساب ذخیره نشد', 'اړخ خوندي نه شو');
  String saveErrorMessage(Object? error) {
    final message = error.toString();
    if (message.contains('End active vehicle assignments and trips') ||
        message.contains('End active assignments and trips')) {
      return t(
        'End active vehicle assignments and trips before removing the driver role.',
        'پیش از حذف نقش راننده، تخصیص‌های فعال وسایط و سفرها را پایان دهید.',
        'د موټرچلوونکي رول له لرې کولو مخکې د وسایطو فعالې ګمارنې او سفرونه پای ته ورسوئ.',
      );
    }
    if (message.contains('referenced by accounting')) {
      return t(
        'This party is referenced by accounting and must be retained.',
        'این طرف در حسابداری استفاده شده و باید حفظ شود.',
        'دا اړخ په حسابدارۍ کې کارول شوی او باید وساتل شي.',
      );
    }
    if (message.contains('Transfer owned vehicles')) {
      return t(
        'Transfer owned vehicles before deleting this party.',
        'پیش از حذف این طرف، مالکیت وسایط را انتقال دهید.',
        'د دې اړخ له ړنګولو مخکې د وسایطو مالکیت انتقال کړئ.',
      );
    }
    return saveFailedMessage;
  }

  String get saveFailedMessage => t(
    'Check the information and try again.',
    'اطلاعات را بررسی کرده و دوباره تلاش کنید.',
    'معلومات وګورئ او بیا هڅه وکړئ.',
  );
  String get createdMessage => t(
    'Party saved locally.',
    'طرف حساب به‌صورت محلی ذخیره شد.',
    'اړخ په سیمه‌ییز ډول خوندي شو.',
  );
  String get requiredField =>
      t('This field is required.', 'این فیلد الزامی است.', 'دا ځای اړین دی.');
  String get invalidEmail => t(
    'Enter a valid email address.',
    'یک ایمیل معتبر وارد کنید.',
    'سم برېښنالیک ولیکئ.',
  );
  String get noTenant => t(
    'No active organization is available.',
    'هیچ سازمان فعالی در دسترس نیست.',
    'هیڅ فعال سازمان نشته.',
  );

  String partyType(String value) => switch (value) {
    'merchant' => t('Merchant', 'تاجر', 'سوداګر'),
    'contractor' => t('Contractor', 'پیمانکار', 'قراردادي'),
    'customer' => t('Customer', 'مشتری', 'پېرودونکی'),
    'supplier' => t('Supplier', 'تأمین‌کننده', 'عرضه کوونکی'),
    'agent' => t('Agent', 'نماینده', 'استازی'),
    'driver' => t('Driver', 'راننده', 'چلوونکی'),
    'employee' => t('Employee', 'کارمند', 'کارکوونکی'),
    'vehicle_owner' => t('Vehicle owner', 'مالک وسیله', 'د موټر مالک'),
    'p_role' => t('Party role', 'نقش طرف', 'د اړخ رول'),
    _ => t('Other', 'سایر', 'نور'),
  };

  String partyKind(String value) => switch (value) {
    'company' => t('Company', 'شرکت', 'شرکت'),
    'organization' => t('Organization', 'سازمان', 'سازمان'),
    _ => t('Individual', 'شخص', 'شخص'),
  };
}
