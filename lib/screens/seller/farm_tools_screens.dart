import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../guides/tour_target.dart';
import '../../localization/l10n.dart';
import '../../models/product.dart';
import '../../repositories/farm_tools_repository.dart';
import '../../services/api_service.dart';
import '../../services/product_service.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_tokens.dart';
import '../../utils/image_picking.dart';
import '../../utils/peso.dart';
import '../../widgets/app_snackbar.dart';

String _qty(num v) => formatQuantity(v);

String _err(Object e) => e is ApiException ? e.message : l10n.ftCouldNotLoad;

void _toast(BuildContext context, String text) =>
    ScaffoldMessenger.of(context).showAppSnackBar(SnackBar(content: Text(text)));

PreferredSizeWidget _bar(String title) => AppBar(
  backgroundColor: AppColors.surface,
  foregroundColor: AppColors.primaryGreen,
  elevation: 0,
  title: Text(
    title,
    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: AppTextSize.title),
  ),
);

Widget _box({required Widget child, Key? key, Color? color}) => Container(
  key: key,
  width: double.infinity,
  margin: const EdgeInsets.only(bottom: AppSpace.md),
  padding: const EdgeInsets.all(AppSpace.lg),
  decoration: BoxDecoration(
    color: color ?? AppColors.surface,
    borderRadius: BorderRadius.circular(AppRadius.lg),
    border: Border.all(color: AppColors.border),
  ),
  child: child,
);

Widget _body(List<Widget> children, {Future<void> Function()? onRefresh}) {
  final list = Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 720),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSpace.lg),
        children: children,
      ),
    ),
  );
  return onRefresh == null ? list : RefreshIndicator(onRefresh: onRefresh, child: list);
}

String _monthName(int m) => [
  l10n.monthJan,
  l10n.monthFeb,
  l10n.monthMar,
  l10n.monthApr,
  l10n.monthMay,
  l10n.monthJun,
  l10n.monthJul,
  l10n.monthAug,
  l10n.monthSep,
  l10n.monthOct,
  l10n.monthNov,
  l10n.monthDec,
][m - 1];

String _day(DateTime d) => '${_monthName(d.month)} ${d.day}, ${d.year}';

String _dayTime(DateTime d) {
  final l = d.toLocal();
  final h = l.hour % 12 == 0 ? 12 : l.hour % 12;
  return '${_monthName(l.month)} ${l.day}, $h:${l.minute.toString().padLeft(2, '0')} '
      '${l.hour >= 12 ? l10n.timePm : l10n.timeAm}';
}

Widget _wrapFirst(int i, String id, Widget child) => i == 0 ? TourTarget(id: id, child: child) : child;

/// A sale line in the walk-in cart.
class _Line {
  _Line(this.product, this.variant, this.quantity, this.price);
  final Product product;
  final dynamic variant; // ProductVariant?
  double quantity;
  double price;

  String get key => '${product.id}:${variant?.id ?? ''}';
  String get label => variant == null ? product.name : '${product.name} (${variant.label})';
  String get unit => product.unit ?? '';
  double get total => quantity * price;
}

double _stockOf(Product p, [dynamic variant]) =>
    variant != null ? (variant.stock as num).toDouble() : p.availableQuantity;

/// ===========================================================================
/// WALK-IN SALE: sell to someone at the farm, from the same stock. No fee.
/// ===========================================================================
class WalkInSaleScreen extends StatefulWidget {
  const WalkInSaleScreen({super.key, this.repository, this.loadProducts, this.launch});

  final FarmToolsRepository? repository;
  final Future<List<Product>> Function()? loadProducts;
  final Future<bool> Function(Uri uri)? launch;

  @override
  State<WalkInSaleScreen> createState() => _WalkInSaleScreenState();
}

