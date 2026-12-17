import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'app_lock_cubit.dart';

String _t(BuildContext c, String fa, String ps) =>
    Localizations.maybeLocaleOf(c)?.languageCode == 'ps' ? ps : fa;

Future<String?> _secret(BuildContext context, String title) => showDialog<String>(
  context: context, builder: (_) => _SecretDialog(title: title));
class _SecretDialog extends StatefulWidget {
  const _SecretDialog({required this.title});
  final String title;
  @override
  State<_SecretDialog> createState() => _SecretDialogState();
}
class _SecretDialogState extends State<_SecretDialog> {
  final controller = TextEditingController();
  @override
  void dispose() { controller.clear(); controller.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.title),
    content: TextField(controller: controller, autofocus: true, obscureText: true,
      autocorrect: false, enableSuggestions: false, maxLength: 6,
      keyboardType: TextInputType.number, inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      onSubmitted: (v) => Navigator.pop(context, v)),
    actions: [
      TextButton(onPressed: () => Navigator.pop(context), child: Text(_t(context,'لغو','لغوه'))),
      FilledButton(onPressed: () => Navigator.pop(context, controller.text), child: Text(_t(context,'تأیید','تایید'))),
    ]);
}
void _error(BuildContext context) {
  if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(
    content: Text(_t(context,'عملیات امنیتی موفق نشد. دوباره تلاش کنید.','امنیتي عملیات ناکام شول. بیا هڅه وکړئ.'))));
}
Future<void> _setPin(BuildContext context, AppLockCubit lock) async {
  final pin = await _secret(context, _t(context,'رمز شش رقمی جدید','نوی شپږ عددي رمز'));
  if (pin == null || !context.mounted) return;
  final confirm = await _secret(context, _t(context,'تکرار رمز','رمز بیا ولیکئ'));
  if (confirm == null) return;
  try { await lock.setPin(pin, confirm); } catch (_) { _error(context); }
}

/// Host must perform fresh server verification of the exact account scope.
/// No local password bypass, no data deletion, no fake recovery.
typedef VerifyAccount = Future<bool> Function(BuildContext context, String scope);

