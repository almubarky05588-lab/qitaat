import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../core/media.dart';
import '../core/theme.dart';
import '../core/widgets.dart';
import '../data/api.dart';
import '../data/mock.dart';
import 'account.dart' show myListingsProvider, payoutProvider;
import 'catalog.dart' show openChat;
import 'checkout.dart' show orderProvider;
import 'orders.dart' show orderBadge;
import 'requests.dart' show pickFromSheet, pickBrand;

Widget _gradientCard({required List<Widget> children}) => ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Container(
        decoration: const BoxDecoration(gradient: AppColors.gradient),
        child: Stack(children: [
          Padding(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children)),
          const Positioned(left: 0, right: 0, bottom: 0, child: SaduPattern(color: AppColors.onPri, height: 8, tooth: 12, opacity: 0.14)),
        ]),
      ),
    );

Widget _glass(Widget child, {EdgeInsets padding = const EdgeInsets.symmetric(horizontal: 12, vertical: 8), double radius = 12}) => Container(
      padding: padding,
      decoration: BoxDecoration(color: AppColors.onPri.withOpacity(0.16), borderRadius: BorderRadius.circular(radius)),
      child: child,
    );

// ───────────────── T03 · لوحة المتجر ─────────────────

final statsProvider = FutureProvider.family<Map<String, dynamic>, int>((ref, days) => Api.merchantStats(days));

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});
  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  int period = 1;

  Widget _stat(IconData ic, String v, String t, bool teal) => Expanded(
        child: AppCard(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            IconSquare(ic, size: 38, iconSize: 20, radius: 12, bg: teal ? AppColors.tealBg : AppColors.pink, color: teal ? AppColors.teal : AppColors.pri),
            const SizedBox(height: 6),
            Text(v, style: tx(22, w: w7, h: 1.3)),
            Text(t, style: tx(12, c: AppColors.mute)),
          ]),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final days = const [1, 7, 30][period];
    final v = ref.watch(statsProvider(days));
    final label = const ['اليوم', 'هذا الأسبوع', 'هذا الشهر'][period];
    return AppPage(
      header: const AppHeader(title: 'لوحة المتجر'),
      children: [
        SegTabs(items: const ['اليوم', 'الأسبوع', 'الشهر'], selected: period, onChanged: (i) => setState(() => period = i)),
        AsyncBody<Map<String, dynamic>>(v, (s) {
          num n(String k) => num.tryParse('${s[k] ?? 0}') ?? 0;
          final sent = n('offers_sent'), acc = n('offers_accepted');
          final rate = sent == 0 ? 0 : (acc * 100 / sent).round();
          final daily = (s['daily'] as List? ?? const []).map((e) => double.tryParse('$e') ?? 0.0).toList();
          final double maxD = daily.isEmpty ? 1.0 : daily.reduce((a, b) => a > b ? a : b);
          final today = DateTime.now();
          const dayNames = ['اثنين', 'ثلاثاء', 'أربعاء', 'خميس', 'جمعة', 'سبت', 'أحد'];
          return VCol(gap: 16, [
            _gradientCard(children: [
              Text('أرباح $label', style: tx(13, c: AppColors.onPri.withOpacity(0.85))),
              Text(ltr(fmtMoney(n('earnings'))), style: tx(32, w: w7, c: AppColors.onPri, h: 1.3)),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: _glass(
                  Row(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(LucideIcons.clock, size: 14, color: AppColors.onPri),
                    const SizedBox(width: 4),
                    Text('معلّق ${fmtMoney(n('pending'))} — يُتاح بعد 7 أيام عمل من الشحن', style: tx(12, w: w5, c: AppColors.onPri)),
                  ]),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  radius: 999,
                ),
              ),
              const SizedBox(height: 14),
              Row(children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('قابل للتحويل', style: tx(12, c: AppColors.onPri.withOpacity(0.8))),
                    Text(ltr(fmtMoney(n('available'))), style: tx(17, w: w6, c: AppColors.onPri)),
                  ]),
                ),
                AppButton('تحويل للآيبان', v: BtnV.white, radius: 999, height: 42, fs: 14, expand: false, onTap: () => context.push('/m/earnings')),
              ]),
              const SizedBox(height: 6),
            ]),
            Row(children: [
              _stat(LucideIcons.inbox, '${n('new_requests')}', 'طلبات جديدة تناسبك', false),
              const SizedBox(width: 12),
              _stat(LucideIcons.tag, '$sent', 'عرض سعر أرسلته', true),
            ]),
            Row(children: [
              _stat(LucideIcons.percent, '$rate%', 'نسبة قبول عروضك', true),
              const SizedBox(width: 12),
              _stat(LucideIcons.eye, '${n('views')}', 'مشاهدة لإعلاناتك', false),
            ]),
            AppCard(
              child: VCol(gap: 14, [
                Row(children: [
                  Expanded(child: Text('المبيعات اليومية', style: tx(16, w: w6))),
                  Text('آخر 7 أيام', style: tx(13, c: AppColors.mute)),
                ]),
                SizedBox(
                  height: 150,
                  child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                    for (var i = 0; i < daily.length; i++) ...[
                      if (i > 0) const SizedBox(width: 10),
                      Expanded(
                        child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                          Container(
                            height: 6.0 + 114.0 * (maxD == 0 ? 0.0 : daily[i] / maxD),
                            decoration: BoxDecoration(color: i == daily.length - 1 ? AppColors.pri : AppColors.pinkB, borderRadius: BorderRadius.circular(8)),
                          ),
                          const SizedBox(height: 6),
                          Text(dayNames[today.subtract(Duration(days: daily.length - 1 - i)).weekday - 1], style: tx(10, c: AppColors.mute), maxLines: 1),
                        ]),
                      ),
                    ],
                  ]),
                ),
              ]),
            ),
            AppCard(
              child: VCol(gap: 10, [
                Row(children: [
                  const Icon(LucideIcons.package, size: 22, color: AppColors.ink2),
                  const SizedBox(width: 10),
                  Expanded(child: Text('المخزون', style: tx(16, w: w6))),
                  GestureDetector(onTap: () => context.push('/m/listings'), child: Text('إدارة ←', style: tx(13, w: w5, c: AppColors.pri))),
                ]),
                Row(children: [
                  for (final it in [('${n('active')}', 'إعلان نشط', AppColors.ink), ('${n('low_stock')}', 'قاربت تنفد', AppColors.pri), ('${n('sold')}', 'مباعة', AppColors.teal)]) ...[
                    if (it.$2 != 'إعلان نشط') const SizedBox(width: 10),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(color: AppColors.bg, borderRadius: BorderRadius.circular(14)),
                        child: Column(children: [
                          Text(it.$1, style: tx(18, w: w7, c: it.$3, h: 1.3)),
                          Text(it.$2, style: tx(11, c: AppColors.mute)),
                        ]),
                      ),
                    ),
                  ],
                ]),
              ]),
            ),
          ]);
        }, onRetry: () => ref.invalidate(statsProvider(days))),
      ],
    );
  }
}

// ───────────────── T04 · طلبات العملاء ─────────────────

final customerRequestsProvider = FutureProvider<List<PartRequest>>((ref) => Api.customerRequests());

class CustomerRequestsScreen extends ConsumerStatefulWidget {
  const CustomerRequestsScreen({super.key});
  @override
  ConsumerState<CustomerRequestsScreen> createState() => _CustomerRequestsScreenState();
}