class _WalkInSaleScreenState extends State<WalkInSaleScreen> {
  FarmToolsRepository get _repo => widget.repository ?? farmToolsRepository;
  List<Product> _products = const [];
  List<WalkInSale> _sales = const [];
  final Map<String, _Line> _cart = {};
  final _buyer = TextEditingController();
  bool _loading = true;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _buyer.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final all = await (widget.loadProducts ?? productService.getMyProducts)();
      _products = all.where((p) => !p.isPreorder && _sellable(p)).toList();
      _error = null;
    } catch (e) {
      _error = _err(e);
    }
    try {
      _sales = await _repo.walkIns();
    } catch (_) {
      _sales = const [];
    }
    if (mounted) setState(() => _loading = false);
  }

  bool _sellable(Product p) => p.hasVariants ? p.activeVariants.any((v) => v.stock > 0) : p.availableQuantity > 0;

  double get _total => _cart.values.fold(0, (s, l) => s + l.total);

  Future<void> _pick(Product p) async {
    final line = await showModalBottomSheet<_Line>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _AddLineSheet(product: p, inCart: _cart),
    );
    if (line != null && mounted) setState(() => _cart[line.key] = line);
  }

  Future<void> _record() async {
    if (_cart.isEmpty || _saving) return;
    setState(() => _saving = true);
    try {
      final sale = await _repo.sell([
        for (final l in _cart.values)
          {
            'product_id': l.product.id,
            if (l.variant != null) 'variant_id': l.variant.id,
            'quantity': l.quantity.toString(),
            'unit_price': l.price.toString(),
          },
      ], buyerName: _buyer.text.trim());
      if (!mounted) return;
      _cart.clear();
      _buyer.clear();
      await showDialog<void>(
        context: context,
        builder: (_) => _ReceiptDialog(sale: sale, launch: widget.launch),
      );
      await _load();
    } catch (e) {
      if (mounted) _toast(context, _err(e));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryBackground,
      appBar: _bar(l10n.ftWalkInSale),
      body: _loading
          ? Center(child: CircularProgressIndicator(color: AppColors.primaryGreen))
          : _body(onRefresh: _load, [
              TourTarget(
                id: 'walkin-help',
                child: Text(l10n.ftWalkInSaleHelp, style: context.text.bodyMedium),
              ),
              const SizedBox(height: AppSpace.xs),
              Text(l10n.ftNoFeeNote, style: context.text.bodySmall?.copyWith(color: AppColors.secondaryText)),
              const SizedBox(height: AppSpace.md),
              if (_cart.isNotEmpty) _cartCard(),
              TourTarget(
                id: 'walkin-products',
                child: Text(
                  l10n.ftChooseProducts,
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: AppTextSize.bodyLarge),
                ),
              ),
              const SizedBox(height: AppSpace.sm),
              if (_error != null)
                _box(
                  child: Text(_error!, style: TextStyle(color: AppColors.error)),
                )
              else if (_products.isEmpty)
                _box(key: const Key('walkin-empty'), child: Text(l10n.ftNothingInStock)),
              for (final (i, p) in _products.indexed)
                i == 0 ? TourTarget(id: 'walkin-first-product', child: _productTile(p)) : _productTile(p),
              const SizedBox(height: AppSpace.lg),
              TourTarget(
                id: 'walkin-month',
                child: Text(
                  l10n.ftWalkInsThisMonth,
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: AppTextSize.bodyLarge),
                ),
              ),
              const SizedBox(height: AppSpace.sm),
              for (final s in _sales)
                _box(
                  child: Row(
                    children: [
                      _tag(l10n.ftWalkInTag),
                      const SizedBox(width: AppSpace.sm),
                      Expanded(
                        child: Text(
                          [
                            s.number,
                            if (s.soldAt != null) _dayTime(s.soldAt!),
                            if (s.buyerName.isNotEmpty) s.buyerName,
                          ].join('  '),
                          style: context.text.bodySmall,
                        ),
                      ),
                      Text(formatPeso(s.total), style: const TextStyle(fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
            ]),
    );
  }

  Widget _tag(String text) => Container(
    padding: const EdgeInsets.symmetric(horizontal: AppSpace.sm, vertical: AppSpace.xxs),
    decoration: BoxDecoration(
      color: AppColors.elevatedSurface,
      borderRadius: BorderRadius.circular(AppRadius.pill),
      border: Border.all(color: AppColors.border),
    ),
    child: Text(
      text,
      style: TextStyle(fontSize: AppTextSize.small, fontWeight: FontWeight.w700, color: AppColors.primaryGreen),
    ),
  );

  Widget _productTile(Product p) {
    final left = p.hasVariants ? p.activeVariants.fold<double>(0, (s, v) => s + v.stock) : p.availableQuantity;
    return _box(
      key: Key('walkin-product-${p.id}'),
      child: InkWell(
        onTap: () => _pick(p),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    p.name,
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: AppTextSize.bodyLarge),
                  ),
                  Text(l10n.stockAvailable(_qty(left), p.unit ?? ''), style: context.text.bodySmall),
                  Text(formatPesoPerUnit(p.price, p.unit), style: context.text.bodySmall),
                ],
              ),
            ),
            Icon(Icons.add_circle_outline, color: AppColors.primaryGreen, size: 28),
          ],
        ),
      ),
    );
  }

  Widget _cartCard() => _box(
    key: const Key('walkin-cart'),
    color: AppColors.successSoft,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final l in _cart.values)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpace.sm),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '${l.label}: ${_qty(l.quantity)} ${l.unit} x ${formatPeso(l.price)}',
                    style: context.text.bodyMedium,
                  ),
                ),
                Text(formatPeso(l.total), style: const TextStyle(fontWeight: FontWeight.w700)),
                IconButton(
                  tooltip: l10n.remove,
                  icon: const Icon(Icons.close),
                  onPressed: () => setState(() => _cart.remove(l.key)),
                ),
              ],
            ),
          ),
        TextField(
          controller: _buyer,
          decoration: InputDecoration(labelText: l10n.ftBuyerName),
        ),
        const SizedBox(height: AppSpace.md),
        Text(
          l10n.ftTotal(formatPeso(_total)),
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: AppTextSize.title),
        ),
        const SizedBox(height: AppSpace.sm),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            key: const Key('walkin-record'),
            onPressed: _saving ? null : _record,
            icon: const Icon(Icons.point_of_sale_outlined),
            label: Text(l10n.ftRecordSale),
            style: ElevatedButton.styleFrom(foregroundColor: AppColors.onPrimary),
          ),
        ),
      ],
    ),
  );
}

