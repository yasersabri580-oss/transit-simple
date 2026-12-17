import 'package:flutter/material.dart';

enum TransitDrawerDestination {
  receipts, payments, incomes, expenses, cashboxes, vehicles, users,
  company, printTemplates, settings, security, backup, learning, diagnostics,
}

class TransitDrawer extends StatelessWidget {
  const TransitDrawer({super.key, required this.companyName,
    required this.onSelected, this.logo, this.selected});
  final String companyName;
  final Widget? logo;
  final TransitDrawerDestination? selected;
  final ValueChanged<TransitDrawerDestination> onSelected;

  @override
  Widget build(BuildContext context) {
    final ps = Localizations.maybeLocaleOf(context)?.languageCode == 'ps';
    String t(String fa, String pa) => ps ? pa : fa;
    final cs = Theme.of(context).colorScheme;
    Widget section(String title) => Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 4),
      child: Text(title, style: Theme.of(context).textTheme.labelMedium));
    Widget item(TransitDrawerDestination id, String label, IconData icon, [Color? color]) =>
      ListTile(
        key: ValueKey(id), dense: true, visualDensity: VisualDensity.compact,
        minTileHeight: 44, selected: selected == id,
        leading: Icon(icon, color: color ?? cs.onSurfaceVariant, size: 21),
        title: Text(label, style: const TextStyle(fontSize: 14)),
        onTap: () { Navigator.of(context).pop(); onSelected(id); },
      );
    return Directionality(textDirection: TextDirection.rtl, child: Drawer(
      child: SafeArea(child: ListView(padding: EdgeInsets.zero, children: [
        Padding(padding: const EdgeInsets.all(16), child: Row(children: [
          SizedBox.square(dimension: 44, child: logo ?? Icon(Icons.local_shipping_outlined,
            color: cs.primary, size: 32)),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(t('ترانزیت سیمپل', 'ساده ترانزیټ'), style: Theme.of(context).textTheme.titleMedium),
            Text(companyName, maxLines: 2, overflow: TextOverflow.ellipsis),
          ])),
        ])),
        const Divider(height: 1),
        section(t('امور مالی', 'مالي چارې')),
        item(TransitDrawerDestination.receipts, t('دریافت‌ها','ترلاسه شوې پیسې'), Icons.north_east, const Color(0xffb81325)),
        item(TransitDrawerDestination.payments, t('پرداخت‌ها','ورکړې'), Icons.south, const Color(0xff08784d)),
        item(TransitDrawerDestination.incomes, t('عواید','عایدونه'), Icons.trending_up, const Color(0xff086bc9)),
        item(TransitDrawerDestination.expenses, t('مصارف','لګښتونه'), Icons.receipt_long, const Color(0xff8a6800)),
        item(TransitDrawerDestination.cashboxes, t('صندوق‌ها','صندوقونه'), Icons.account_balance_wallet_outlined),
        const Divider(height: 1),
        section(t('مدیریت ترانسپورت','د ترانسپورت اداره')),
        item(TransitDrawerDestination.vehicles, t('وسایط','وسایط'), Icons.local_shipping_outlined),
        const Divider(height: 1),
        section(t('مدیریت مجموعه','د شرکت اداره')),
        item(TransitDrawerDestination.users, t('کاربران','کاروونکي'), Icons.people_outline),
        item(TransitDrawerDestination.company, t('معلومات مجموعه','د شرکت معلومات'), Icons.business_outlined),
        item(TransitDrawerDestination.printTemplates, t('قالب‌های چاپ','د چاپ قالبونه'), Icons.print_outlined),
        item(TransitDrawerDestination.settings, t('تنظیمات برنامه','د پروګرام تنظیمات'), Icons.settings_outlined),
        item(TransitDrawerDestination.security, t('امنیت و قفل برنامه','امنیت او د پروګرام قلف'), Icons.shield_outlined),
        item(TransitDrawerDestination.backup, t('پشتیبان‌گیری','شاتړ'), Icons.backup_outlined),
        item(TransitDrawerDestination.learning, t('مرکز آموزش','د زده کړې مرکز'), Icons.school_outlined),
        item(TransitDrawerDestination.diagnostics, t('ارسال گزارش و خطا','د راپور او تېروتنې لېږل'), Icons.bug_report_outlined),
      ])),
    ));
  }
}
