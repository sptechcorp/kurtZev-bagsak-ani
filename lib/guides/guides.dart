import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../localization/l10n.dart';
import '../repositories/managed_repository.dart';
import '../screens/home/home_screen.dart';
import '../screens/seller/farm_tools_screens.dart';
import '../screens/seller/managed_screen.dart';
import '../screens/seller/seller_dashboard_screen.dart';
import '../screens/simple/quick_sell_screen.dart';
import '../services/auth_provider.dart';
import '../services/product_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import 'guide_overlay.dart';
import 'guide_progress.dart';

/// Asks the buyer home to show its Home tab (a guide starts there).
final ValueNotifier<int> guideShowHome = ValueNotifier<int>(0);

Widget _rows(List<String> rows, {String? button}) => Builder(
      builder: (context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        for (final r in rows)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpace.xs),
            child: Text(r, style: const TextStyle(fontSize: AppTextSize.bodyLarge)),
          ),
        if (button != null)
          Container(
            margin: const EdgeInsets.only(top: AppSpace.xs),
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.lg, vertical: AppSpace.sm),
            decoration: BoxDecoration(color: AppColors.primaryGreen, borderRadius: BorderRadius.circular(AppRadius.pill)),
            child: Text(button, style: TextStyle(color: AppColors.onPrimary, fontWeight: FontWeight.w700)),
          ),
      ]),
    );

Widget _choices(List<String> rows) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      for (var i = 0; i < rows.length; i++)
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpace.xs),
          child: Row(children: [
            Icon(i == 0 ? Icons.radio_button_checked : Icons.radio_button_off, color: AppColors.primaryGreen),
            const SizedBox(width: AppSpace.sm),
            Expanded(child: Text(rows[i], style: const TextStyle(fontSize: AppTextSize.bodyLarge))),
          ]),
        ),
    ]);

void _push(NavigatorState nav, Widget screen) {
  // Not awaited: the route stays open while the guide explains it.
  nav.push(MaterialPageRoute<void>(builder: (_) => screen));
}

/// The routes the guides call "home", put here by the screens themselves while
/// they are open ('buyer' = the market home, 'dashboard' = the farmer's).
final Map<String, Route<dynamic>> guideHomeRoutes = {};

/// A screen a guide can go back to. The guide reuses the open one instead of
/// popping to the first route, which is the Sell/Buy chooser in this app.
mixin GuideHome<T extends StatefulWidget> on State<T> {
  String get guideHomeKey;
  Route<dynamic>? _guideRoute;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final r = ModalRoute.of(context);
    if (r != null && r != _guideRoute) {
      _guideRoute = r;
      guideHomeRoutes[guideHomeKey] = r;
    }
  }

  @override
  void dispose() {
    if (guideHomeRoutes[guideHomeKey] == _guideRoute) guideHomeRoutes.remove(guideHomeKey);
    super.dispose();
  }
}

/// Shows the guide's home: back to it when it is open below, else opened fresh.
void _openHome(NavigatorState nav, String key, Widget Function() screen) {
  final r = guideHomeRoutes[key];
  if (r != null && r.isActive && r.navigator == nav) {
    nav.popUntil((x) => x == r);
  } else {
    nav.popUntil((x) => x.isFirst);
    _push(nav, screen());
  }
  if (key == 'buyer') guideShowHome.value++;
}

/// Every guide in the app. Screens can be swapped in tests.
class GuideCatalog {
  GuideCatalog({
    Widget Function()? walkIn,
    Widget Function()? moneyBook,
    Widget Function()? buyerHome,
    Widget Function()? dashboard,
    Widget Function()? quickSell,
    Widget Function()? managed,
    Widget Function(int productId)? stock,
    Future<int?> Function()? firstProductId,
  })  : walkIn = walkIn ?? (() => const WalkInSaleScreen()),
        buyerHome = buyerHome ?? (() => const HomeScreen()),
        dashboard = dashboard ?? (() => const SellerDashboardScreen()),
        moneyBook = moneyBook ?? (() => const MoneyBookScreen()),
        quickSell = quickSell ?? (() => const QuickSellScreen()),
        managed = managed ?? (() => const ManagedScreen()),
        stock = stock ?? ((id) => StockHistoryScreen(productId: id)),
        firstProductId = firstProductId ?? _firstProductId;

