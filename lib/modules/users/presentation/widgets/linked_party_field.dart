import 'package:flutter/material.dart';
import 'package:transit/core/database/app_database.dart';

/// Selection never creates a Party. Unresolved text and unacknowledged local
/// identities are rejected before the User flow reaches the remote datasource.
class LinkedPartyField extends StatefulWidget {
  const LinkedPartyField({
    super.key,
    required this.parties,
    required this.value,
    required this.onChanged,
    this.loadError = false,
  });
  final List<Party> parties;
  final String? value;
  final ValueChanged<String?> onChanged;
  final bool loadError;
  @override
  State<LinkedPartyField> createState() => _LinkedPartyFieldState();
}

class _LinkedPartyFieldState extends State<LinkedPartyField> {
  final _controller = TextEditingController();
  final _focus = FocusNode();
  Party? get selected =>
      widget.parties.where((p) => p.syncUuid == widget.value).firstOrNull;
  String label(Party p) => '${p.name} (${p.partyCode})';
  String message(String en, String fa, String ps) =>
      switch (Localizations.localeOf(context).languageCode) {
        'en' => en,
        'ps' || 'pa' => ps,
        _ => fa,
      };
  @override
  void initState() {
    super.initState();
    _restore();
  }

  void _restore() {
    _controller.text = selected == null ? widget.value ?? '' : label(selected!);
  }

  @override
  void didUpdateWidget(covariant LinkedPartyField old) {
    super.didUpdateWidget(old);
    if (old.value != widget.value ||
        (selected != null && _controller.text == widget.value))
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _restore();
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RawAutocomplete<Party>(
    textEditingController: _controller,
    focusNode: _focus,
    displayStringForOption: label,
    optionsBuilder: (text) => widget.parties.where(
      (p) =>
          p.isActive &&
          p.deletedAt == null &&
          ('${p.name} ${p.partyCode} ${p.phone ?? ''}').toLowerCase().contains(
            text.text.toLowerCase(),
          ),
    ),
    onSelected: (p) {
      widget.onChanged(p.syncUuid);
    },
    fieldViewBuilder: (context, controller, focus, submit) => TextFormField(
      key: const ValueKey('user-linked-party'),
      controller: controller,
      focusNode: focus,
      decoration: InputDecoration(
        labelText: message('Linked person / company', 'شخص / شرکت مرتبط', 'اړوند شخص / شرکت'),
        suffixIcon: IconButton(
          tooltip: message('Remove selection', 'حذف انتخاب', 'ټاکنه لرې کړئ'),
          onPressed: () {
            controller.clear();
            widget.onChanged(null);
          },
          icon: const Icon(Icons.clear),
        ),
      ),
      validator: (_) {
        if (controller.text.trim().isEmpty && widget.value == null) return null;
        final party = selected;
        if (widget.loadError ||
            party == null ||
            controller.text != label(party) ||
            !party.isActive ||
            party.deletedAt != null) {
          return message(
            'Select an existing active Party or clear this field.',
            'یک شخص / شرکت فعال را انتخاب کنید یا فیلد را پاک کنید.',
            'یو فعال شخص / شرکت وټاکئ یا دا برخه پاکه کړئ.',
          );
        }
        if (party.serverVersion <= 0 || party.syncAction == 'insert') {
          return message(
            'Synchronize this Party before linking a User.',
            'ابتدا شخص / شرکت را با سرور همگام کنید.',
            'لومړی شخص / شرکت له سرور سره همغږی کړئ.',
          );
        }
        return null;
      },
    ),
    optionsViewBuilder: (context, choose, options) => Align(
      alignment: AlignmentDirectional.topStart,
      child: Material(
        elevation: 4,
        child: SizedBox(
          width: 340,
          height: 220,
          child: ListView(
            children: [
              for (final p in options)
                ListTile(
                  title: Text(label(p)),
                  subtitle: p.serverVersion <= 0
                      ? Text(
                          message(
                            'Pending synchronization',
                            'در انتظار همگام‌سازی',
                            'د همغږۍ په تمه',
                          ),
                        )
                      : null,
                  onTap: () => choose(p),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}