class _CustomerRequestsScreenState extends ConsumerState<CustomerRequestsScreen> {
  int tab = 0;
  @override
  Widget build(BuildContext context) {
    final v = ref.watch(customerRequestsProvider);
    final me = ref.watch(myProfileProvider).valueOrNull;
    final all = v.valueOrNull ?? const <PartRequest>[];
    Offer? mine(PartRequest r) {
      for (final o in r.offers) {
        if (o.supplierId == myId) return o;
      }
      return null;
    }

    final fresh = all.where((r) => r.isOpen && mine(r) == null).toList();
    final offered = all.where((r) => mine(r) != null && mine(r)!.status != 'accepted').toList();
    final accepted = all.where((r) => mine(r)?.status == 'accepted').toList();
    final list = [fresh, offered, accepted][tab];

    return AppPage(
      header: const AppHeader(title: 'طلبات العملاء وعروضي'),
      gap: 14,
      children: [
        SegTabs(items: ['جديدة (${fresh.length})', 'عروضي (${offered.length})', 'مقبولة (${accepted.length})'], selected: tab, onChanged: (i) => setState(() => tab = i)),
        InfoBox(me == null || me.brands.isEmpty ? 'حدّد تخصصك (الماركات) من تعديل الملف عشان توصلك الطلبات' : 'هذي الطلبات تطابق تخصصك: ${me.brands.join(' · ')}'),
        if (v.isLoading) const Loading(),
        if (v.hasError) ErrorBox(v.error!, onRetry: () => ref.invalidate(customerRequestsProvider)),
        if (!v.isLoading && list.isEmpty) EmptyBox(LucideIcons.inbox, ['ما فيه طلبات جديدة حالياً — بنعلمك أول ما يوصل طلب', 'ما قدّمت عروض للحين', 'ما فيه عروض مقبولة للحين'][tab]),
        for (final r in list)
          AppCard(
            child: VCol(gap: 12, [
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const IconSquare(LucideIcons.car, size: 48, iconSize: 24),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('${r.partsLabel} · ${r.car}', style: tx(15, w: w6)),
                    Text([r.condition, if (r.category != null) r.category!, if (r.notes != null) '«${r.notes}»'].join(' · '), style: tx(12, c: AppColors.mute)),
                  ]),
                ),
              ]),
              if (r.images.isNotEmpty)
                SizedBox(
                  height: 80,
                  child: ListView(scrollDirection: Axis.horizontal, children: [
                    for (final u in r.images) Padding(padding: const EdgeInsetsDirectional.only(end: 8), child: PartThumb(width: 96, height: 80, radius: 12, imageUrl: u)),
                  ]),
                ),
              Row(children: [
                if (r.city != null) MetaItem(LucideIcons.mapPin, r.city!),
                if (r.city != null) const SizedBox(width: 12),
                MetaItem(LucideIcons.users, r.liveOffers.isEmpty ? 'لا عروض بعد' : '${r.liveOffers.length} عروض'),
                const Spacer(),
                if (tab == 0) StatusBadge.amber(fmtLeft(r.expiresAt), icon: LucideIcons.clock),
                if (tab == 1) StatusBadge(mine(r)!.status == 'rejected' ? 'لم يُقبل' : 'عرضك ${fmtMoney(mine(r)!.price)}'),
                if (tab == 2) const StatusBadge.teal('مقبول', icon: LucideIcons.check),
              ]),
              if (tab == 0)
                Row(children: [
                  Expanded(child: AppButton('قدّم عرض سعر', icon: LucideIcons.tag, height: 46, fs: 15, onTap: () async {
                    await context.push('/m/offer/${r.id}');
                    ref.invalidate(customerRequestsProvider);
                  })),
                  const SizedBox(width: 10),
                  AppButton('مراسلة', v: BtnV.out2, height: 46, fs: 14, expand: false, onTap: () => openChat(context, r.buyerId)),
                ]),
              if (tab == 2) AppButton('طلبات البيع', icon: LucideIcons.arrowLeft, v: BtnV.out2, height: 46, fs: 14, onTap: () => context.push('/m/sales')),
            ]),
          ),
      ],
    );
  }
}

// ───────────────── T05 · تقديم عرض سعر ─────────────────

class SubmitOfferScreen extends ConsumerStatefulWidget {
  final String id;
  const SubmitOfferScreen({super.key, required this.id});
  @override
  ConsumerState<SubmitOfferScreen> createState() => _SubmitOfferScreenState();
}

class _SubmitOfferScreenState extends ConsumerState<SubmitOfferScreen> {
  bool inclShipping = true, busy = false;
  String delivery = '2-3 أيام', warranty = 'بدون ضمان', note = '';
  List<String> images = [];
  List<OfferItem>? items; // صف مستقل لكل قطعة في طلب العميل
  late Future<PartRequest?> future = Api.request(widget.id);
  List<Map<String, dynamic>> templates = [];
  int formKey = 0;

  @override
  void initState() {
    super.initState();
    Api.offerTemplates().then((t) {
      if (mounted) setState(() => templates = t);
    }).catchError((_) {});
  }

  /// تطبيق قالب: التوصيل والضمان والرسالة والشحن، ونوع/حالة القطع
  void _apply(Map<String, dynamic> t) {
    final d = Map<String, dynamic>.from(t['data'] ?? {});
    setState(() {
      delivery = '${d['delivery'] ?? delivery}';
      warranty = '${d['warranty'] ?? warranty}';
      note = '${d['note'] ?? ''}';
      inclShipping = d['incl_shipping'] ?? inclShipping;
      if (items != null) {
        items = [for (final e in items!) e.copy(type: d['type'] ?? e.type, condition: d['condition'] ?? e.condition)];
      }
      formKey++;
    });
    showToast(context, 'تم تطبيق قالب «${t['name']}»');
  }

  Future<void> _saveTemplate() async {
    var name = '';
    final ok = await showAppSheet<bool>(
      context,
      VCol(gap: 12, [
        Text('حفظ كقالب', style: tx(18, w: w6)),
        Text('يحفظ مدة التوصيل والضمان والرسالة والشحن ونوع وحالة القطع، وتطبّقه بضغطة في عروضك الجاية', style: tx(12, c: AppColors.mute)),
        AppField(hint: 'اسم القالب (مثال: أصلي وكالة)', fill: AppColors.bg, onChanged: (v) => name = v),
        AppButton('حفظ', onTap: () => Navigator.pop(context, true)),
      ]),
    );
    if (ok != true || name.trim().isEmpty || !mounted) return;
    final first = items?.firstWhere((e) => e.available, orElse: () => items!.first);
    final saved = await run(
        context,
        () => Api.saveOfferTemplate(name.trim(), {
              'delivery': delivery,
              'warranty': warranty,
              'note': note,
              'incl_shipping': inclShipping,
              if (first != null) 'type': first.type,
              if (first != null) 'condition': first.condition,
            }),
        success: 'انحفظ القالب');
    if (saved) templates = await Api.offerTemplates();
    if (mounted) setState(() {});
  }

  static const types = ['أصلي', 'تجاري'];
  static const conds = ['جديد', 'مستعمل', 'مجدد'];

  num get total => (items ?? const <OfferItem>[]).fold<num>(0, (a, e) => a + e.total);

  void _set(int i, OfferItem e) => setState(() => items = [...items!]..[i] = e);

  /// ملخص الحالة للعرض كاملاً (نفس النوع والحالة لكل القطع، أو «حسب كل قطعة»)
  String get _summary {
    final av = items!.where((e) => e.available).toList();
    final kinds = av.map((e) => '${e.type} · ${e.condition}').toSet();
    return kinds.length == 1 ? kinds.first : 'حسب كل قطعة';
  }

  Future<void> _send() async {
    final list = items ?? const <OfferItem>[];
    if (list.every((e) => !e.available)) {
      showToast(context, 'لازم تكون قطعة وحدة على الأقل متوفرة');
      return;
    }
    for (final e in list) {
      if (e.available && (e.unitPrice == null || e.unitPrice! <= 0)) {
        showToast(context, 'اكتب سعر «${e.name}» أو علّمها غير متوفرة');
        return;
      }
    }
    setState(() => busy = true);
    final ok = await run(context, () => Api.submitOffer({
          'request_id': widget.id,
          'price': total,
          'items': [for (final e in list) e.toJson()],
          'includes_shipping': inclShipping,
          'condition': _summary,
          'delivery_time': delivery,
          'warranty': warranty == 'بدون ضمان' ? null : warranty,
          'note': note.trim().isEmpty ? null : note.trim(),
          'images': images,
        }), success: 'وصل عرضك للعميل');
    if (!mounted) return;
    setState(() => busy = false);
    if (ok) context.pop();
  }