class _AddLineSheet extends StatefulWidget {
  const _AddLineSheet({required this.product, required this.inCart});
  final Product product;
  final Map<String, _Line> inCart;

  @override
  State<_AddLineSheet> createState() => _AddLineSheetState();
}

class _AddLineSheetState extends State<_AddLineSheet> {
  dynamic _variant;
  final _qtyCtl = TextEditingController(text: '1');
  late final TextEditingController _priceCtl;
  String? _error;

  Product get p => widget.product;

  @override
  void initState() {
    super.initState();
    final opts = p.activeVariants.where((v) => v.stock > 0).toList();
    _variant = opts.isNotEmpty ? opts.first : null;
    _priceCtl = TextEditingController(text: _priceFor(_variant).toString());
  }

  double _priceFor(dynamic v) => v != null ? (v.effectivePrice as num).toDouble() : p.price;

  @override
  void dispose() {
    _qtyCtl.dispose();
    _priceCtl.dispose();
    super.dispose();
  }

  void _add() {
    final q = double.tryParse(_qtyCtl.text.trim()) ?? 0;
    final price = double.tryParse(_priceCtl.text.trim()) ?? -1;
    final key = '${p.id}:${_variant?.id ?? ''}';
    final already = widget.inCart[key]?.quantity ?? 0;
    final have = _stockOf(p, _variant);
    if (q <= 0 || price < 0) {
      setState(() => _error = l10n.ftQuantity(p.unit ?? ''));
      return;
    }
    if (q + already > have) {
      setState(() => _error = l10n.stockOnlyLeft(_qty(have), p.unit ?? ''));
      return;
    }
    Navigator.pop(context, _Line(p, _variant, q + already, price));
  }