  final Widget Function() walkIn;
  final Widget Function() buyerHome;
  final Widget Function() dashboard;
  final Widget Function() moneyBook;
  final Widget Function() quickSell;
  final Widget Function() managed;
  final Widget Function(int productId) stock;
  final Future<int?> Function() firstProductId;

  static Future<int?> _firstProductId() async {
    try {
      final all = await productService.getMyProducts();
      for (final p in all) {
        if (!p.isPreorder) return p.id;
      }
    } catch (_) {}
    return null;
  }

  Guide get buyerOrder => Guide(
        id: 'buyer_order',
        role: 'buyer',
        title: () => l10n.guideBuyerOrderTitle,
        icon: Icons.shopping_basket_outlined,
        steps: [
          GuideStep(clipId: 'guide.buy.1', text: () => l10n.gBuy1, target: 'buyer-search', screen: 'home', open: (nav) => _openHome(nav, 'buyer', buyerHome)),
          GuideStep(
            clipId: 'guide.buy.2',
            text: () => l10n.gBuy2,
            target: 'buyer-first-product',
            fallback: const ['buyer-products', 'buyer-search'],
            screen: 'home',
            example: (_) => _rows(['Tomato  ₱66 / kg', l10n.stockAvailable('10', 'kg')]),
          ),
          GuideStep(
            clipId: 'guide.buy.3',
            text: () => l10n.gBuy3,
            target: 'buyer-cart',
            screen: 'home',
            example: (_) => _rows(['Tomato 2 kg  ₱132'], button: l10n.checkout),
          ),
          GuideStep(
            clipId: 'guide.buy.4',
            text: () => l10n.gBuy4,
            target: 'buyer-cart',
            keepExample: true,
            screen: 'home',
            example: (_) => _choices([l10n.cfPickupFree, l10n.cfDeliveryDay('Sat', '₱72'), l10n.cfAsap('₱120')]),
          ),
          GuideStep(
            clipId: 'guide.buy.5',
            text: () => l10n.gBuy5,
            target: 'nav-orders',
            keepExample: true,
            screen: 'home',
            irreversible: true,
            example: (_) => _rows([l10n.cfWaitingTitle], button: l10n.cfPayNow('₱204')),
          ),
          GuideStep(clipId: 'guide.buy.6', text: () => l10n.gBuy6, target: 'nav-orders', screen: 'home'),
        ],
      );

  Guide get farmerQuickSell => Guide(
        id: 'farmer_quick_sell',
        role: 'farmer',
        title: () => l10n.guideQuickSellTitle,
        icon: Icons.photo_camera_outlined,
        steps: [
          GuideStep(
            clipId: 'guide.qs.1',
            text: () => l10n.gQs1,
            target: 'quick-sell-main',
            screen: 'quick_sell',
            open: (nav) => _push(nav, quickSell()),
          ),
          GuideStep(
            clipId: 'guide.qs.2',
            text: () => l10n.gQs2,
            target: 'quick-sell-main',
            keepExample: true,
            screen: 'quick_sell',
            example: (_) => _rows(['Tomato', '20 kg']),
          ),
          GuideStep(
            clipId: 'guide.qs.3',
            text: () => l10n.gQs3,
            target: 'quick-sell-main',
            keepExample: true,
            screen: 'quick_sell',
            example: (_) => _rows(['₱66 / kg']),
          ),
          GuideStep(
            clipId: 'guide.qs.4',
            text: () => l10n.gQs4,
            target: 'quick-sell-main',
            keepExample: true,
            screen: 'quick_sell',
            irreversible: true,
            example: (_) => _rows(const [], button: 'Post'),
          ),
        ],
      );