  Widget _itemCard(int i) {
    final e = items![i];
    Widget seg(List<String> opts, String sel, ValueChanged<String> on) => Row(children: [
          for (var k = 0; k < opts.length; k++) ...[
            if (k > 0) const SizedBox(width: 6),
            Expanded(child: AppChip(opts[k], selected: sel == opts[k], px: 6, py: 7, fs: 13, onTap: () => on(opts[k]))),
          ],
        ]);
    return AppCard(
      padding: const EdgeInsets.all(14),
      border: e.available ? null : AppColors.chipB,
      color: e.available ? AppColors.white : AppColors.sec,
      child: VCol(gap: 10, [
        Row(children: [
          Expanded(child: Text(e.name, style: tx(15, w: w6, c: e.available ? AppColors.ink : AppColors.mute))),
          Text('متوفرة', style: tx(12, c: AppColors.mute)),
          const SizedBox(width: 6),
          AppToggle(value: e.available, onChanged: (v) => _set(i, e.copy(available: v))),
        ]),
        if (!e.available)
          Text('غير متوفرة — ما تنحسب في العرض ويشوف العميل إنها غير مشمولة', style: tx(12, c: AppColors.mute))
        else ...[
          Row(children: [
            Expanded(
              flex: 3,
              child: AppField(
                  hint: 'سعر الوحدة',
                  value: e.unitPrice?.toString(),
                  ltrText: true,
                  fill: AppColors.bg,
                  keyboard: TextInputType.number,
                  onChanged: (v) {
                    final n = num.tryParse(latinDigits(v).replaceAll(',', '').trim());
                    _set(i, n == null ? e.copy(clearPrice: true) : e.copy(unitPrice: n));
                  },
                  trailing: Text('ر.س', style: tx(14, w: w5, c: AppColors.mute))),
            ),
            const SizedBox(width: 8),
            Expanded(
              flex: 2,
              child: Container(
                height: 56,
                decoration: BoxDecoration(color: AppColors.bg, borderRadius: BorderRadius.circular(16)),
                child: Row(children: [
                  IconButton(onPressed: () => _set(i, e.copy(qty: e.qty + 1)), icon: const Icon(LucideIcons.plus, size: 18, color: AppColors.ink2)),
                  Expanded(child: Text(ltr('${e.qty}'), textAlign: TextAlign.center, style: tx(15, w: w6))),
                  IconButton(onPressed: e.qty > 1 ? () => _set(i, e.copy(qty: e.qty - 1)) : null, icon: const Icon(LucideIcons.minus, size: 18, color: AppColors.ink2)),
                ]),
              ),
            ),
          ]),
          seg(types, e.type, (v) => _set(i, e.copy(type: v))),
          seg(conds, e.condition, (v) => _set(i, e.copy(condition: v))),
          if (e.qty > 1 && e.unitPrice != null) Text('الإجمالي: ${fmtMoney(e.total)}', style: tx(12, c: AppColors.ink2)),
        ],
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<PartRequest?>(
      future: future,
      builder: (c, s) {
        final r = s.data;
        return AppPage(
          header: const AppHeader(title: 'تقديم عرض سعر'),
          children: [
            if (!s.hasData && !s.hasError) const Loading(),
            if (s.hasError) ErrorBox(s.error!),
            if (s.hasData && r == null) const EmptyBox(LucideIcons.inbox, 'الطلب غير متاح'),
            if (r != null) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: AppColors.beige, borderRadius: BorderRadius.circular(18)),
                child: VCol(gap: 6, [
                  Row(children: [
                    Expanded(child: Text('طلب العميل', style: tx(13, c: AppColors.mute))),
                    StatusBadge.amber(fmtLeft(r.expiresAt), icon: LucideIcons.clock),
                  ]),
                  Text(r.title, style: tx(16, w: w5)),
                  if (r.notes != null) Text('ملاحظة العميل: «${r.notes}»', style: tx(13, c: AppColors.ink2)),
                  if (r.images.isNotEmpty)
                    SizedBox(
                      height: 64,
                      child: ListView(scrollDirection: Axis.horizontal, children: [
                        for (final u in r.images) Padding(padding: const EdgeInsetsDirectional.only(end: 8), child: PartThumb(width: 64, height: 64, radius: 10, imageUrl: u)),
                      ]),
                    ),
                ]),
              ),
              if (ref.watch(myProfileProvider).valueOrNull?.plan != 'free')
                VCol(gap: 8, [
                  Row(children: [
                    Expanded(child: Text('قوالب الرد وعرض السعر', style: tx(14, w: w5))),
                    GestureDetector(onTap: _saveTemplate, child: Text('حفظ العرض كقالب', style: tx(13, w: w5, c: AppColors.teal))),
                  ]),
                  if (templates.isEmpty)
                    Text('ما عندك قوالب — عبّي العرض واحفظه كقالب', style: tx(12, c: AppColors.mute))
                  else
                    Wrap(spacing: 8, runSpacing: 8, children: [
                      for (final t in templates)
                        GestureDetector(
                          onLongPress: () async {
                            await run(context, () => Api.deleteOfferTemplate('${t['id']}'), success: 'انحذف القالب');
                            final x = await Api.offerTemplates();
                            if (mounted) setState(() => templates = x);
                          },
                          child: AppChip('${t['name']}', icon: LucideIcons.copy, px: 12, py: 7, onTap: () => _apply(t)),
                        ),
                    ]),
                ]),
              Text('سعّر كل قطعة لحالها', style: tx(16, w: w6)),
              Text('حدّد السعر والنوع والحالة لكل قطعة، أو علّمها «غير متوفرة» وكمّل باقي القطع', style: tx(12, c: AppColors.mute)),
              for (var i = 0; i < (items ??= [for (final n in (r.parts.isEmpty ? [r.title] : r.parts)) OfferItem(n)]).length; i++) _itemCard(i),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(color: AppColors.tealBg, borderRadius: BorderRadius.circular(16)),
                child: Row(children: [
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('إجمالي القطع المتوفرة', style: tx(14, w: w5, c: AppColors.teal)),
                      Text('${items!.where((e) => e.available).length} من ${items!.length} قطع · قبل الشحن والضريبة', style: tx(12, c: AppColors.teal)),
                    ]),
                  ),
                  Text(ltr(fmtMoney(total)), style: tx(19, w: w7, c: AppColors.teal)),
                ]),
              ),
              ToggleRow(title: 'السعر شامل الشحن', sub: 'العميل يشوف السعر النهائي بدون مفاجآت', value: inclShipping, onChanged: (v) => setState(() => inclShipping = v)),
              Row(children: [
                Expanded(
                    child: LabeledField(
                        'مدة التوصيل',
                        AppField(
                            key: ValueKey('d$delivery'),
                            value: delivery,
                            chevron: true,
                            onTap: () => pickFromSheet(context, 'مدة التوصيل', const ['نفس اليوم', 'يوم واحد', '2-3 أيام', '3-5 أيام', 'أسبوع'], (v) => setState(() => delivery = v))))),
                const SizedBox(width: 10),
                Expanded(
                    child: LabeledField(
                        'الضمان',
                        AppField(
                            key: ValueKey('w$warranty'),
                            value: warranty,
                            chevron: true,
                            onTap: () => pickFromSheet(context, 'الضمان', const ['بدون ضمان', '3 أشهر', '6 أشهر', 'سنة', 'ضمان الوكالة'], (v) => setState(() => warranty = v))))),
              ]),
              LabeledField('صور القطعة', PhotoStrip(urls: images, max: 6, onChanged: (v) => setState(() => images = v))),
              LabeledField('رسالة للعميل (اختياري)',
                  AppField(key: ValueKey('note$formKey'), hint: 'مثال: متوفر أصلي وكالة، نشحن اليوم', value: note.isEmpty ? null : note, area: true, onChanged: (v) => note = v)),
              const InfoBox('العميل يقارن عرضك مع باقي الموردين — السعر والتقييم وسرعة التوصيل يفرقون'),
              busy ? const SizedBox(height: 54, child: Center(child: CircularProgressIndicator(color: AppColors.pri))) : AppButton('أرسل العرض', icon: LucideIcons.send, onTap: _send),
            ],
          ],
        );
      },
    );
  }
}

// ───────────────── T06 · أبيع قطعة ─────────────────

class SellPartScreen extends ConsumerStatefulWidget {
  final String? editId;
  const SellPartScreen({super.key, this.editId});
  @override
  ConsumerState<SellPartScreen> createState() => _SellPartScreenState();
}

class _SellPartScreenState extends ConsumerState<SellPartScreen> {
  String title = '', price = '', qty = '1', desc = '', status = 'active', shelf = '';
  // السيارات المتوافقة (الشركة، اسم السيارة، من سنة، إلى سنة) — إعلان واحد ومخزون واحد
  List<Fitment> fits = [const Fitment('تويوتا', model: 'كامري', from: 2020, to: 2023)];
  String? cat = 'بودي';
  String condition = 'جديد أصلي', method = 'سعر محدد', duration = '3 أيام';
  final delivery = <String>{'شحن لكل المدن', 'استلام من المحل'};
  List<String> images = [];
  bool busy = false, loaded = false;