  @override
  Widget build(BuildContext context) {
    final opts = p.activeVariants.where((v) => v.stock > 0).toList();
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpace.lg,
        AppSpace.lg,
        AppSpace.lg,
        MediaQuery.of(context).viewInsets.bottom + AppSpace.lg,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              p.name,
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: AppTextSize.title),
            ),
            Text(l10n.stockAvailable(_qty(_stockOf(p, _variant)), p.unit ?? ''), style: context.text.bodySmall),
            if (opts.isNotEmpty) ...[
              const SizedBox(height: AppSpace.md),
              Text(l10n.ftChooseOption, style: const TextStyle(fontWeight: FontWeight.w700)),
              Wrap(
                spacing: AppSpace.sm,
                runSpacing: AppSpace.xs,
                children: [
                  for (final v in opts)
                    ChoiceChip(
                      label: Text(v.label),
                      selected: _variant?.id == v.id,
                      onSelected: (_) => setState(() {
                        _variant = v;
                        _priceCtl.text = _priceFor(v).toString();
                      }),
                    ),
                ],
              ),
            ],
            const SizedBox(height: AppSpace.md),
            TextField(
              key: const Key('walkin-qty'),
              controller: _qtyCtl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(labelText: l10n.ftQuantity(p.unit ?? '')),
            ),
            const SizedBox(height: AppSpace.sm),
            TextField(
              key: const Key('walkin-price'),
              controller: _priceCtl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(labelText: l10n.ftPriceEach(p.unit ?? ''), prefixText: '₱ '),
            ),
            if (_error != null) ...[
              const SizedBox(height: AppSpace.sm),
              Text(_error!, style: TextStyle(color: AppColors.error)),
            ],
            const SizedBox(height: AppSpace.md),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                key: const Key('walkin-add-line'),
                onPressed: _add,
                style: ElevatedButton.styleFrom(foregroundColor: AppColors.onPrimary),
                child: Text(l10n.add),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReceiptDialog extends StatelessWidget {
  const _ReceiptDialog({required this.sale, this.launch});
  final WalkInSale sale;
  final Future<bool> Function(Uri uri)? launch;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(l10n.ftSaleRecorded),
      content: SingleChildScrollView(child: SelectableText(sale.receiptText, key: const Key('walkin-receipt'))),
      actions: [
        TextButton.icon(
          icon: const Icon(Icons.copy_outlined),
          label: Text(l10n.ftCopyReceipt),
          onPressed: () async {
            await Clipboard.setData(ClipboardData(text: sale.receiptText));
            if (context.mounted) _toast(context, l10n.ftReceiptCopied);
          },
        ),
        TextButton.icon(
          icon: const Icon(Icons.sms_outlined),
          label: Text(l10n.ftTextReceipt),
          // The phone's own text app (no paid SMS).
          onPressed: () => (launch ?? launchUrl)(Uri(scheme: 'sms', queryParameters: {'body': sale.receiptText})),
        ),
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.ftNewSale)),
      ],
    );
  }
}

/// ===========================================================================
/// STOCK HISTORY: every change with who, when and why, plus the farmer's buttons.
/// ===========================================================================
class StockHistoryScreen extends StatefulWidget {
  const StockHistoryScreen({super.key, required this.productId, this.repository});

  final int productId;
  final FarmToolsRepository? repository;

  @override
  State<StockHistoryScreen> createState() => _StockHistoryScreenState();
}