  Guide get farmerDeliveries => Guide(
        id: 'farmer_deliveries',
        role: 'own_vehicle',
        title: () => l10n.guideDeliveriesTitle,
        icon: Icons.local_shipping_outlined,
        steps: [
          GuideStep(clipId: 'guide.del.1', text: () => l10n.gDel1, target: 'nav-notifications', fallback: const ['my-deliveries'], screen: 'dashboard', open: (nav) => _openHome(nav, 'dashboard', dashboard)),
          GuideStep(
            clipId: 'guide.del.2',
            text: () => l10n.gDel2,
            target: 'my-deliveries',
            screen: 'dashboard',
            example: (_) => _rows([l10n.cfMyDeliveriesHelp], button: l10n.cfMyDeliveries),
          ),
          GuideStep(
            clipId: 'guide.del.3',
            text: () => l10n.gDel3,
            target: 'my-deliveries',
            keepExample: true,
            screen: 'dashboard',
            irreversible: true,
            example: (_) => _rows(['Tomato 3 kg  ·  Jaro  ·  ₱120'], button: 'Accept'),
          ),
          GuideStep(clipId: 'guide.del.4', text: () => l10n.gDel4, target: 'my-deliveries', screen: 'dashboard'),
        ],
      );

  Guide get farmerWalkIn => Guide(
        id: 'farmer_walk_in',
        role: 'farmer',
        title: () => l10n.guideWalkInTitle,
        icon: Icons.point_of_sale_outlined,
        steps: [
          GuideStep(clipId: 'guide.walk.1', text: () => l10n.gWalk1, target: 'walkin-help', screen: 'walk_in', open: (nav) => _push(nav, walkIn())),
          GuideStep(
            clipId: 'guide.walk.2',
            text: () => l10n.gWalk2,
            target: 'walkin-first-product',
            fallback: const ['walkin-products'],
            screen: 'walk_in',
            example: (_) => _rows(['Tomato', l10n.stockAvailable('10', 'kg')]),
          ),
          GuideStep(
            clipId: 'guide.walk.3',
            text: () => l10n.gWalk3,
            target: 'walkin-products',
            keepExample: true,
            screen: 'walk_in',
            irreversible: true,
            example: (_) => _rows(['Tomato: 2 kg x ₱66', l10n.ftTotal('₱132')], button: l10n.ftRecordSale),
          ),
          GuideStep(
            clipId: 'guide.walk.4',
            text: () => l10n.gWalk4,
            target: 'walkin-month',
            keepExample: true,
            screen: 'walk_in',
            example: (_) => _rows([l10n.ftCopyReceipt, l10n.ftTextReceipt]),
          ),
          GuideStep(clipId: 'guide.walk.5', text: () => l10n.gWalk5, target: 'walkin-month', screen: 'walk_in'),
        ],
      );

  Guide get farmerSpoiled => Guide(
        id: 'farmer_spoiled',
        role: 'farmer',
        title: () => l10n.guideSpoiledTitle,
        icon: Icons.delete_sweep_outlined,
        steps: [
          GuideStep(
            clipId: 'guide.sp.1',
            text: () => l10n.gSp1,
            target: 'stock-now',
            screen: 'stock',
            open: (nav) async {
              final id = await firstProductId();
              if (id != null) _push(nav, stock(id));
            },
            example: (_) => _rows([l10n.ftStockNow('10', 'kg')]),
          ),
          GuideStep(
            clipId: 'guide.sp.2',
            text: () => l10n.gSp2,
            target: 'stock-spoiled',
            screen: 'stock',
            example: (_) => _rows(const [], button: l10n.ftRecordSpoiled),
          ),
          GuideStep(
            clipId: 'guide.sp.3',
            text: () => l10n.gSp3,
            target: 'stock-correct',
            screen: 'stock',
            example: (_) => _rows(const [], button: l10n.ftCorrectCount),
          ),
          GuideStep(
            clipId: 'guide.sp.4',
            text: () => l10n.gSp4,
            target: 'stock-history',
            screen: 'stock',
            example: (_) => _rows(['-3  ${l10n.ftReasonSpoiled}', '"bruised"']),
          ),
        ],
      );