  @override
  void initState() {
    super.initState();
    if (widget.editId != null) {
      Api.listing(widget.editId!).then((l) {
        if (l == null || !mounted) return;
        setState(() {
          title = l.title;
          status = l.status;
          Api.shelf(l.id).then((v) {
            if (mounted && v != null) setState(() => shelf = v);
          }).catchError((_) {});
          fits = l.fitments.isNotEmpty
              ? [...l.fitments]
              : [Fitment(l.brand ?? 'تويوتا', model: l.model, from: l.yearFrom, to: l.yearTo ?? l.yearFrom)];
          cat = l.category;
          condition = l.condition;
          method = l.auction ? 'على السوم' : 'سعر محدد';
          price = '${l.auction ? (l.startPrice ?? '') : (l.price ?? '')}';
          qty = '${l.quantity}';
          desc = l.description ?? '';
          images = [...l.images];
          delivery
            ..clear()
            ..addAll([if (l.delivery.contains('shipping')) 'شحن لكل المدن', if (l.delivery.contains('pickup')) 'استلام من المحل']);
          loaded = true;
        });
      });
    } else {
      loaded = true;
    }
  }

  Future<void> _publish({bool draft = false}) async {
    final auction = method == 'على السوم';
    final p = num.tryParse(price.trim());
    if (title.trim().isEmpty) {
      showToast(context, 'اكتب اسم القطعة');
      return;
    }
    if (!auction && (p == null || p <= 0)) {
      showToast(context, 'اكتب السعر');
      return;
    }
    if (delivery.isEmpty) {
      showToast(context, 'اختر طريقة التسليم');
      return;
    }
    for (final f in fits) {
      if (f.from != null && f.to != null && f.to! < f.from!) {
        showToast(context, '«${f.brand} ${f.model ?? ''}»: سنة النهاية لازم تكون بعد سنة البداية');
        return;
      }
    }
    setState(() => busy = true);
    final days = {'يوم': 1, '3 أيام': 3, 'أسبوع': 7}[duration]!;
    final data = {
      'title': title.trim(),
      'brand': fits.first.brand,
      'model': fits.first.model,
      'year_from': fits.first.from,
      'year_to': fits.first.to,
      'fitments': [for (final f in fits) f.toJson()],
      'category': cat,
      'condition': condition,
      'sale_type': auction ? 'auction' : 'fixed',
      'price': auction ? null : p,
      'start_price': auction ? p : null,
      'auction_ends_at': auction ? DateTime.now().add(Duration(days: days)).toUtc().toIso8601String() : null,
      'quantity': int.tryParse(qty) ?? 1,
      'delivery': [if (delivery.contains('شحن لكل المدن')) 'shipping', if (delivery.contains('استلام من المحل')) 'pickup'],
      'city': ref.read(myProfileProvider).valueOrNull?.city,
      'description': desc.trim().isEmpty ? null : desc.trim(),
      'images': images,
      // التعديل يحافظ على حالة الإعلان؛ النشر لا يتم إلا بإجراء صريح
      'status': draft ? 'draft' : (widget.editId != null && status != 'draft' ? status : 'active'),
    };
    final proMax = ref.read(myProfileProvider).valueOrNull?.plan == 'pro_max';
    final ok = await run(context, () async {
      var id = widget.editId;
      if (id != null) {
        await Api.updateListing(id, data);
      } else {
        id = await Api.createListing(data);
      }
      if (proMax) await Api.setShelf(id, shelf);
    },
        success: draft
            ? 'انحفظ كمسودة — غير منشور للعامة، تقدر تنشره من «إعلاناتي»'
            : (widget.editId != null && status != 'draft' ? 'تم حفظ التعديلات' : 'تم نشر إعلانك'));
    if (!mounted) return;
    setState(() => busy = false);
    if (ok) {
      ref.invalidate(myListingsProvider);
      context.pop();
    }
  }

  void _setFit(int i, Fitment f) => setState(() => fits = [...fits]..[i] = f);