class _StockHistoryScreenState extends State<StockHistoryScreen> {
  FarmToolsRepository get _repo => widget.repository ?? farmToolsRepository;
  StockSheet? _sheet;
  String? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      _sheet = await _repo.stock(widget.productId);
      _error = null;
    } catch (e) {
      _error = _err(e);
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _act(String action) async {
    final s = _sheet;
    if (s == null) return;
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (_) => _AdjustDialog(sheet: s, action: action),
    );
    if (result == null) return;
    try {
      await _repo.adjust(
        widget.productId,
        action: action,
        quantity: result['quantity'] as double,
        variantId: result['variant_id'] as int?,
        note: result['note'] as String? ?? '',
      );
      await _load();
    } catch (e) {
      if (mounted) _toast(context, _err(e));
    }
  }

  String _reason(StockChangeRow r) => switch (r.reason) {
    'first' => l10n.ftReasonFirst,
    'added' => l10n.ftReasonAdded,
    'order' => l10n.ftReasonOrder(r.orderNumber),
    'returned' => l10n.ftReasonReturned(r.orderNumber),
    'walk_in' => l10n.ftReasonWalkIn(r.walkInNumber),
    'spoiled' => l10n.ftReasonSpoiled,
    'corrected' => l10n.ftReasonCorrected,
    'edited' => l10n.ftReasonEdited,
    'held' => l10n.ftReasonHeld,
    'hold_back' => l10n.ftReasonHoldBack,
    'harvest' => l10n.ftReasonHarvest,
    _ => r.reason,
  };

  String _by(String by) => switch (by) {
    'farmer' => l10n.ftByFarmer,
    'staff' => l10n.ftByStaff,
    'buyer' => l10n.ftByBuyer,
    _ => l10n.ftByApp,
  };

  @override
  Widget build(BuildContext context) {
    final s = _sheet;
    return Scaffold(
      backgroundColor: AppColors.primaryBackground,
      appBar: _bar(l10n.ftStockHistory),
      body: _loading
          ? Center(child: CircularProgressIndicator(color: AppColors.primaryGreen))
          : s == null
          ? _body([_box(child: Text(_error ?? l10n.ftCouldNotLoad))], onRefresh: _load)
          : _body(onRefresh: _load, [
              _box(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.name,
                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: AppTextSize.title),
                    ),
                    const SizedBox(height: AppSpace.xs),
                    TourTarget(
                      id: 'stock-now',
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (s.options.isEmpty)
                            Text(l10n.ftStockNow(_qty(s.quantity), s.unit), key: const Key('stock-now'))
                          else
                            for (final o in s.options) Text('${o.label}: ${_qty(o.stock)} ${s.unit}'),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpace.md),
                    Wrap(
                      spacing: AppSpace.sm,
                      runSpacing: AppSpace.sm,
                      children: [
                        ElevatedButton.icon(
                          key: const Key('stock-add'),
                          onPressed: () => _act('add'),
                          icon: const Icon(Icons.add),
                          label: Text(l10n.ftAddStock),
                          style: ElevatedButton.styleFrom(foregroundColor: AppColors.onPrimary),
                        ),
                        TourTarget(
                          id: 'stock-spoiled',
                          child: OutlinedButton.icon(
                            key: const Key('stock-spoiled'),
                            onPressed: () => _act('spoiled'),
                            icon: const Icon(Icons.delete_sweep_outlined),
                            label: Text(l10n.ftRecordSpoiled),
                          ),
                        ),
                        TourTarget(
                          id: 'stock-correct',
                          child: OutlinedButton.icon(
                            key: const Key('stock-correct'),
                            onPressed: () => _act('correct'),
                            icon: const Icon(Icons.edit_note_outlined),
                            label: Text(l10n.ftCorrectCount),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (s.history.isEmpty)
                TourTarget(
                  id: 'stock-history',
                  child: _box(child: Text(l10n.ftNoHistory)),
                ),
              for (final (i, r) in s.history.indexed)
                _wrapFirst(
                  i,
                  'stock-history',
                  _box(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${r.change > 0 ? '+' : ''}${_qty(r.change)}',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: AppTextSize.bodyLarge,
                            color: r.change < 0 ? AppColors.error : AppColors.success,
                          ),
                        ),
                        const SizedBox(width: AppSpace.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                [_reason(r), if (r.variantLabel.isNotEmpty) '(${r.variantLabel})'].join(' '),
                                style: const TextStyle(fontWeight: FontWeight.w700),
                              ),
                              Text(
                                [
                                  if (r.at != null) _dayTime(r.at!),
                                  _by(r.by),
                                  '= ${_qty(r.after)} ${r.unit}',
                                ].join('  '),
                                style: context.text.bodySmall,
                              ),
                              if (r.note.isNotEmpty) Text('"${r.note}"', style: context.text.bodySmall),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ]),
    );
  }
}

class _AdjustDialog extends StatefulWidget {
  const _AdjustDialog({required this.sheet, required this.action});
  final StockSheet sheet;
  final String action;

  @override
  State<_AdjustDialog> createState() => _AdjustDialogState();
}

class _AdjustDialogState extends State<_AdjustDialog> {
  final _q = TextEditingController();
  final _note = TextEditingController();
  int? _variant;
  String? _error;

  @override
  void initState() {
    super.initState();
    if (widget.sheet.options.isNotEmpty) _variant = widget.sheet.options.first.id;
  }

  @override
  void dispose() {
    _q.dispose();
    _note.dispose();
    super.dispose();
  }

  String get _title => switch (widget.action) {
    'add' => l10n.ftAddStock,
    'spoiled' => l10n.ftRecordSpoiled,
    _ => l10n.ftCorrectCount,
  };

  void _save() {
    final q = double.tryParse(_q.text.trim());
    final correct = widget.action == 'correct';
    if (q == null || q < 0 || (!correct && q == 0)) {
      setState(() => _error = l10n.ftQuantity(widget.sheet.unit));
      return;
    }
    if (correct && _note.text.trim().length < 3) {
      setState(() => _error = l10n.ftWhyNote);
      return;
    }
    Navigator.pop(context, {'quantity': q, 'variant_id': _variant, 'note': _note.text.trim()});
  }

  @override
  Widget build(BuildContext context) {
    final correct = widget.action == 'correct';
    return AlertDialog(
      title: Text(_title),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.sheet.options.isNotEmpty) ...[
              Text(l10n.ftChooseOption),
              Wrap(
                spacing: AppSpace.sm,
                children: [
                  for (final o in widget.sheet.options)
                    ChoiceChip(
                      label: Text(o.label),
                      selected: _variant == o.id,
                      onSelected: (_) => setState(() => _variant = o.id),
                    ),
                ],
              ),
            ],
            TextField(
              key: const Key('stock-qty'),
              controller: _q,
              autofocus: true,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(labelText: correct ? l10n.ftHowManyNow : l10n.ftQuantity(widget.sheet.unit)),
            ),
            TextField(
              key: const Key('stock-note'),
              controller: _note,
              decoration: InputDecoration(labelText: correct ? l10n.ftWhyNote : l10n.ftNoteOptional),
            ),
            if (_error != null) ...[
              const SizedBox(height: AppSpace.sm),
              Text(_error!, style: TextStyle(color: AppColors.error)),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
        ElevatedButton(
          key: const Key('stock-save'),
          onPressed: _save,
          style: ElevatedButton.styleFrom(foregroundColor: AppColors.onPrimary),
          child: Text(l10n.save),
        ),
      ],
    );
  }
}

/// ===========================================================================
/// MONEY BOOK: online + walk-in - BagsakAni fees - delivery seat - expenses.
/// ===========================================================================
const expenseCategories = ['seeds', 'fertilizer', 'transport', 'packaging', 'labor', 'other'];

String expenseCategoryLabel(String c) => switch (c) {
  'seeds' => l10n.ftCatSeeds,
  'fertilizer' => l10n.ftCatFertilizer,
  'transport' => l10n.ftCatTransport,
  'packaging' => l10n.ftCatPackaging,
  'labor' => l10n.ftCatLabor,
  _ => l10n.ftCatOther,
};

class MoneyBookScreen extends StatefulWidget {
  const MoneyBookScreen({super.key, this.repository, this.now});

  final FarmToolsRepository? repository;
  final DateTime? now;

  @override
  State<MoneyBookScreen> createState() => _MoneyBookScreenState();
}

class _MoneyBookScreenState extends State<MoneyBookScreen> {
  FarmToolsRepository get _repo => widget.repository ?? farmToolsRepository;
  late DateTime _month;
  MoneyBook? _book;
  List<ExpenseRow> _expenses = const [];
  String? _error;
  bool _loading = true;

  DateTime get _today => widget.now ?? DateTime.now();

  @override
  void initState() {
    super.initState();
    _month = DateTime(_today.year, _today.month);
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final key = monthKey(_month);
      final results = await Future.wait([_repo.moneyBook(month: key), _repo.expenses(month: key)]);
      _book = results[0] as MoneyBook;
      _expenses = results[1] as List<ExpenseRow>;
      _error = null;
    } catch (e) {
      _error = _err(e);
    }
    if (mounted) setState(() => _loading = false);
  }

  void _shift(int months) {
    _month = DateTime(_month.year, _month.month + months);
    _load();
  }

  bool get _isThisMonth => _month.year == _today.year && _month.month == _today.month;

  Future<void> _addExpense() async {
    final added = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _ExpenseSheet(repository: _repo, today: _today, month: _month),
    );
    if (added == true) _load();
  }

  Widget _line(String label, double amount, {bool minus = false, Key? key}) => Padding(
    key: key,
    padding: const EdgeInsets.symmetric(vertical: AppSpace.xs),
    child: Row(
      children: [
        Expanded(child: Text(label)),
        Text(
          '${minus ? '- ' : '+ '}${formatPeso(amount)}',
          style: TextStyle(fontWeight: FontWeight.w700, color: minus ? AppColors.error : AppColors.primaryText),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final b = _book;
    return Scaffold(
      backgroundColor: AppColors.primaryBackground,
      appBar: _bar(l10n.ftMoneyBook),
      floatingActionButton: TourTarget(
        id: 'money-add-expense',
        child: FloatingActionButton.extended(
          key: const Key('money-add-expense'),
          onPressed: _addExpense,
          icon: const Icon(Icons.add),
          label: Text(l10n.ftAddExpense),
        ),
      ),
      body: _loading
          ? Center(child: CircularProgressIndicator(color: AppColors.primaryGreen))
          : _body(onRefresh: _load, [
              TourTarget(
                id: 'money-month',
                child: Row(
                  children: [
                    IconButton(
                      tooltip: l10n.ftPrevMonth,
                      icon: const Icon(Icons.chevron_left),
                      onPressed: () => _shift(-1),
                    ),
                    Expanded(
                      child: Text(
                        '${_monthName(_month.month)} ${_month.year}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: AppTextSize.title),
                      ),
                    ),
                    IconButton(
                      tooltip: l10n.ftNextMonth,
                      icon: const Icon(Icons.chevron_right),
                      onPressed: _isThisMonth ? null : () => _shift(1),
                    ),
                  ],
                ),
              ),
              Text(l10n.ftMoneyBookHelp, style: context.text.bodySmall),
              const SizedBox(height: AppSpace.md),
              if (_error != null)
                _box(
                  child: Text(_error!, style: TextStyle(color: AppColors.error)),
                )
              else if (b != null)
                TourTarget(
                  id: 'money-summary',
                  child: _box(
                    key: const Key('money-summary'),
                    child: Column(
                      children: [
                        _line(l10n.ftOnlineSales(b.onlineOrders.toString()), b.onlineSales),
                        _line(l10n.ftWalkInSales(b.walkInCount.toString()), b.walkInSales),
                        _line(l10n.ftFees, b.fees, minus: true),
                        _line(l10n.ftSeat, b.seat, minus: true),
                        _line(l10n.ftExpenses, b.expenses, minus: true),
                        const Divider(),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                b.profit < 0 ? l10n.ftLoss : l10n.ftProfit,
                                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: AppTextSize.title),
                              ),
                            ),
                            TourTarget(
                              id: 'money-profit',
                              child: Text(
                                formatPeso(b.profit.abs()),
                                key: const Key('money-profit'),
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: AppTextSize.title,
                                  color: b.profit < 0 ? AppColors.error : AppColors.success,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              Text(
                l10n.ftExpenses,
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: AppTextSize.bodyLarge),
              ),
              const SizedBox(height: AppSpace.sm),
              if (_expenses.isEmpty) _box(child: Text(l10n.ftNoExpenses)),
              for (final e in _expenses)
                _box(
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(expenseCategoryLabel(e.category), style: const TextStyle(fontWeight: FontWeight.w700)),
                            Text(
                              [if (e.spentOn != null) _day(e.spentOn!), e.note].where((x) => x.isNotEmpty).join('  '),
                              style: context.text.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      Text(formatPeso(e.amount), style: const TextStyle(fontWeight: FontWeight.w700)),
                      IconButton(
                        tooltip: l10n.delete,
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () async {
                          try {
                            await _repo.deleteExpense(e.id);
                            _load();
                          } catch (err) {
                            if (context.mounted) _toast(context, _err(err));
                          }
                        },
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 72),
            ]),
    );
  }
}

class _ExpenseSheet extends StatefulWidget {
  const _ExpenseSheet({required this.repository, required this.today, required this.month});
  final FarmToolsRepository repository;
  final DateTime today;
  final DateTime month;

  @override
  State<_ExpenseSheet> createState() => _ExpenseSheetState();
}

class _ExpenseSheetState extends State<_ExpenseSheet> {
  String _category = 'seeds';
  final _amount = TextEditingController();
  final _note = TextEditingController();
  late DateTime _day;
  PickedImage? _photo;
  String? _error;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final t = widget.today;
    final m = widget.month;
    // In an earlier month the day starts on that month's last day.
    _day = (m.year == t.year && m.month == t.month)
        ? DateTime(t.year, t.month, t.day)
        : DateTime(m.year, m.month + 1, 0);
  }

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final amount = double.tryParse(_amount.text.trim()) ?? 0;
    if (amount <= 0) {
      setState(() => _error = l10n.ftAmount);
      return;
    }
    setState(() => _saving = true);
    try {
      await widget.repository.addExpense(
        category: _category,
        amount: amount,
        spentOn: _day,
        note: _note.text.trim(),
        photo: _photo?.bytes,
        photoName: _photo?.filename,
      );
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) setState(() => _error = _err(e));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpace.lg,
        AppSpace.lg,
        AppSpace.lg,
        MediaQuery.of(context).viewInsets.bottom + AppSpace.lg,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.ftAddExpense,
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: AppTextSize.title),
            ),
            const SizedBox(height: AppSpace.sm),
            Wrap(
              spacing: AppSpace.sm,
              runSpacing: AppSpace.xs,
              children: [
                for (final c in expenseCategories)
                  ChoiceChip(
                    key: Key('expense-cat-$c'),
                    label: Text(expenseCategoryLabel(c)),
                    selected: _category == c,
                    onSelected: (_) => setState(() => _category = c),
                  ),
              ],
            ),
            TextField(
              key: const Key('expense-amount'),
              controller: _amount,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(labelText: l10n.ftAmount),
            ),
            TextField(
              controller: _note,
              decoration: InputDecoration(labelText: l10n.ftNoteOptional),
            ),
            const SizedBox(height: AppSpace.sm),
            Wrap(
              spacing: AppSpace.sm,
              runSpacing: AppSpace.sm,
              children: [
                OutlinedButton.icon(
                  icon: const Icon(Icons.event_outlined),
                  label: Text(l10n.ftDay(_day.toString().substring(0, 10))),
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _day,
                      firstDate: DateTime(2020),
                      lastDate: widget.today,
                    );
                    if (picked != null) setState(() => _day = picked);
                  },
                ),
                OutlinedButton.icon(
                  icon: Icon(_photo == null ? Icons.photo_camera_outlined : Icons.check),
                  label: Text(_photo == null ? l10n.ftReceiptPhoto : l10n.ftPhotoAdded),
                  onPressed: () async {
                    final picked = await AppImagePicker.pick(source: ImageSource.camera);
                    if (picked != null && mounted) setState(() => _photo = picked);
                  },
                ),
              ],
            ),
            if (_error != null) ...[
              const SizedBox(height: AppSpace.sm),
              Text(_error!, style: TextStyle(color: AppColors.error)),
            ],
            const SizedBox(height: AppSpace.md),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                key: const Key('expense-save'),
                onPressed: _saving ? null : _save,
                style: ElevatedButton.styleFrom(foregroundColor: AppColors.onPrimary),
                child: Text(l10n.save),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