  Guide get farmerMoneyBook => Guide(
        id: 'farmer_money_book',
        role: 'farmer',
        title: () => l10n.guideMoneyBookTitle,
        icon: Icons.menu_book_outlined,
        steps: [
          GuideStep(
            clipId: 'guide.mb.1',
            text: () => l10n.gMb1,
            target: 'money-summary',
            screen: 'money',
            open: (nav) => _push(nav, moneyBook()),
            example: (_) => _rows(['+ ₱1,000', '+ ₱300', '- ₱100', '- ₱300', '- ₱200']),
          ),
          GuideStep(clipId: 'guide.mb.2', text: () => l10n.gMb2, target: 'money-profit', screen: 'money', example: (_) => _rows(['₱700'])),
          GuideStep(clipId: 'guide.mb.3', text: () => l10n.gMb3, target: 'money-add-expense', screen: 'money'),
          GuideStep(clipId: 'guide.mb.4', text: () => l10n.gMb4, target: 'money-month', screen: 'money'),
        ],
      );

  /// Managed by SmartPath: its own group, listed only while BagsakAni has the
  /// service on (so it never re-opens the farmer's first-visit card).
  Guide get farmerManaged => Guide(
        id: 'farmer_managed',
        role: 'managed',
        title: () => l10n.guideManagedTitle,
        icon: Icons.support_agent_outlined,
        steps: [
          GuideStep(
            clipId: 'guide.mg.1',
            text: () => l10n.gMg1,
            target: 'managed-plans',
            screen: 'managed',
            open: (nav) => _push(nav, managed()),
            example: (_) => _choices([l10n.mgPlanPost, l10n.mgPlanRun]),
          ),
          GuideStep(
            clipId: 'guide.mg.2',
            text: () => l10n.gMg2,
            target: 'managed-start',
            screen: 'managed',
            irreversible: true,
            example: (_) => _rows([l10n.mgConsent], button: l10n.mgStart),
          ),
          GuideStep(
            clipId: 'guide.mg.3',
            text: () => l10n.gMg3,
            target: 'managed-send',
            screen: 'managed',
            example: (_) => _rows(['Tomato, ₱66/kg, 20 kg'], button: l10n.mgSend),
          ),
          GuideStep(
            clipId: 'guide.mg.4',
            text: () => l10n.gMg4,
            target: 'managed-waiting',
            screen: 'managed',
            example: (_) => _rows(['Tomato: ₱60 -> ₱90'], button: l10n.mgApprove),
          ),
          GuideStep(
            clipId: 'guide.mg.5',
            text: () => l10n.gMg5,
            target: 'managed-done',
            screen: 'managed',
            example: (_) => _rows([l10n.mgDoneBy('Ana')]),
          ),
        ],
      );

  List<Guide> get all => [
        buyerOrder,
        farmerQuickSell,
        farmerWalkIn,
        farmerSpoiled,
        farmerMoneyBook,
        farmerDeliveries,
        if (managedServiceOn.value) farmerManaged,
      ];

  List<Guide> forRole(String role) => all.where((g) => g.role == role).toList();

  Guide? byId(String id) {
    for (final g in all) {
      if (g.id == id) return g;
    }
    return null;
  }
}

String roleTitle(String role) => switch (role) {
      'buyer' => l10n.guideForBuyers,
      'own_vehicle' => l10n.guideForOwnVehicle,
      'managed' => l10n.guideForManaged,
      _ => l10n.guideForFarmers,
    };

/// The first-visit card: "New here? Show me how (2 minutes)" / "Later". Never forced.
class GuideOfferCard extends StatefulWidget {
  const GuideOfferCard({super.key, required this.role, this.catalog, this.progress});

  final String role;
  final GuideCatalog? catalog;
  final GuideProgress? progress;

  @override
  State<GuideOfferCard> createState() => _GuideOfferCardState();
}

class _GuideOfferCardState extends State<GuideOfferCard> {
  GuideProgress get _p => widget.progress ?? guideProgress;
  late final GuideCatalog _catalog = widget.catalog ?? GuideCatalog();