  /// بطاقة سيارة متوافقة: الشركة ← اسم السيارة ← من سنة/إلى سنة
  Widget _fitCard(int i, List<String> years) {
    final f = fits[i];
    return AppCard(
      padding: const EdgeInsets.all(12),
      color: AppColors.sec,
      child: VCol(gap: 10, [
        Row(children: [
          Text('سيارة ${i + 1}', style: tx(13, w: w6, c: AppColors.ink2)),
          const Spacer(),
          if (fits.length > 1)
            GestureDetector(
              onTap: () => setState(() => fits = [...fits]..removeAt(i)),
              child: Row(children: [
                const Icon(LucideIcons.trash2, size: 16, color: AppColors.red),
                const SizedBox(width: 4),
                Text('حذف', style: tx(13, w: w5, c: AppColors.red)),
              ]),
            ),
        ]),
        Row(children: [
          Expanded(
            child: AppField(
                key: ValueKey('b$i${f.brand}'),
                value: f.brand,
                chevron: true,
                onTap: () => pickBrand(context, 'الشركة', (v) => _setFit(i, Fitment(v, model: Mock.modelsOf(v).first, from: f.from, to: f.to)), selected: f.brand)),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: AppField(
                key: ValueKey('m$i${f.model}'),
                value: f.model,
                hint: 'اسم السيارة',
                chevron: true,
                onTap: () => pickFromSheet(context, 'اسم السيارة', Mock.modelsOf(f.brand), (v) => _setFit(i, Fitment(f.brand, model: v, from: f.from, to: f.to)), selected: f.model)),
          ),
        ]),
        Row(children: [
          Expanded(
            child: AppField(
                key: ValueKey('f$i${f.from}'),
                value: f.from == null ? null : 'من ${f.from}',
                hint: 'من سنة',
                chevron: true,
                onTap: () => pickFromSheet(context, 'من سنة', years, (v) {
                      final y = int.parse(v);
                      _setFit(i, Fitment(f.brand, model: f.model, from: y, to: f.to == null || f.to! < y ? y : f.to));
                    }, selected: f.from?.toString())),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: AppField(
                key: ValueKey('t$i${f.to}'),
                value: f.to == null ? null : 'إلى ${f.to}',
                hint: 'إلى سنة',
                chevron: true,
                onTap: () => pickFromSheet(context, 'إلى سنة', f.from == null ? years : years.where((y) => int.parse(y) >= f.from!).toList(),
                    (v) => _setFit(i, Fitment(f.brand, model: f.model, from: f.from, to: int.parse(v))), selected: f.to?.toString())),
          ),
        ]),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auction = method == 'على السوم';
    if (!loaded) return const Scaffold(backgroundColor: AppColors.bg, body: Loading());
    final years = Mock.years;
    return AppPage(
      header: AppHeader(title: widget.editId != null ? 'تعديل الإعلان' : 'أبيع قطعة'),
      children: [
        LabeledField('صور القطعة', PhotoStrip(urls: images, onChanged: (v) => setState(() => images = v)), help: 'أضف حتى 8 صور — الصورة الأولى تكون الغلاف'),
        LabeledField('اسم القطعة', AppField(hint: 'مثال: صدام أمامي', value: title.isEmpty ? null : title, onChanged: (v) => title = v)),
        LabeledField(
          'السيارات المتوافقة',
          VCol(gap: 12, [
            for (var i = 0; i < fits.length; i++) _fitCard(i, years),
            GestureDetector(
              onTap: () => setState(() => fits = [...fits, Fitment(fits.last.brand, model: Mock.modelsOf(fits.last.brand).first, from: fits.last.from, to: fits.last.to)]),
              child: Row(children: [
                const Icon(LucideIcons.plus, size: 18, color: AppColors.teal),
                const SizedBox(width: 6),
                Text('أضف سيارة متوافقة', style: tx(14, w: w5, c: AppColors.teal)),
              ]),
            ),
          ]),
          required: true,
          help: 'مثال: كامري 2018–2025 وراف فور 2018–2025. تأكيد التوافق مسؤولية البائع',
        ),
        LabeledField('التصنيف', AppField(key: ValueKey('cat$cat'), hint: 'اختر التصنيف', value: cat, chevron: true, onTap: () => pickFromSheet(context, 'التصنيف', Mock.categories, (c) => setState(() => cat = c), selected: cat))),
        LabeledField('حالة القطعة (أصلية / مستعملة)', SelectGrid(options: Mock.sellConditions, selected: condition, onChanged: (v) => setState(() => condition = v)), required: true),
        LabeledField(
          'طريقة البيع',
          SelectGrid(
            options: const ['سعر محدد', 'على السوم'],
            subs: const {'سعر محدد': 'المشتري يشتري مباشرة', 'على السوم': 'المشترين يسومون وأنت تختار'},
            selected: method,
            onChanged: (v) => setState(() => method = v),
          ),
          required: true,
        ),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: LabeledField(
              auction ? 'سعر مبدئي (اختياري)' : 'السعر',
              AppField(
                  key: ValueKey('p$method'),
                  hint: '0',
                  value: price.isEmpty ? null : price,
                  ltrText: true,
                  keyboard: TextInputType.number,
                  onChanged: (v) => price = v,
                  trailing: Text('ر.س', style: tx(15, w: w5, c: AppColors.mute))),
              help: auction ? 'السومات تبدأ من هذا السعر — اتركه فاضي لو تبي السوم مفتوح' : null,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(child: LabeledField('الكمية', AppField(value: qty, ltrText: true, keyboard: TextInputType.number, onChanged: (v) => qty = v))),
        ]),
        if (auction)
          LabeledField(
            'مدة السوم',
            Wrap(spacing: 8, children: [
              for (final d in const ['يوم', '3 أيام', 'أسبوع']) AppChip(d, selected: duration == d, px: 18, onTap: () => setState(() => duration = d)),
            ]),
          ),
        LabeledField(
          'طريقة التسليم',
          Row(children: [
            for (final d in const ['شحن لكل المدن', 'استلام من المحل']) ...[
              if (d != 'شحن لكل المدن') const SizedBox(width: 10),
              Expanded(child: SelectCell(d, selected: delivery.contains(d), onTap: () => setState(() => delivery.contains(d) ? delivery.remove(d) : delivery.add(d)))),
            ],
          ]),
        ),
        LabeledField('الوصف', AppField(hint: 'اكتب تفاصيل القطعة، حالتها، وأي ملاحظات...', value: desc.isEmpty ? null : desc, area: true, onChanged: (v) => desc = v)),
        if (ref.watch(myProfileProvider).valueOrNull?.plan == 'pro_max')
          LabeledField('موقع الصنف في المخزن (اختياري)',
              AppField(key: ValueKey('sh${shelf.isEmpty}'), hint: 'مثال: مستودع 2 · رف B4', value: shelf.isEmpty ? null : shelf, icon: LucideIcons.archive, onChanged: (v) => shelf = v),
              help: 'خاص فيك — ما يظهر للمشترين'),
        busy
            ? const SizedBox(height: 54, child: Center(child: CircularProgressIndicator(color: AppColors.pri)))
            : AppButton(widget.editId != null && status != 'draft' ? 'حفظ التعديلات' : 'انشر الإعلان', icon: LucideIcons.check, onTap: _publish),
        if (widget.editId == null || status == 'draft')
          Center(
            child: GestureDetector(
              onTap: () => _publish(draft: true),
              child: Padding(padding: const EdgeInsets.all(6), child: Text(status == 'draft' && widget.editId != null ? 'حفظ المسودة بدون نشر' : 'حفظ كمسودة', style: tx(14, w: w5, c: AppColors.teal))),
            ),
          ),
      ],
    );
  }
}

// ───────────────── T07 · إدارة إعلاناتي ─────────────────

class MyListingsScreen extends ConsumerStatefulWidget {
  const MyListingsScreen({super.key});
  @override
  ConsumerState<MyListingsScreen> createState() => _MyListingsScreenState();
}

class _MyListingsScreenState extends ConsumerState<MyListingsScreen> {
  int filter = 0;
  String q = '';

  Widget _status(Listing l) => switch (l.status) {
        'active' => l.quantity <= 1 ? const StatusBadge('نشط · قاربت تنفد', icon: LucideIcons.alertCircle) : const StatusBadge.teal('نشط'),
        'paused' => const StatusBadge.grey('موقوف'),
        'suspended' => const StatusBadge.grey('موقوف من الإدارة'),
        'sold' => const StatusBadge.teal('مباع', icon: LucideIcons.check),
        _ => const StatusBadge.grey('مسودة'),
      };

  Widget _item(Listing l) => AppCard(
        onTap: () => context.push('/part/${l.id}'),
        child: VCol(gap: 12, [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            PartThumb(width: 84, height: 84, radius: 14, imageUrl: l.cover),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(l.title, style: tx(15, w: w5)),
                Text(l.auction ? 'على السوم${l.topBid != null ? ' · أعلى ${fmtMoney(l.topBid!)}' : ''}' : fmtMoney(l.price ?? 0), style: tx(16, w: w6, c: l.auction ? AppColors.pri : AppColors.teal)),
                const SizedBox(height: 4),
                Wrap(spacing: 12, children: [
                  MetaItem(LucideIcons.eye, '${l.views}'),
                  MetaItem(LucideIcons.package, '${l.quantity}'),
                  if (l.auction) MetaItem(LucideIcons.gavel, '${l.bidsCount}'),
                ]),
                const SizedBox(height: 4),
                _status(l),
              ]),
            ),
          ]),
          Row(children: [
            Expanded(child: AppButton('تعديل', icon: LucideIcons.pencil, iconFirst: true, v: BtnV.out2, height: 40, fs: 13, radius: 12, onTap: () async {
              await context.push('/sell?edit=${l.id}');
              ref.invalidate(myListingsProvider);
            })),
            const SizedBox(width: 8),
            Expanded(
                child: AppButton(l.status == 'paused' || l.status == 'draft' ? 'تفعيل' : 'إيقاف',
                    icon: LucideIcons.pause, iconFirst: true, v: BtnV.ink, height: 40, fs: 13, radius: 12, disabled: l.status == 'sold', onTap: () async {
              await run(context, () => Api.updateListing(l.id, {'status': l.status == 'active' ? 'paused' : 'active'}));
              ref.invalidate(myListingsProvider);
            })),
            const SizedBox(width: 8),
            Expanded(child: AppButton('حذف', icon: LucideIcons.trash2, iconFirst: true, v: BtnV.red, height: 40, fs: 13, radius: 12, onTap: () async {
              final yes = await showAppSheet<bool>(
                context,
                VCol(gap: 12, [
                  Text('حذف «${l.title}»؟', style: tx(18, w: w6)),
                  AppButton('حذف نهائي', v: BtnV.red, onTap: () => Navigator.pop(context, true)),
                  AppButton('إلغاء', v: BtnV.out2, onTap: () => Navigator.pop(context, false)),
                ]),
              );
              if (yes != true || !mounted) return;
              await run(context, () => Api.deleteListing(l.id), success: 'تم حذف الإعلان');
              ref.invalidate(myListingsProvider);
            })),
          ]),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final v = ref.watch(myListingsProvider);
    final all = (v.valueOrNull ?? const <Listing>[]).where((l) => q.isEmpty || l.title.contains(q)).toList();
    final groups = [
      all,
      all.where((l) => l.status == 'active').toList(),
      all.where((l) => l.status == 'paused' || l.status == 'draft' || l.status == 'suspended').toList(),
      all.where((l) => l.status == 'sold').toList(),
    ];
    final labels = ['الكل', 'نشطة', 'موقوفة', 'مباعة'];
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        bottom: false,
        child: Column(children: [
          AppHeader(title: 'إعلاناتي', actions: [
            HeaderIcon(LucideIcons.plus, size: 26, color: AppColors.pri, onTap: () async {
              await context.push('/sell');
              ref.invalidate(myListingsProvider);
            }),
          ]),
          Padding(padding: const EdgeInsets.fromLTRB(20, 0, 20, 12), child: AppField(hint: 'ابحث في إعلاناتك...', icon: LucideIcons.search, onChanged: (t) => setState(() => q = t.trim()))),
          ChipScroller(children: [
            for (var i = 0; i < 4; i++) AppChip('${labels[i]} (${groups[i].length})', selected: filter == i, px: 14, py: 7, onTap: () => setState(() => filter = i)),
          ]),
          Expanded(
            child: v.isLoading
                ? const Loading()
                : ListView(padding: const EdgeInsets.fromLTRB(20, 14, 20, 40), children: [
                    if (groups[filter].isEmpty)
                      EmptyBox(LucideIcons.package, 'ما فيه إعلانات هنا',
                          action: AppButton('أضف إعلان', icon: LucideIcons.plus, iconFirst: true, expand: false, radius: 999, height: 46, fs: 15, onTap: () => context.push('/sell'))),
                    for (final l in groups[filter]) ...[_item(l), const SizedBox(height: 14)],
                  ]),
          ),
        ]),
      ),
    );
  }
}