/// Install above the entire authenticated Navigator (MaterialApp.builder).
/// Scope is the stable tenant UUID + user UUID, never a display name.
class AppLockGate extends StatefulWidget {
  const AppLockGate({super.key, required this.lock, required this.scope,
    required this.child, this.verifyAccount});
  final AppLockCubit lock;
  final String scope;
  final Widget child;
  final VerifyAccount? verifyAccount;
  @override
  State<AppLockGate> createState() => _AppLockGateState();
}
class _AppLockGateState extends State<AppLockGate> with WidgetsBindingObserver {
  static const channel = MethodChannel('com.transit.simple/app_lock');
  bool _background = false;
  bool? _secure;
  bool _nativeError = false;
  int _revision = 0;
  @override
  void initState() {
    super.initState(); WidgetsBinding.instance.addObserver(this);
    unawaited(widget.lock.bind(widget.scope));
  }
  @override
  void didUpdateWidget(covariant AppLockGate oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.scope != widget.scope || oldWidget.lock != widget.lock) {
      unawaited(widget.lock.bind(widget.scope));
    }
  }
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      widget.lock.foreground();
      if (mounted) setState(() => _background = false);
    } else if (state == AppLifecycleState.inactive || state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      if (!_background) widget.lock.background();
      if (mounted) setState(() => _background = true);
    }
  }
  void _capture(bool secure) {
    if (_secure == secure) return;
    _secure = secure;
    final revision = ++_revision;
    unawaited(channel.invokeMethod<void>('secure', secure).then<void>((_) {
      if (mounted && revision == _revision && _nativeError) setState(() => _nativeError = false);
    }).catchError((Object _) {
      if (mounted && revision == _revision) setState(() => _nativeError = true);
    }));
  }
  @override
  void dispose() { WidgetsBinding.instance.removeObserver(this); super.dispose(); }
  @override
  Widget build(BuildContext context) => BlocBuilder<AppLockCubit, AppLockState>(
    bloc: widget.lock, builder: (context, state) {
      final blocked = !state.ready || state.locked || state.error;
      _capture(blocked || _background || (state.enabled && !state.allowCapture));
      final covered = blocked || _background || _nativeError;
      return Stack(fit: StackFit.expand, children: [
        ExcludeSemantics(excluding: covered, child: IgnorePointer(ignoring: covered,
          child: Offstage(offstage: covered, child: widget.child))),
        if (covered) Positioned.fill(child: Material(
          color: Theme.of(context).colorScheme.surface,
          child: _nativeError ? Center(child: TextButton(
            onPressed: () { setState(() { _secure = null; }); },
            child: Text(_t(context,'محافظت صفحه در دسترس نیست؛ تلاش دوباره','د پردې ساتنه نشته؛ بیا هڅه'))))
          : _background || !state.ready ? const Center(child: CircularProgressIndicator())
          : Navigator(key: ValueKey(widget.scope), onGenerateRoute: (_) => MaterialPageRoute<void>(
            builder: (_) => PopScope(canPop: false, child: _Unlock(
              lock: widget.lock, scope: widget.scope, verifyAccount: widget.verifyAccount)))),
        )),
      ]);
    });
}
class _Unlock extends StatefulWidget {
  const _Unlock({required this.lock, required this.scope, this.verifyAccount});
  final AppLockCubit lock;
  final String scope;
  final VerifyAccount? verifyAccount;
  @override
  State<_Unlock> createState() => _UnlockState();
}
class _UnlockState extends State<_Unlock> {
  final pin = TextEditingController();
  Timer? timer;
  @override
  void initState() { super.initState(); timer = Timer.periodic(const Duration(seconds: 1), (_) {
    if (mounted) setState(() {});
  }); }
  @override
  void dispose() { timer?.cancel(); pin.clear(); pin.dispose(); super.dispose(); }
  Future<void> recover() async {
    final lock = widget.lock;
    final scope = widget.scope;
    final verify = widget.verifyAccount;
    try {
      if (lock.state.biometric && await lock.unlockBiometric('Transit Simple', recoveryOnly: true)) {
        if (mounted) await _setPin(context, lock);
        return;
      }
      if (!mounted || verify == null || !await verify(context, scope) || !mounted) return;
      lock.acceptReauthentication(scope);
      await _setPin(context, lock);
    } catch (_) { if (mounted) _error(context); }
  }
  @override
  Widget build(BuildContext context) {
    final state = widget.lock.state;
    final blocked = state.blockedUntil?.isAfter(DateTime.now()) == true;
    Future<void> unlock() async {
      final value = pin.text; pin.clear();
      if (!await widget.lock.unlockPin(value) && mounted) _error(context);
    }
    return Scaffold(body: SafeArea(child: Center(child: SingleChildScrollView(
      padding: const EdgeInsets.all(24), child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const Icon(Icons.lock_outline, size: 48),
          const SizedBox(height: 12),
          Text(_t(context,'قفل برنامه','د پروګرام قلف'), textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          TextField(controller: pin, obscureText: true, autocorrect: false, enableSuggestions: false,
            enabled: !state.busy && !blocked && !state.error, maxLength: 6,
            keyboardType: TextInputType.number, inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: const InputDecoration(labelText: 'PIN', border: OutlineInputBorder()),
            onSubmitted: (_) { if (!state.busy && !blocked && !state.error) unlock(); }),
          if (blocked) Text(_t(context,'محدودیت موقت؛ بعداً تلاش کنید.','لنډ بند؛ وروسته هڅه وکړئ.')),
          if (state.error) TextButton(onPressed: () => widget.lock.bind(widget.scope),
            child: Text(_t(context,'تلاش دوباره حافظه امن','خوندي حافظه بیا هڅه'))),
          FilledButton(onPressed: state.busy || blocked || state.error ? null : unlock,
            child: Text(_t(context,'بازکردن','پرانیستل'))),
          if (state.biometric) TextButton.icon(icon: const Icon(Icons.fingerprint),
            onPressed: state.busy ? null : () => widget.lock.unlockBiometric('Transit Simple'),
            label: Text(_t(context,'اثر انگشت','د ګوتې نښه'))),
          if (state.biometric || widget.verifyAccount != null)
            TextButton(onPressed: state.busy ? null : recover,
              child: Text(_t(context,'رمز را فراموش کرده‌ام','رمز مې هېر شوی'))),
          if (state.busy) const LinearProgressIndicator(),
        ]),
      ),
    ))));
  }
}
class AppLockSettingsPage extends StatelessWidget {
  const AppLockSettingsPage({super.key, required this.lock,
    this.onDevices, this.onPassword, this.onGoogleAccount});
  final AppLockCubit lock;
  final VoidCallback? onDevices, onPassword, onGoogleAccount;
  @override
  Widget build(BuildContext context) => Directionality(textDirection: TextDirection.rtl,
    child: Scaffold(appBar: AppBar(title: Text(_t(context,'امنیت و قفل برنامه','امنیت او د پروګرام قلف'))),
      body: BlocBuilder<AppLockCubit, AppLockState>(bloc: lock, builder: (context, state) {
        final available = state.ready && !state.busy && !state.locked && !state.error;
        Future<void> configure({bool? biometric, bool? allowCapture, int? timeoutSeconds, bool disable = false}) async {
          try { await lock.configure(biometric: biometric, allowCapture: allowCapture,
            timeoutSeconds: timeoutSeconds, disable: disable); } catch (_) { _error(context); }
        }
        Future<bool> verifyPin() async {
          final pin = await _secret(context, _t(context,'رمز فعلی','اوسنی رمز'));
          if (pin == null) return false;
          final ok = await lock.unlockPin(pin);
          if (!ok) _error(context);
          return ok;
        }
        return ListView(padding: const EdgeInsets.all(12), children: [
          if (onDevices != null || onPassword != null || onGoogleAccount != null)
            Card(child: Column(children: [
              if (onDevices != null) ListTile(leading: const Icon(Icons.devices), title: Text(_t(context,'دستگاه‌ها','وسیلې')), onTap: onDevices),
              if (onPassword != null) ListTile(leading: const Icon(Icons.password), title: Text(_t(context,'تغییر رمز حساب','د حساب رمز بدلول')), onTap: onPassword),
              if (onGoogleAccount != null) ListTile(leading: const Icon(Icons.account_circle_outlined), title: Text(_t(context,'حساب گوگل','ګوګل حساب')), onTap: onGoogleAccount),
            ])),
          Card(child: Column(children: [
            SwitchListTile(title: Text(_t(context,'قفل برنامه','د پروګرام قلف')), value: state.enabled,
              onChanged: !available ? null : (v) async {
                if (v) { await _setPin(context, lock); }
                else if (await verifyPin()) { await configure(disable: true); }
              }),
            SwitchListTile(title: Text(_t(context,'بازکردن با اثر انگشت','د ګوتې نښې سره پرانیستل')),
              value: state.biometric, onChanged: available && state.enabled ? (v) => configure(biometric: v) : null),
            SwitchListTile(title: Text(_t(context,'اجازه گرفتن اسکرین‌شات','د پردې انځور اجازه')),
              value: state.allowCapture, onChanged: available && state.enabled ? (v) => configure(allowCapture: v) : null),
            ListTile(title: Text(_t(context,'زمان قفل خودکار','د اتومات قلف وخت')),
              trailing: DropdownButton<int>(value: state.timeoutSeconds,
                items: [for (final n in [0,30,60,300]) DropdownMenuItem(value: n,
                  child: Text(n == 0 ? _t(context,'فوری','سمدستي') : '$n ${_t(context,'ثانیه','ثانیې')}'))],
                onChanged: available && state.enabled ? (v) { if (v != null) configure(timeoutSeconds: v); } : null)),
            ListTile(leading: const Icon(Icons.pin_outlined), title: Text(_t(context,'تغییر PIN','PIN بدلول')),
              onTap: available && state.enabled ? () async {
                if (await verifyPin() && context.mounted) await _setPin(context, lock);
              } : null),
            ListTile(leading: const Icon(Icons.lock_outline), title: Text(_t(context,'قفل همین حالا','همدا اوس قلف')),
              onTap: available && state.enabled ? lock.lock : null),
          ])),
        ]);
      })));
}