  @override
  void initState() {
    super.initState();
    if (!_p.loaded) _p.load();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _p,
      builder: (context, _) {
        final guides = _catalog.forRole(widget.role);
        if (guides.isEmpty || !_p.shouldOffer(widget.role, guides.map((g) => g.id))) {
          return const SizedBox.shrink();
        }
        return Container(
          key: Key('guide-offer-${widget.role}'),
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: AppSpace.md),
          padding: const EdgeInsets.all(AppSpace.lg),
          decoration: BoxDecoration(
            color: AppColors.elevatedSurface,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: AppColors.primaryGreen.withValues(alpha: 0.25)),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Container(
                padding: const EdgeInsets.all(AppSpace.sm),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Icon(Icons.school_outlined, color: AppColors.primaryGreen),
              ),
              const SizedBox(width: AppSpace.md),
              Expanded(
                child: Text(
                  l10n.guideNewHere,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: AppTextSize.bodyLarge,
                    color: AppColors.primaryText,
                  ),
                ),
              ),
            ]),
            const SizedBox(height: AppSpace.md),
            Wrap(spacing: AppSpace.sm, runSpacing: AppSpace.xs, children: [
              ElevatedButton(
                key: Key('guide-offer-start-${widget.role}'),
                onPressed: () => startGuide(context, guides.first, progress: _p),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryGreen,
                  foregroundColor: AppColors.onPrimary,
                ),
                child: Text(l10n.guideShowMe),
              ),
              TextButton(
                key: Key('guide-offer-later-${widget.role}'),
                onPressed: () => _p.markLater(widget.role),
                style: TextButton.styleFrom(foregroundColor: AppColors.secondaryText),
                child: Text(l10n.guideLater),
              ),
            ]),
          ]),
        );
      },
    );
  }
}

/// Settings > How it works: every guide for this person, with a tick when finished.
class HowItWorksScreen extends StatefulWidget {
  const HowItWorksScreen({super.key, this.catalog, this.progress, this.isSeller});

  final GuideCatalog? catalog;
  final GuideProgress? progress;
  final bool? isSeller;

  @override
  State<HowItWorksScreen> createState() => _HowItWorksScreenState();
}

class _HowItWorksScreenState extends State<HowItWorksScreen> {
  GuideProgress get _p => widget.progress ?? guideProgress;
  late final GuideCatalog _catalog = widget.catalog ?? GuideCatalog();

  @override
  void initState() {
    super.initState();
    if (!_p.loaded) _p.load();
  }

  @override
  Widget build(BuildContext context) {
    final seller = widget.isSeller ?? context.select<AuthProvider?, bool>((a) => a?.isSeller ?? false);
    final roles = [
      'buyer',
      if (seller) 'farmer',
      if (seller) 'own_vehicle',
      if (seller && managedServiceOn.value) 'managed',
    ];
    return Scaffold(
      backgroundColor: AppColors.primaryBackground,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.primaryGreen,
        elevation: 0,
        title: Text(l10n.guideHowItWorks, style: const TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: ListenableBuilder(
        listenable: _p,
        builder: (context, _) => Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(padding: const EdgeInsets.all(AppSpace.lg), children: [
              Text(l10n.guideHowItWorksHelp, style: context.text.bodyMedium),
              for (final role in roles) ...[
                const SizedBox(height: AppSpace.lg),
                Text(roleTitle(role), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: AppTextSize.title)),
                const SizedBox(height: AppSpace.sm),
                for (final g in _catalog.forRole(role)) _tile(g),
              ],
            ]),
          ),
        ),
      ),
    );
  }

  Widget _tile(Guide g) {
    final finished = _p.done.contains(g.id);
    return Card(
      key: Key('how-${g.id}'),
      margin: const EdgeInsets.only(bottom: AppSpace.sm),
      child: ListTile(
        minVerticalPadding: AppSpace.md,
        leading: Container(
          padding: const EdgeInsets.all(AppSpace.sm),
          decoration: BoxDecoration(
            color: finished ? AppColors.successSoft : AppColors.elevatedSurface,
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: Icon(g.icon, color: AppColors.primaryGreen, size: 26),
        ),
        title: Text(
          g.title(),
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: AppTextSize.bodyLarge,
            color: AppColors.primaryText,
          ),
        ),
        subtitle: finished
            ? Text(
                l10n.guideFinished,
                style: TextStyle(color: AppColors.success, fontWeight: FontWeight.w600),
              )
            : null,
        trailing: finished
            ? Icon(Icons.check_circle_rounded, color: AppColors.success, semanticLabel: l10n.guideFinished)
            : Icon(Icons.play_circle_outline_rounded, color: AppColors.primaryGreen),
        onTap: () => startGuide(context, g, progress: _p),
      ),
    );
  }
}