// ───────────────── T07ب · السومات على إعلاناتي (مساوماتي) ─────────────────

final myAuctionsProvider = FutureProvider<List<(Listing, List<Bid>)>>((ref) async {
  final ls = await Api.myAuctions();
  final out = <(Listing, List<Bid>)>[];
  for (final l in ls) {
    out.add((l, await Api.bids(l.id)));
  }
  return out;
});

class ListingBidsScreen extends ConsumerWidget {
  const ListingBidsScreen({super.key});

  Widget _bid(BuildContext context, WidgetRef ref, Listing l, Bid b, bool top) => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: top ? AppColors.pink : AppColors.bg, borderRadius: BorderRadius.circular(16), border: top ? Border.all(color: AppColors.pinkB) : null),
        child: VCol(gap: 10, [
          Row(children: [
            Avatar(size: 36, letter: b.bidder?.initial ?? '؟', bg: AppColors.white, color: top ? AppColors.pri : AppColors.mute),
            const SizedBox(width: 10),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Text(b.bidder?.displayName ?? 'مستخدم', style: tx(14, w: w5)),
                  if (top) const SizedBox(width: 6),
                  if (top) const StatusBadge('الأعلى', icon: LucideIcons.star),
                ]),
                Text(fmtAgo(b.createdAt), style: tx(11, c: AppColors.mute)),
              ]),
            ),
            Text(fmtMoney(b.amount), style: tx(17, w: w7, c: top ? AppColors.pri : AppColors.ink)),
          ]),
          if (l.status == 'active')
            Row(children: [
              Expanded(child: AppButton('قبول السومة', icon: LucideIcons.check, height: 40, fs: 13, radius: 12, onTap: () async {
                if (await run(context, () => Api.acceptBid(b.id).then((_) {}), success: 'تم قبول السومة — بلّغنا المشتري يكمل الدفع')) {
                  ref.invalidate(myAuctionsProvider);
                  ref.invalidate(myListingsProvider);
                }
              })),
              const SizedBox(width: 8),
              Expanded(child: AppButton('رفض', v: BtnV.out2, height: 40, fs: 13, radius: 12, onTap: () async {
                await run(context, () => Api.rejectBid(b.id));
                ref.invalidate(myAuctionsProvider);
              })),
              const SizedBox(width: 8),
              AppButton('', icon: LucideIcons.messageSquare, v: BtnV.tealOut, height: 40, radius: 12, expand: false, onTap: () => openChat(context, b.bidderId, listingId: l.id)),
            ]),
          if (b.status == 'accepted') const StatusBadge.teal('مقبولة', icon: LucideIcons.check),
        ]),
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final v = ref.watch(myAuctionsProvider);
    return AppPage(
      header: const AppHeader(title: 'مساوماتي'),
      gap: 14,
      children: [
        AsyncBody<List<(Listing, List<Bid>)>>(v, (items) {
          if (items.isEmpty) {
            return EmptyBox(LucideIcons.gavel, 'ما عندك إعلانات على السوم',
                action: AppButton('أضف قطعة على السوم', icon: LucideIcons.plus, iconFirst: true, expand: false, radius: 999, height: 46, fs: 15, onTap: () => context.push('/sell')));
          }
          return VCol(gap: 14, [
            for (final it in items)
              AppCard(
                child: VCol(gap: 12, [
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    PartThumb(width: 72, height: 72, radius: 14, imageUrl: it.$1.cover),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(it.$1.title, style: tx(15, w: w5)),
                        const SizedBox(height: 3),
                        StatusBadge(it.$1.status == 'sold' ? 'تم البيع' : 'على السوم · ${fmtLeft(it.$1.auctionEndsAt)}', icon: LucideIcons.gavel),
                        const SizedBox(height: 3),
                        Text(it.$1.startPrice != null ? 'سعر مبدئي ${fmtMoney(it.$1.startPrice!)} · ${it.$2.length} سومات' : '${it.$2.length} سومات',
                            style: tx(12, c: AppColors.mute)),
                      ]),
                    ),
                  ]),
                  if (it.$2.isNotEmpty) const HLine(),
                  if (it.$2.isEmpty) Text('ما وصلت سومات للحين', style: tx(13, c: AppColors.mute)),
                  for (var i = 0; i < it.$2.length; i++) _bid(context, ref, it.$1, it.$2[i], i == 0),
                ]),
              ),
          ]);
        }, onRetry: () => ref.invalidate(myAuctionsProvider)),
      ],
    );
  }
}

// ───────────────── T08 · طلبات البيع ─────────────────

final salesProvider = FutureProvider<List<Order>>((ref) => Api.myOrders(asSeller: true));

class SalesOrdersScreen extends ConsumerStatefulWidget {
  const SalesOrdersScreen({super.key});
  @override
  ConsumerState<SalesOrdersScreen> createState() => _SalesOrdersScreenState();
}

class _SalesOrdersScreenState extends ConsumerState<SalesOrdersScreen> {
  int tab = 1;

  Widget _order(Order o) {
    final buttons = <Widget>[];
    if (o.status == 'paid' || o.status == 'preparing') {
      buttons.add(AppButton('صوّر القطعة وجهّز', icon: LucideIcons.camera, height: 44, fs: 14, onTap: () async {
        if (o.status == 'paid') await Api.sellerSetStatus(o.id, 'preparing').catchError((_) {});
        if (!mounted) return;
        await context.push('/m/document/${o.id}');
        ref.invalidate(salesProvider);
      }));
      buttons.add(AppButton('مراسلة المشتري', icon: LucideIcons.messageSquare, iconFirst: true, v: BtnV.out2, height: 44, fs: 14, onTap: () => openChat(context, o.buyerId, listingId: o.listingId)));
    } else if (o.status == 'awaiting_payment') {
      buttons.add(AppButton('مراسلة المشتري', icon: LucideIcons.messageSquare, iconFirst: true, v: BtnV.out2, height: 44, fs: 14, onTap: () => openChat(context, o.buyerId, listingId: o.listingId)));
      buttons.add(AppButton('إلغاء', v: BtnV.red, height: 44, fs: 14, onTap: () async {
        await run(context, () => Api.sellerSetStatus(o.id, 'cancelled'));
        ref.invalidate(salesProvider);
      }));
    } else if (o.status == 'shipped' || o.status == 'delivered') {
      buttons.add(AppButton('تفاصيل الطلب', icon: LucideIcons.truck, iconFirst: true, v: BtnV.out2, height: 44, fs: 14, onTap: () => context.push('/order/${o.id}')));
    }
    return AppCard(
      onTap: () => context.push('/order/${o.id}'),
      child: VCol(gap: 12, [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          PartThumb(width: 72, height: 72, radius: 14, imageUrl: o.image ?? o.photo('front')),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(o.title, style: tx(15, w: w5)),
              Text('المشتري: ${o.buyer?.displayName ?? ''}${o.buyer?.city != null ? ' · ${o.buyer!.city}' : ''}', style: tx(12, c: AppColors.mute)),
              Text('${ltr(o.orderNo)}${o.paidAt != null ? ' · مدفوع' : ''}${o.carrier != null ? ' · ${o.carrier}' : ''}', style: tx(12, c: AppColors.mute)),
            ]),
          ),
          Text(fmtMoney(o.subtotal), style: tx(16, w: w6, c: AppColors.teal)),
        ]),
        Align(alignment: AlignmentDirectional.centerStart, child: orderBadge(o)),
        if (buttons.isNotEmpty)
          Row(children: [
            for (var i = 0; i < buttons.length; i++) ...[if (i > 0) const SizedBox(width: 10), Expanded(child: buttons[i])],
          ]),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final v = ref.watch(salesProvider);
    final all = v.valueOrNull ?? const <Order>[];
    final groups = [
      all.where((o) => o.status == 'awaiting_payment').toList(),
      all.where((o) => o.status == 'paid' || o.status == 'preparing').toList(),
      all.where((o) => o.status == 'shipped').toList(),
      all.where((o) => o.status == 'delivered' || o.status == 'cancelled').toList(),
    ];
    final labels = ['جديدة', 'قيد التجهيز', 'تم الشحن', 'مكتملة'];
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        bottom: false,
        child: Column(children: [
          const AppHeader(title: 'طلبات البيع'),
          ChipScroller(children: [
            for (var i = 0; i < 4; i++) AppChip('${labels[i]} (${groups[i].length})', selected: tab == i, px: 14, py: 7, onTap: () => setState(() => tab = i)),
          ]),
          Expanded(
            child: v.isLoading
                ? const Loading()
                : RefreshIndicator(
                    color: AppColors.pri,
                    onRefresh: () async => ref.invalidate(salesProvider),
                    child: ListView(padding: const EdgeInsets.fromLTRB(20, 14, 20, 40), children: [
                      if (v.hasError) ErrorBox(v.error!, onRetry: () => ref.invalidate(salesProvider)),
                      if (groups[tab].isEmpty) const EmptyBox(LucideIcons.tag, 'ما فيه طلبات هنا'),
                      for (final o in groups[tab]) ...[_order(o), const SizedBox(height: 14)],
                    ]),
                  ),
          ),
        ]),
      ),
    );
  }
}

// ───────────────── T08ب · توثيق القطعة قبل الشحن (4 اتجاهات) ─────────────────

class DocumentPhotosScreen extends ConsumerStatefulWidget {
  final String id;
  const DocumentPhotosScreen({super.key, required this.id});
  @override
  ConsumerState<DocumentPhotosScreen> createState() => _DocumentPhotosScreenState();
}

class _DocumentPhotosScreenState extends ConsumerState<DocumentPhotosScreen> {
  static const sides = [('front', 'الأمام'), ('back', 'الخلف'), ('right', 'الجانب الأيمن'), ('left', 'الجانب الأيسر')];
  final urls = <String, String>{};
  String carrier = 'سمسا', tracking = '';
  bool busy = false, init = false;

  Future<void> _shoot(String side) async {
    final u = await pickAndUpload(context);
    if (u == null) return;
    final ok = await run(context, () => Api.setOrderPhoto(widget.id, side, u));
    if (ok && mounted) setState(() => urls[side] = u);
  }

  Widget _slot((String, String) s) {
    final u = urls[s.$1];
    return GestureDetector(
      onTap: () => _shoot(s.$1),
      child: Column(children: [
        SizedBox(
          height: 140,
          child: u != null
              ? Stack(children: [
                  PartThumb(width: double.infinity, height: 140, radius: 18, imageUrl: u),
                  Positioned(
                    left: 8,
                    top: 8,
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(color: AppColors.teal, shape: BoxShape.circle, border: Border.all(color: AppColors.white, width: 2)),
                      child: const Icon(LucideIcons.check, size: 14, color: AppColors.onPri),
                    ),
                  ),
                ])
              : LayoutBuilder(builder: (c, cons) => UploadBox(size: cons.maxWidth < 140 ? cons.maxWidth : 140, label: 'صوّر الآن', onTap: () => _shoot(s.$1))),
        ),
        const SizedBox(height: 8),
        Text(s.$2, style: tx(14, w: w5, c: u != null ? AppColors.ink : AppColors.pri)),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ov = ref.watch(orderProvider(widget.id));
    final o = ov.valueOrNull;
    if (o != null && !init) {
      init = true;
      for (final p in o.photos) {
        urls[p.side] = p.url;
      }
    }
    final count = urls.length;
    return AppPage(
      header: const AppHeader(title: 'توثيق القطعة قبل الشحن'),
      children: [
        const InfoBox('لازم تصوّر القطعة من 4 اتجاهات قبل الشحن — الصور توصل للمشتري وتحميك وتحميه'),
        if (o == null) const Loading(),
        if (o != null) ...[
          AppCard(
            child: Row(children: [
              PartThumb(width: 64, height: 64, radius: 12, imageUrl: o.image ?? urls['front']),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(o.title, style: tx(15, w: w5)),
                  Text('${ltr(o.orderNo)} · المشتري: ${o.buyer?.displayName ?? ''}', style: tx(12, c: AppColors.mute)),
                  const SizedBox(height: 4),
                  if (o.condition != null) ConditionBadge(o.condition!),
                ]),
              ),
            ]),
          ),
          Row(children: [
            Expanded(child: Text('صور القطعة', style: tx(16, w: w6))),
            Text('$count من 4', style: tx(14, w: w6, c: AppColors.pri)),
          ]),
          Row(children: [
            for (var i = 0; i < 4; i++) ...[
              if (i > 0) const SizedBox(width: 4),
              Expanded(child: Container(height: 6, decoration: BoxDecoration(color: i < count ? AppColors.teal : AppColors.line, borderRadius: BorderRadius.circular(3)))),
            ],
          ]),
          Row(children: [Expanded(child: _slot(sides[0])), const SizedBox(width: 12), Expanded(child: _slot(sides[1]))]),
          Row(children: [Expanded(child: _slot(sides[2])), const SizedBox(width: 12), Expanded(child: _slot(sides[3]))]),
          AppCard(
            child: VCol(gap: 8, [
              Text('نصائح للتصوير', style: tx(14, w: w6)),
              for (final t in const ['صوّر في مكان فيه إضاءة واضحة', 'خل القطعة كاملة داخل الصورة', 'وضّح أي رقم قطعة أو ملصق وكالة'])
                Row(children: [
                  const Icon(LucideIcons.checkCircle, size: 16, color: AppColors.teal),
                  const SizedBox(width: 8),
                  Expanded(child: Text(t, style: tx(13, c: AppColors.ink2))),
                ]),
            ]),
          ),
          if (o.status == 'paid' || o.status == 'preparing') ...[
            LabeledField('شركة الشحن', AppField(key: ValueKey(carrier), value: carrier, chevron: true, onTap: () => pickFromSheet(context, 'شركة الشحن', Mock.carriers, (v) => setState(() => carrier = v)))),
            LabeledField('رقم التتبع', AppField(hint: 'رقم بوليصة الشحن', ltrText: true, onChanged: (v) => tracking = v)),
            busy
                ? const SizedBox(height: 54, child: Center(child: CircularProgressIndicator(color: AppColors.pri)))
                : AppButton('أكّد التجهيز وسلّم للشحن', icon: LucideIcons.check, disabled: count < 4, onTap: () async {
                    setState(() => busy = true);
                    final ok = await run(context, () => Api.markShipped(o.id, carrier, tracking.trim()), success: 'تم التوثيق — بلّغنا المشتري');
                    if (!mounted) return;
                    setState(() => busy = false);
                    if (ok) {
                      ref.invalidate(orderProvider(widget.id));
                      context.pop();
                    }
                  }),
            if (count < 4) Center(child: Text('يتفعّل الزر بعد رفع الصور الأربع', style: tx(12, c: AppColors.mute))),
          ] else
            Center(child: orderBadge(o)),
        ],
      ],
    );
  }
}

// ───────────────── T09 · الأرباح والتحويل ─────────────────

final payoutsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => Api.myPayouts());

class EarningsScreen extends ConsumerWidget {
  const EarningsScreen({super.key});

  Widget _tx(String t, String d, String amt, String st, Color stColor) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.circular(18)),
        child: Row(children: [
          const IconSquare(LucideIcons.arrowDown, size: 42, iconSize: 20, radius: 12, bg: AppColors.tealBg, color: AppColors.teal),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(t, style: tx(14, w: w5)),
              Text(d, style: tx(12, c: AppColors.mute)),
            ]),
          ),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text(ltr(amt), style: tx(15, w: w6, c: AppColors.teal)),
            Text(st, style: tx(11, w: w5, c: stColor)),
          ]),
        ]),
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(statsProvider(3650)).valueOrNull ?? const <String, dynamic>{};
    final sales = ref.watch(salesProvider).valueOrNull ?? const <Order>[];
    final payout = ref.watch(payoutProvider);
    final acc = payout.valueOrNull;
    final payouts = ref.watch(payoutsProvider).valueOrNull ?? const <Map<String, dynamic>>[];
    num n(String k) => num.tryParse('${s[k] ?? 0}') ?? 0;
    final next = DateTime.tryParse('${s['next_available_at'] ?? ''}')?.toLocal();
    final hasBank = acc?.iban != null;
    final paidOrders = sales.where((o) => o.paidAt != null && o.status != 'cancelled').toList();
    Future<void> refresh() async => refreshAll(ref, [statsProvider(3650), salesProvider, payoutProvider, payoutsProvider]);
    return AppPage(
      header: const AppHeader(title: 'الأرباح والتحويل'),
      children: [
        _gradientCard(children: [
          Text('الرصيد المتاح للتحويل', style: tx(13, c: AppColors.onPri.withOpacity(0.85))),
          Text(ltr(fmtMoney2(n('available'))), style: tx(32, w: w7, c: AppColors.onPri, h: 1.3)),
          const SizedBox(height: 6),
          _glass(Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Icon(LucideIcons.clock, size: 16, color: AppColors.onPri),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                  'معلّق ${fmtMoney(n('pending'))} — يُتاح بعد 7 أيام عمل من تاريخ شحن كل طلب'
                  '${next != null ? '\nأقرب إتاحة: ${fmtDate(next)}' : ''}',
                  style: tx(12, c: AppColors.onPri, h: 1.6)),
            ),
          ])),
          if (n('in_transfer') > 0) ...[
            const SizedBox(height: 6),
            _glass(Row(children: [
              const Icon(LucideIcons.landmark, size: 16, color: AppColors.onPri),
              const SizedBox(width: 8),
              Expanded(child: Text('قيد التحويل ${fmtMoney(n('in_transfer'))}', style: tx(12, c: AppColors.onPri))),
            ])),
          ],
          const SizedBox(height: 6),
        ]),
        // الحساب البنكي المحفوظ من نفس مصدر «تعديل الملف»
        AppCard(
          onTap: () async {
            await context.push('/edit-profile');
            ref.invalidate(payoutProvider);
          },
          child: Row(children: [
            const IconSquare(LucideIcons.landmark),
            const SizedBox(width: 12),
            Expanded(
              child: payout.isLoading
                  ? Text('جاري التحميل...', style: tx(13, c: AppColors.mute))
                  : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(hasBank ? (acc!.holder ?? 'الحساب البنكي') : 'الحساب البنكي', style: tx(15, w: w5)),
                      if (hasBank && (acc!.bank ?? '').isNotEmpty) Text(acc.bank!, style: tx(12, c: AppColors.ink2)),
                      Text(hasBank ? ltr(acc!.masked ?? '') : 'أضف الآيبان من تعديل الملف', style: tx(13, c: hasBank ? AppColors.mute : AppColors.pri)),
                    ]),
            ),
            Text(hasBank ? 'تعديل' : 'إضافة', style: tx(14, w: w5, c: AppColors.pri)),
          ]),
        ),
        AppButton('اطلب التحويل', icon: LucideIcons.landmark, disabled: n('available') <= 0 || !hasBank, onTap: () async {
          if (await run(context, Api.requestPayout, success: 'وصل طلب التحويل — يوصلك خلال 1-3 أيام عمل')) refresh();
        }),
        Center(
          child: Text(
              !hasBank
                  ? 'أضف حسابك البنكي عشان تقدر تطلب التحويل'
                  : (n('available') <= 0 ? 'ما فيه رصيد متاح الحين — المعلّق يُتاح بعد 7 أيام عمل من الشحن' : 'يوصلك التحويل خلال 1-3 أيام عمل · بدون رسوم'),
              textAlign: TextAlign.center,
              style: tx(12, c: AppColors.mute)),
        ),
        if (payouts.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text('طلبات التحويل', style: tx(17, w: w6)),
          for (final p in payouts)
            _tx(
              'تحويل ${fmtMoney(num.tryParse('${p['amount']}') ?? 0)}',
              fmtDate(DateTime.tryParse('${p['created_at']}')?.toLocal()),
              fmtMoney2(num.tryParse('${p['amount']}') ?? 0),
              switch (p['status']) { 'paid' => 'تم التحويل', 'processing' => 'قيد التنفيذ', 'rejected' => 'مرفوض', _ => 'تم الطلب' },
              p['status'] == 'paid' ? AppColors.teal : (p['status'] == 'rejected' ? AppColors.red : AppColors.amber),
            ),
        ],
        const SizedBox(height: 4),
        Text('سجل العمليات', style: tx(17, w: w6)),
        if (paidOrders.isEmpty) Padding(padding: const EdgeInsets.symmetric(vertical: 20), child: Center(child: Text('ما فيه عمليات للحين', style: tx(14, c: AppColors.mute)))),
        for (final o in paidOrders)
          GestureDetector(
            onTap: () => context.push('/order/${o.id}'),
            child: _tx(
              'مبيعات طلب ${o.orderNo}',
              o.payoutLabel == 'معلّق' && o.availableAt != null ? 'يُتاح ${fmtDate(o.availableAt)}' : fmtDate(o.paidAt),
              '+${(o.sellerNet ?? o.subtotal).toStringAsFixed(2)}',
              o.payoutLabel,
              switch (o.payoutLabel) { 'متاح' || 'تم التحويل' => AppColors.teal, 'قيد التحويل' => AppColors.amber, _ => AppColors.mute },
            ),
          ),
      ],
    );
  }
}

// ───────────────── T10 · باقة لولو ─────────────────

class SubscriptionScreen extends ConsumerWidget {
  const SubscriptionScreen({super.key});

  Widget _plan(BuildContext context, String name, String price, List<String> feats, {bool hl = false, bool current = false, required String cta}) {
    final fg = hl ? AppColors.onPri : AppColors.ink;
    return Container(
      decoration: BoxDecoration(
        gradient: hl ? AppColors.gradient : null,
        color: hl ? null : AppColors.white,
        borderRadius: BorderRadius.circular(24),
        border: hl ? null : Border.all(color: AppColors.chipB),
      ),
      padding: const EdgeInsets.all(20),
      child: VCol(gap: 10, [
        Row(children: [
          Icon(hl ? LucideIcons.crown : LucideIcons.award, size: 24, color: hl ? const Color(0xFFFFD98A) : AppColors.pri),
          const SizedBox(width: 8),
          Expanded(child: Text(name, style: tx(19, w: w7, c: fg))),
          if (hl) const StatusBadge('الأكثر طلباً', bg: AppColors.onPri),
        ]),
        Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text(price, style: tx(30, w: w7, c: fg, h: 1.2)),
          const SizedBox(width: 6),
          Padding(padding: const EdgeInsets.only(bottom: 4), child: Text('ر.س / شهرياً', style: tx(13, c: hl ? const Color(0xFFF6D9CD) : AppColors.mute))),
        ]),
        for (final f in feats)
          Row(children: [
            Icon(LucideIcons.checkCircle, size: 18, color: hl ? AppColors.onPri : AppColors.teal),
            const SizedBox(width: 8),
            Expanded(child: Text(f, style: tx(14, c: hl ? AppColors.onPri : AppColors.ink2))),
          ]),
        const SizedBox(height: 4),
        AppButton(cta, v: hl ? BtnV.white : (current ? BtnV.ink : BtnV.out), height: 48, radius: 999, fs: 15,
            onTap: current ? null : () => showToast(context, 'الاشتراك يتفعّل مع ربط بوابة الدفع')),
      ]),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ref.watch(myProfileProvider).valueOrNull;
    final active = ref.watch(myListingsProvider).valueOrNull?.where((l) => l.status == 'active').length ?? 0;
    final plan = p?.plan ?? 'free';
    return AppPage(
      header: const AppHeader(title: 'باقة لولو'),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: AppColors.beige, borderRadius: BorderRadius.circular(18)),
          child: Row(children: [
            const Icon(LucideIcons.award, size: 28, color: AppColors.pri),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('باقتك الحالية', style: tx(12, c: AppColors.mute)),
                Text(plan == 'free' ? 'المجانية' : (plan == 'pro' ? 'لولو برو' : 'لولو'), style: tx(17, w: w6)),
              ]),
            ),
            if (plan == 'free') Text('$active من 5 إعلانات', style: tx(13, w: w5, c: AppColors.ink2)),
          ]),
        ),
        _plan(context, 'المجانية', '0', const ['حتى 5 إعلانات', 'استقبال 10 طلبات قطع شهرياً', 'عمولة 8% على المبيعات'], current: plan == 'free', cta: plan == 'free' ? 'باقتك الحالية' : 'الرجوع للمجانية'),
        _plan(context, 'لولو', '49', const ['إعلانات بلا حدود', 'طلبات القطع بلا حدود', 'عمولة 5% فقط', 'شارة «تاجر موثّق»'], hl: true, current: plan == 'lulu', cta: plan == 'lulu' ? 'باقتك الحالية' : 'اشترك الآن'),
        _plan(context, 'لولو برو', '149', const ['كل مزايا لولو', 'ظهور مميز في نتائج البحث', 'عمولة 3%', 'تقارير أداء متقدمة'], current: plan == 'pro', cta: plan == 'pro' ? 'باقتك الحالية' : 'اشترك في برو'),
        Center(child: Text('تقدر تلغي اشتراكك بأي وقت من الإعدادات', style: tx(12, c: AppColors.mute))),
      ],
    );
  }
}
