import 'package:url_launcher/url_launcher.dart';

import '../../guides/tour_target.dart';
import '../../widgets/farmer_owes_card.dart';
import '../../widgets/managed_card.dart';
import '../../widgets/order_delivery_card.dart';
import '../../widgets/no_break_text.dart';
import 'seller_tools_screen.dart';
import 'seller_agreement_screen.dart';
import 'seller_statements_screen.dart';
import '../../services/seller_finance_service.dart';
import '../../utils/seller_agreement_gate.dart';
import 'package:flutter/material.dart';
import '../../config/feature_flags.dart';

import '../../services/read_aloud/read_aloud_service.dart';
import '../../widgets/read_aloud_button.dart';
import 'package:flutter/scheduler.dart';
import 'package:provider/provider.dart';

import '../../services/subscription_service.dart';
import '../../services/auth_provider.dart';
import '../../services/api_service.dart';
import '../../services/notification_service.dart';
import '../home/notification_screen.dart';
import 'product_repository_screen.dart';
import 'seller_add_product_screen.dart';
import 'seller_order_detail_screen.dart' as detail;
import 'seller_orders_screen.dart';
import 'seller_product_screen.dart';
import 'seller_navigation.dart';
import '../../guides/guides.dart';
import 'seller_shop_map_screen.dart';
import 'seller_store_screen.dart';
import 'seller_profile_screen.dart';
import 'seller_subscription_screen.dart';
import 'seller_edit_product_screen.dart';
import '../chat/conversations_screen.dart';
import '../../models/address.dart';
import '../../models/geo_point.dart';
import '../../models/order.dart' show Order, OrderProgress;
import '../../models/review.dart';
import '../../services/product_service.dart';
import '../../services/review_service.dart';
import '../../widgets/responsive_layout.dart';
import '../../widgets/star_rating.dart';
import '../reviews/seller_reviews_screen.dart';
import 'package:bagsak_ani/widgets/app_snackbar.dart';
import '../../theme/app_colors.dart';
import '../../widgets/skeleton/skeleton_layouts.dart';
import '../../widgets/motion.dart';

import 'package:bagsak_ani/theme/app_tokens.dart';
import 'package:bagsak_ani/utils/peso.dart';
import 'package:bagsak_ani/utils/dates.dart';
import 'package:bagsak_ani/widgets/ai_assistant_button.dart';
import 'package:bagsak_ani/widgets/confirm_dialog.dart';
import 'package:bagsak_ani/widgets/section_header.dart';
import 'package:bagsak_ani/utils/error_text.dart';
import 'package:bagsak_ani/localization/l10n.dart';
import '../../widgets/start_home_button.dart';
import '../../widgets/pickup_point_notice.dart';
class SellerDashboardScreen extends StatefulWidget {
  const SellerDashboardScreen({super.key});

  @override
  State<SellerDashboardScreen> createState() => _SellerDashboardScreenState();
}

class _SellerDashboardScreenState extends State<SellerDashboardScreen> with GuideHome {
  @override
  String get guideHomeKey => 'dashboard';

  final SubscriptionService _subService = subscriptionService;
  final ProductRepository _productRepo = ProductRepository.instance;

  List<Map<String, dynamic>> _recentOrders = [];
  bool _isLoadingOrders = false;

  // Set when the last load failed, so a failure shows as "—" and a
  // Try again, never as ₱0 or "No orders yet".
  bool _ordersFailed = false;
  bool _reviewsFailed = false;
  double _totalSales = 0.0;
  int _activeOrdersCount = 0;

  // Buyer feedback for this shop.
  SellerRatingSummary _ratingSummary = const SellerRatingSummary();
  List<Review> _recentReviews = [];
  int? _myShopSellerId;
  bool _isLoadingReviews = false;

  // True when the current Seller Agreement still has to be accepted.
  bool _agreementRequired = false;

  @override
  void initState() {
    super.initState();
    _subService.addListener(_onStateChanged);
    _productRepo.addListener(_onStateChanged);
    _productRepo.fetchProducts();
    _fetchSellerOrders();
    _fetchShopReviews();
    _checkAgreement();
  }

  Future<void> _checkAgreement() async {
    try {
      final status = await sellerFinanceService.agreementStatus();
      if (mounted) setState(() => _agreementRequired = status.acceptanceRequired);
    } catch (_) {
      // The server still refuses selling actions; only the banner is skipped.
    }
  }

  Future<void> _openAgreement(BuildContext context) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const SellerAgreementScreen()),
    );
    _checkAgreement();
  }

  void _openStatements(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const SellerStatementsScreen()),
    );
  }

  /// Shown until the seller accepts the current Seller Agreement.
  Widget _buildAgreementBanner(BuildContext context) {
    if (!_agreementRequired) return const SizedBox.shrink();
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpace.md),
      padding: const EdgeInsets.all(AppSpace.lg),
      decoration: BoxDecoration(
        color: AppColors.warningSoft,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.warning),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(Icons.gavel_rounded, color: AppColors.warning),
            const SizedBox(width: AppSpace.sm),
            Expanded(child: Text(l10n.agreementRequiredTitle, style: context.text.titleMedium)),
          ]),
          const SizedBox(height: AppSpace.xs),
          Text(l10n.agreementRequiredMessage, style: context.text.bodyMedium),
          const SizedBox(height: AppSpace.sm),
          ElevatedButton.icon(
            onPressed: () => _openAgreement(context),
            icon: const Icon(Icons.description_outlined),
            label: Text(l10n.agreementReadNow),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _subService.removeListener(_onStateChanged);
    _productRepo.removeListener(_onStateChanged);
    super.dispose();
  }

  void _onStateChanged() {
    if (!mounted) return;
    // A screen pushed on top (e.g. the product list) can reload the shared
    // repository from its initState, mid-build; rebuild after that frame.
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() {});
      });
      return;
    }
    setState(() {});
  }

  Future<void> _fetchSellerOrders() async {
    if (!mounted) return;
    setState(() => _isLoadingOrders = true);

    try {
      final response = await apiService.get('/api/orders/seller/');
      if (response is List) {
        double sales = 0.0;
        int active = 0;
        final List<Map<String, dynamic>> list = [];

        for (var item in response) {
          if (item is Map<String, dynamic>) {
            list.add(item);
            final total = double.tryParse(item['total_amount']?.toString() ?? '0') ?? 0.0;
            final status = item['status']?.toString().toUpperCase() ?? '';
            if (status == 'COMPLETED') {
              sales += total;
            } else if (status != 'CANCELLED') {
              active++;
            }
          }
        }

        if (mounted) {
          setState(() {
            _recentOrders = list;
            _totalSales = sales;
            _activeOrdersCount = active;
            _isLoadingOrders = false;
            _ordersFailed = false;
          });
        }
        return;
      }
    } catch (e) {
      debugPrint('Error loading seller dashboard orders: $e');
    }

    if (mounted) {
      setState(() {
        _isLoadingOrders = false;
        _ordersFailed = true;
      });
    }
  }

  /// GET /api/reviews/my-shop/ - overall rating plus the latest buyer reviews.
  Future<void> _fetchShopReviews() async {
    if (!mounted) return;
    setState(() => _isLoadingReviews = true);

    try {
      final result = await reviewService.getMyShopReviews(limit: 3);
      if (mounted) {
        setState(() {
          _ratingSummary = result.summary;
          _recentReviews = result.reviews;
          _myShopSellerId = result.sellerId > 0 ? result.sellerId : _myShopSellerId;
          _isLoadingReviews = false;
          _reviewsFailed = false;
        });
      }
      return;
    } catch (e) {
      debugPrint('Error loading seller shop reviews: $e');
    }

    if (mounted) {
      setState(() {
        _isLoadingReviews = false;
        _reviewsFailed = true;
      });
    }
  }

  /// Pull-to-refresh: orders, products and reviews reload side by side.
  Future<void> _refreshAll() async {
    await Future.wait([
      _fetchSellerOrders(),
      _productRepo.fetchProducts(),
      _fetchShopReviews(),
    ]);
  }

  /// The seller's product list (search, edit, delete, stock). Products is
  /// not a bottom-nav tab, so this is how sellers reach it from here.
  Future<void> _goToProducts(BuildContext context) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const SellerProductScreen()),
    );
    // The product count may have changed while the list was open.
    _productRepo.fetchProducts();
  }

  void _handleAddProduct(BuildContext context) async {
    if (!await SellerAgreementGate.ensureAccepted(context)) {
      _checkAgreement();
      return;
    }
    if (!context.mounted) return;
    _checkAgreement();
    final currentCount = _productRepo.activeCount;
    if (!_subService.canAddProduct(currentCount)) {
      final plan = _subService.effectivePlan;
      showDialog(
        context: context,
        builder: (dialogCtx) => AlertDialog(
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
          title: Text(
            l10n.productLimitReached,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: AppColors.primaryGreen,
            ),
          ),
          content: Text(
            l10n.youVeReachedTheActiveProduct(_subService.productLimit, plan.name),
            style: context.text.bodyMedium,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogCtx),
              child: Text(l10n.cancel, style: TextStyle(color: AppColors.secondaryText)),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogCtx);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const SellerSubscriptionScreen(),
                  ),
                );
              },
              child: Text(l10n.viewPlans2),
            ),
          ],
        ),
      );
      return;
    }

    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const SellerAddProductScreen(),
      ),
    );

    if (result != null) {
      _productRepo.fetchProducts();
      _fetchSellerOrders();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveLayout(
      desktop: (context, constraints) => _buildDesktopLayout(context),
      tablet: (context, constraints) => _buildTabletLayout(context),
      mobile: (context, constraints) => _buildMobileLayout(context),
    );
  }

  // ============================================================
  // DESKTOP LAYOUT
  // ============================================================

  Widget _buildDesktopLayout(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryBackground,
      body: SafeArea(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // SIDEBAR
            _buildSidebar(context),
            VerticalDivider(width: 1, thickness: 1, color: AppColors.border),

            // MAIN CONTENT
            Expanded(
              child: Column(
                children: [
                  _buildDesktopTopBar(context),
                  Divider(height: 1, thickness: 1, color: AppColors.border),
                  Expanded(
                    child: RefreshIndicator(
                      color: AppColors.primaryGreen,
                      onRefresh: _refreshAll,
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.symmetric(horizontal: AppSpace.xxl, vertical: AppSpace.xl),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 1350),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildAgreementBanner(context),
_buildWelcomeCard(context),
              const GuideOfferCard(role: 'farmer'),
              // Once: "Check your pickup point" (owner 2026-12-10).
              const PickupPointNotice(),
                                const SizedBox(height: AppSpace.xl),
                                _buildResponsiveStats(isDesktop: true),
                                const SizedBox(height: AppSpace.xl),
                                const FarmerOwesCard(),
                                const ManagedCard(),
                                _myDeliveries(),
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // LEFT DASHBOARD COLUMN
                                    Expanded(
                                      flex: 3,
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          _buildBagsakPresyoSection(context),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: AppSpace.xl),
                                    // RIGHT DASHBOARD COLUMN (RECENT ORDERS)
                                    Expanded(
                                      flex: 2,
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          _buildRecentOrdersHeader(context),
                                          const SizedBox(height: AppSpace.md),
                                          _buildRecentOrdersSection(context),
                                          const SizedBox(height: AppSpace.xl),
                                          _buildShopReviewsSection(context),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: const AiAssistantButton(sellerMode: true),
    );
  }

  // ============================================================
  // TABLET LAYOUT
  // ============================================================

  Widget _buildTabletLayout(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryBackground,
      body: SafeArea(
        child: Column(
          children: [
            _buildDesktopTopBar(context),
            Divider(height: 1, color: AppColors.border),
            Expanded(
              child: RefreshIndicator(
                color: AppColors.primaryGreen,
                onRefresh: _refreshAll,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(AppSpace.xl, AppSpace.xl, AppSpace.xl, 96),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 960),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildAgreementBanner(context),
_buildWelcomeCard(context),
              const GuideOfferCard(role: 'farmer'),
              // Once: "Check your pickup point" (owner 2026-12-10).
              const PickupPointNotice(),
                          const SizedBox(height: AppSpace.xl),
                          _buildResponsiveStats(),
                          const SizedBox(height: AppSpace.lg),
                          const FarmerOwesCard(),
                          const ManagedCard(),
                          _myDeliveries(),
                          _buildBagsakPresyoSection(context),
                          const SizedBox(height: AppSpace.xl),
                          _buildRecentOrdersHeader(context),
                          const SizedBox(height: AppSpace.md),
                          _buildRecentOrdersSection(context),
                          const SizedBox(height: AppSpace.xl),
                          _buildShopReviewsSection(context),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNavBar(context),
    );
  }

  // ============================================================
  // MOBILE LAYOUT
  // ============================================================

  Widget _buildMobileLayout(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryBackground,
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primaryGreen,
          onRefresh: _refreshAll,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            // The Scaffold already lays the body out above the bottom bar;
            // the extra bottom space lets the last section scroll clear of
            // it instead of ending flush against the bar.
            padding: const EdgeInsets.fromLTRB(
              AppSpace.lg, AppSpace.md, AppSpace.lg, 76, // room above the Anita button
            ),
            children: [
              // Most-used first: who you are and your store, then numbers and
              // details further down.
              _buildHeader(context),
              const SizedBox(height: AppSpace.md),
              _buildAgreementBanner(context),
_buildWelcomeCard(context),
              const GuideOfferCard(role: 'farmer'),
              // Once: "Check your pickup point" (owner 2026-12-10).
              const PickupPointNotice(),
              const SizedBox(height: AppSpace.md),
              // Listing a harvest is the main job, so it is one tap away
              // here, not only on the Products screen.
              SizedBox(
                width: double.infinity,
                child: PressScale(child: ElevatedButton.icon(
                  onPressed: () => _handleAddProduct(context),
                  icon: const Icon(Icons.add_rounded),
                  label: Text(l10n.addProduct2),
                )),
              ),
              const SizedBox(height: AppSpace.md),
              _buildStatsRow(),
              const SizedBox(height: AppSpace.lg),
              // What he owes from cash sales and his delivery month, where he looks every day.
              const FarmerOwesCard(),
              const ManagedCard(),
              // Own-vehicle seat: his deliveries to accept live on the BagsakAni Delivery website.
              _myDeliveries(),
              _buildBagsakPresyoSection(context),
              _buildRecentOrdersHeader(context),
              SizedBox(height: AppSpace.xs),
              _buildRecentOrdersSection(context),
              SizedBox(height: AppSpace.lg),
              _buildShopReviewsSection(context),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomNavBar(context),
    );
  }

  // ============================================================
  // SIDEBAR NAVIGATION FOR DESKTOP
  // ============================================================

  Widget _buildSidebar(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final shopName = auth.shopName;

    return Container(
      width: 260,
      color: AppColors.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // BRANDING HEADER
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpace.xl, AppSpace.xl, AppSpace.xl, AppSpace.lg),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: AppColors.primaryGreen,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: Icon(
                    Icons.eco_rounded,
                    color: AppColors.onPrimary,
                    size: 24,
                  ),
                ),
                SizedBox(width: AppSpace.md),
                Expanded(child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'BagsakAni',
                      style: context.text.titleLarge!.copyWith(color: AppColors.primaryGreen),
                    ),
                    Text(
                      l10n.sellerMode,
                      style: TextStyle(
                        fontSize: AppTextSize.body,
                        color: AppColors.secondaryText,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                )),
              ],
            ),
          ),

          // SHOP INFO CHIP
          Container(
            margin: const EdgeInsets.symmetric(horizontal: AppSpace.lg, vertical: AppSpace.sm),
            padding: const EdgeInsets.all(AppSpace.md),
            decoration: BoxDecoration(
              color: AppColors.elevatedSurface,
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: AppColors.elevatedSurface,
                  child: Icon(Icons.storefront_rounded, size: 18, color: AppColors.primaryGreen),
                ),
                SizedBox(width: AppSpace.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        shopName,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: AppTextSize.body,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryText,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: AppSpace.md),
          Divider(height: 1, color: AppColors.border),
          SizedBox(height: AppSpace.md),

          // MENU ITEMS
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.md),
              children: [
                _sidebarItem(
                  icon: Icons.inventory_2_rounded,
                  label: l10n.simpleHomeHarvest,
                  isActive: true,
                  onTap: () {},
                ),
                _sidebarItem(
                  icon: Icons.inventory_2_outlined,
                  label: l10n.myProducts,
                  badge: '${_productRepo.count}',
                  onTap: () => _goToProducts(context),
                ),
                _sidebarItem(
                  icon: Icons.add_circle_outline_rounded,
                  label: l10n.addProduct,
                  onTap: () => _handleAddProduct(context),
                ),
                _sidebarItem(
                  icon: Icons.description_outlined,
                  label: l10n.orders,
                  badge: _activeOrdersCount > 0 ? '$_activeOrdersCount' : null,
                  badgeColor: AppColors.warning,
                  onTap: () => _goToOrders(context),
                ),
                if (FeatureFlags.subscriptions)
                  _sidebarItem(
                    icon: Icons.card_membership_rounded,
                    label: l10n.myPlan,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const SellerSubscriptionScreen()),
                      );
                    },
                  ),
                _sidebarItem(
                  icon: Icons.add_location_alt_outlined,
                  label: l10n.shopLocationMap,
                  onTap: () => _goToShopMap(context),
                ),
                _sidebarItem(
                  icon: Icons.storefront_outlined,
                  label: l10n.myStore,
                  onTap: () => _goToMyStore(context),
                ),
                _sidebarItem(
                  icon: Icons.build_circle_outlined,
                  label: l10n.sellerTools,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SellerToolsScreen()),
                  ),
                ),
                _sidebarItem(
                  icon: Icons.receipt_long_outlined,
                  label: l10n.statementOfAccount,
                  onTap: () => _openStatements(context),
                ),
                _sidebarItem(
                  icon: Icons.gavel_rounded,
                  label: l10n.sellerAgreement,
                  badge: _agreementRequired ? '!' : null,
                  badgeColor: AppColors.warning,
                  onTap: () => _openAgreement(context),
                ),
                _sidebarItem(
                  icon: Icons.person_outline_rounded,
                  label: l10n.sellerProfile,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const SellerProfileScreen()),
                    );
                  },
                ),
              ],
            ),
          ),

          SizedBox(height: AppSpace.md),
        ],
      ),
    );
  }

  Widget _sidebarItem({
    required IconData icon,
    required String label,
    bool isActive = false,
    String? badge,
    Color? badgeColor,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.xs),
      // Material (rather than a DecoratedBox) so the tile's own ink splash
      // stays visible on top of the highlight colour.
      child: Material(
        color: isActive ? AppColors.elevatedSurface : Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: ListTile(
          leading: Icon(
            icon,
            color: isActive ? AppColors.primaryGreen : AppColors.secondaryText,
            size: 24,
          ),
          title: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: AppTextSize.body,
              fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
              color: isActive ? AppColors.primaryGreen : AppColors.primaryText,
            ),
          ),
          trailing: badge != null
              ? Container(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpace.sm, vertical: AppSpace.xxs),
                  decoration: BoxDecoration(
                    color: badgeColor ?? AppColors.primaryGreen,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: Text(
                    badge,
                    style: TextStyle(
                      color: AppColors.onPrimary,
                      fontSize: AppTextSize.small,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                )
              : null,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
          onTap: onTap,
        ),
      ),
    );
  }

  // ============================================================
  // DESKTOP TOP BAR
  // ============================================================

  Widget _buildDesktopTopBar(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 64),
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.xl, vertical: AppSpace.md),
      color: AppColors.surface,
      child: Row(
        children: [
          // Title + status take the leading slot and shrink before anything
          // else does, so a narrow tablet never pushes the actions off-screen.
          Expanded(
            child: Text(
              l10n.simpleHomeHarvest,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.text.titleLarge,
            ),
          ),
          SizedBox(width: AppSpace.md),
          const StartHomeButton(),
          SizedBox(width: AppSpace.sm),
          ReadAloudButton(parts: _speech),
          _buildChatButton(context),
          _buildNotificationButton(context),
        ],
      ),
    );
  }

  // Own-vehicle seat: his deliveries to accept live on the BagsakAni Delivery website.
  Widget _myDeliveries() => MyDeliveriesButton(
        open: (url) => launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication),
      );

  // ============================================================
  // RESPONSIVE STATS (DESKTOP / TABLET)
  // ============================================================

  // Stat figures that are still on their way show a skeleton instead of a
  // zero that would read as real data. A refresh keeps the last figures.
  bool get _ordersStatLoading => _isLoadingOrders && _recentOrders.isEmpty;
  bool get _productsStatLoading => _productRepo.isLoading && _productRepo.count == 0;
  bool get _ratingStatLoading => _isLoadingReviews && !_ratingSummary.hasReviews;

  // A figure that could not be loaded shows a dash, never a made-up zero.
  bool get _ordersUnknown => _ordersFailed && _recentOrders.isEmpty;
  bool get _productsUnknown => _productRepo.error != null && _productRepo.count == 0;
  String get _salesValue => _ordersUnknown ? '—' : formatPeso(_totalSales);
  String get _activeValue => _ordersUnknown ? '—' : '$_activeOrdersCount';
  String get _productsValue => _productsUnknown ? '—' : '${_productRepo.count}';

  Widget _buildResponsiveStats({bool isDesktop = false}) {

    final cards = [
      _statCard(
        title: l10n.totalSales2,
        value: _salesValue,
        icon: Icons.payments_outlined,
        loading: _ordersStatLoading,
      ),
      _statCard(
        title: l10n.activeOrders,
        value: _activeValue,
        icon: Icons.local_shipping_outlined,
        loading: _ordersStatLoading,
      ),
      _statCard(
        key: const Key('dashboardProductsCard'),
        title: l10n.totalProducts,
        value: _productsValue,
        icon: Icons.inventory_2_outlined,
        loading: _productsStatLoading,
        onTap: () => _goToProducts(context),
      ),
      // The shop's real average — never a placeholder figure.
      _statCard(
        title: l10n.shopRating,
        value: _ratingSummary.hasReviews
            ? '${_ratingSummary.averageLabel} / 5'
            : (_reviewsFailed ? '—' : l10n.noReviews),
        icon: Icons.star_rounded,
        loading: _ratingStatLoading,
      ),
    ];

    // Four across on a desktop, 2x2 on a tablet - but driven by the measured
    // width, so a narrow window degrades gracefully instead of overflowing.
    return ResponsiveWrapGrid(
      minItemWidth: isDesktop ? 210 : 220,
      spacing: 12,
      runSpacing: 12,
      maxColumns: isDesktop ? 4 : 2,
      children: cards,
    );
  }

  // ============================================================
  // MODE SWITCH (single control, shared by every dashboard layout)
  // ============================================================

  /// The one and only Seller -> Buyer switch on this screen. The mobile header
  /// and the desktop/tablet top bar both render this same control.
  List<SpeechPart> _speech() => [
        PhrasePart('dashboard.help', (s) => s.sellerDashboardSpoken),
      ];



  /// Bell with the real unread count (the old dot was always shown).
  Widget _buildNotificationButton(BuildContext context) {
    return TourTarget(id: 'nav-notifications', child: _bell(context));
  }

  Widget _bell(BuildContext context) {
    return ListenableBuilder(
      listenable: notificationService,
      builder: (context, _) {
        final count = notificationService.unreadCount;
        return IconButton(
          tooltip: count > 0 ? l10n.notificationsUnread(count) : l10n.notifications,
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const NotificationScreen()),
            );
          },
          // Pulses when a new notification changes the unread count.
          icon: PopOnChange(
            value: count,
            child: Badge(
              isLabelVisible: count > 0,
              label: Text(count > 99 ? '99+' : '$count'),
              backgroundColor: AppColors.error,
              child: Icon(Icons.notifications_none_rounded, color: AppColors.primaryGreen, size: 28),
            ),
          ),
        );
      },
    );
  }

  Widget _buildChatButton(BuildContext context) {
    return IconButton(
      tooltip: l10n.messages,
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ConversationsScreen()),
        );
      },
      icon: Icon(Icons.chat_bubble_outline, color: AppColors.primaryGreen, size: 26),
    );
  }

  // ============================================================
  // HEADER
  // ============================================================

  Widget _buildHeader(BuildContext context) {
    // Title block + mode switch flow onto one line while they fit and stack
    // automatically when they do not, so the header adapts to the content
    // rather than to a hardcoded device width.
    // NoBreakText: at large text "Dashboard" shrinks a little rather than
    // splitting into "Dashboa / rd".
    final titleBlock = NoBreakText(
      l10n.simpleHomeHarvest,
      style: TextStyle(
        fontSize: AppTextSize.headline,
        fontWeight: FontWeight.bold,
        color: AppColors.primaryGreen,
      ),
    );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: AdaptiveRow(
            spacing: 10,
            runSpacing: 8,
            alignment: WrapAlignment.start,
            children: [
              titleBlock,
              const StartHomeButton(),
            ],
          ),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ReadAloudButton(parts: _speech),
            _buildChatButton(context),
            _buildNotificationButton(context),
          ],
        ),
      ],
    );
  }

  // ============================================================
  // WELCOME CARD
  // ============================================================

  Widget _buildWelcomeCard(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    final shopName = auth.shopName;
    final ownerName = auth.ownerName.isNotEmpty ? auth.ownerName : auth.displayName;

    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.lg, AppSpace.md, AppSpace.lg, AppSpace.md,
      ),
      decoration: BoxDecoration(
        color: AppColors.primaryGreen,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.onPrimary.withValues(alpha: 0.18),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.agriculture_rounded,
                  color: AppColors.onPrimary,
                  size: 24,
                ),
              ),
              const SizedBox(width: AppSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ownerName.isNotEmpty ? l10n.hello(ownerName) : l10n.hello2,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.onPrimary,
                        fontWeight: FontWeight.bold,
                        fontSize: AppTextSize.title,
                      ),
                    ),
                    if (shopName.isNotEmpty)
                    Text(
                      shopName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.onPrimary,
                        fontSize: AppTextSize.body,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.sm),
          // My Store sits right under the seller's name and greeting.
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              key: const Key('dashboardMyStoreButton'),
              onPressed: () => _goToMyStore(context),
              icon: const Icon(Icons.storefront_outlined, size: 22),
              label: Text(l10n.myStore),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.onPrimary,
                side: BorderSide(color: AppColors.surface, width: 1.5),
                minimumSize: const Size.fromHeight(48),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // STATISTICS
  // ============================================================

  Widget _buildStatsRow() {
    // Three equal cards in one row. IntrinsicHeight + stretch gives every
    // card the height of the tallest, and each card pins its value to the
    // bottom, so the figures line up even when one label wraps.
    // The width is measured here, outside IntrinsicHeight, because the
    // labels' LayoutBuilder is not allowed inside it.
    return LayoutBuilder(builder: (context, box) {
      // Card width minus its padding (md each side) and 1px borders.
      final inner = (box.maxWidth - 2 * AppSpace.sm) / 3 - 2 * AppSpace.md - 2;
      return IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: _statCard(
                title: l10n.sales,
                value: _salesValue,
                loading: _ordersStatLoading,
                labelWidth: inner,
              ),
            ),
            const SizedBox(width: AppSpace.sm),
            Expanded(
              child: _statCard(
                title: l10n.activeOrders,
                value: _activeValue,
                loading: _ordersStatLoading,
                labelWidth: inner,
              ),
            ),
            const SizedBox(width: AppSpace.sm),
            Expanded(
              child: _statCard(
                key: const Key('dashboardProductsCard'),
                title: l10n.products,
                value: _productsValue,
                loading: _productsStatLoading,
                onTap: () => _goToProducts(context),
                labelWidth: inner,
              ),
            ),
          ],
        ),
      );
    });
  }

  /// One figure on the dashboard. Every value uses the same dark text so no
  /// number looks more important than the others. A card with [onTap] gets a
  /// ripple and a chevron, so it reads as something to open.
  Widget _statCard({
    Key? key,
    required String title,
    required String value,
    IconData? icon,
    bool loading = false,
    VoidCallback? onTap,
    double? labelWidth,
  }) {
    final figures = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      // Label at the top, value at the bottom: in an equal-height row the
      // values share one line whatever the labels do.
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // The label gets the card's full width (the open arrow sits by the
        // figure below), so "Products" / "Produkto" keep their full size.
        NoBreakText(
          title,
          maxWidth: labelWidth?.clamp(1.0, double.infinity),
          // Wrap onto a second line rather than clipping the label:
          // "Active Orders" stays readable on a 320px screen; one word shrinks.
          style: TextStyle(
            fontSize: AppTextSize.body,
            color: AppColors.secondaryText,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: AppSpace.xs),
        Row(
          children: [
            Expanded(
              child: loading
                  ? const SkeletonStatValue()
                  : Entrance(
                      offsetY: 4,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          value,
                          maxLines: 1,
                          style: TextStyle(
                            fontSize: AppTextSize.title,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primaryText,
                          ),
                        ),
                      ),
                    ),
            ),
            if (onTap != null)
              Icon(
                Icons.chevron_right_rounded,
                size: 22,
                color: AppColors.secondaryText,
              ),
          ],
        ),
      ],
    );

    final content = Padding(
      padding: const EdgeInsets.all(AppSpace.md),
      child: Row(
        children: [
          if (icon != null) ...[
            Container(
              padding: const EdgeInsets.all(AppSpace.md),
              decoration: BoxDecoration(
                color: AppColors.elevatedSurface,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Icon(icon, color: AppColors.primaryGreen, size: 22),
            ),
            const SizedBox(width: AppSpace.md),
          ],
          Expanded(child: figures),
        ],
      ),
    );

    // Labels grow with the phone's text size up to 1.3x - the most three
    // cards fit side by side on a 360dp phone; values shrink to fit beyond.
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: Semantics(
        key: key,
        button: onTap != null,
        child: Material(
          color: AppColors.surface,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            side: BorderSide(color: AppColors.border),
          ),
          child: onTap == null
              ? content
              : InkWell(onTap: onTap, child: content),
        ),
      ),
    );
  }

  // ============================================================
  // BAGSAK PRESYO OFFERS SECTION
  // ============================================================

  Widget _buildBagsakPresyoSection(BuildContext context) {
    final activeBagsakProducts =
        _productRepo.products.where((p) => p.hasActiveBagsakPresyo).toList();

    // Only shown while an offer is running; starting one lives in Add / Edit
    // Product, so an empty tip card here added nothing to do.
    if (activeBagsakProducts.isEmpty) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpace.xl),
      padding: const EdgeInsets.all(AppSpace.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.warning, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: l10n.bagsakPresyoOn(activeBagsakProducts.length),
            icon: Icons.local_fire_department_rounded,
            iconColor: AppColors.warning,
          ),
          const SizedBox(height: AppSpace.md),
          ...activeBagsakProducts.map((p) => _buildActiveBagsakItem(context, p)),
        ],
      ),
    );
  }

  Widget _buildActiveBagsakItem(BuildContext context, Product p) {
    final origPrice = p.originalPrice ?? p.price;
    final bagsakPrice = p.bagsakPrice ?? p.price;
    final discount = p.discountPercentString;

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpace.sm),
      padding: const EdgeInsets.all(AppSpace.md),
      decoration: BoxDecoration(
        color: AppColors.warningSoft,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.warning),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  p.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: AppTextSize.body,
                    color: AppColors.primaryText,
                  ),
                ),
                const SizedBox(height: AppSpace.xxs),
                // Prices and the discount badge wrap instead of overflowing
                // when the unit label or amounts get long.
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      formatPesoPerUnit(bagsakPrice, p.unit),
                      style: TextStyle(
                        fontSize: AppTextSize.body,
                        fontWeight: FontWeight.bold,
                        color: AppColors.warning,
                      ),
                    ),
                    Text(
                      formatPeso(origPrice),
                      style: TextStyle(
                        fontSize: AppTextSize.body,
                        color: AppColors.secondaryText,
                        decoration: TextDecoration.lineThrough,
                      ),
                    ),
                    if (discount.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpace.xs,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.warning,
                          borderRadius: BorderRadius.circular(AppRadius.xs),
                        ),
                        child: Text(
                          discount,
                          style: TextStyle(
                            color: AppColors.onStatus,
                            fontSize: AppTextSize.small,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                  ],
                ),
                if (p.bagsakExpiresFormatted != null) ...[
                  const SizedBox(height: AppSpace.xxs),
                  Text(
                    p.bagsakExpiresFormatted!,
                    style: TextStyle(fontSize: AppTextSize.body, color: AppColors.secondaryText),
                  ),
                ],
              ],
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: Icon(
                  Icons.edit_outlined,
                  size: 24,
                  color: AppColors.primaryGreen,
                ),
                tooltip: l10n.editOffer,
                onPressed: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => SellerEditProductScreen(product: p),
                    ),
                  );
                  _productRepo.fetchProducts();
                },
              ),
              TextButton(
                onPressed: () async {
                  final confirmed = await confirmAction(
                    context,
                    title: l10n.endThisBagsakPresyoOffer,
                    message: l10n.goesBackToItsRegularPrice(p.name),
                    confirmLabel: l10n.endOffer2,
                    cancelLabel: l10n.keepOffer,
                    destructive: true,
                  );
                  if (!confirmed) return;
                  try {
                    await productService.endBagsakPresyo(p.id);
                    await _productRepo.fetchProducts();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showAppSnackBar(
                        SnackBar(
                          content: Text(l10n.offerEnded(p.name)),
                        ),
                      );
                    }
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showAppSnackBar(
                        SnackBar(
                          content: Text(l10n.couldNotEndTheOfferPlease),
                          backgroundColor: AppColors.error,
                        ),
                      );
                    }
                  }
                },
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.error,
                  padding: const EdgeInsets.symmetric(horizontal: AppSpace.md),
                ),
                child: Text(
                  l10n.end,
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: AppTextSize.body),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Opens store details management. Refreshes the dashboard afterwards so a
  /// newly saved shop name / photo shows up straight away. Open on every plan;
  /// only the Pro customization fields inside it are locked.
  Future<void> _goToMyStore(BuildContext context) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const SellerStoreScreen()),
    );
    if (mounted) setState(() {});
  }

  /// Seller Map: add / edit this seller's own shop location.
  Future<void> _goToShopMap(BuildContext context) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const SellerShopMapScreen()),
    );
    if (mounted) setState(() {});
  }

  // ============================================================
  // RECENT ORDERS HEADER
  // ============================================================

  Widget _buildRecentOrdersHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            l10n.recentOrders,
            style: context.text.titleMedium,
          ),
        ),
        const SizedBox(width: AppSpace.sm),
        TextButton(
          onPressed: () => _goToOrders(context),
          child: Text(l10n.seeAll),
        ),
      ],
    );
  }

  // ============================================================
  // BUYER REVIEWS SECTION
  // ============================================================

  /// Overall rating and the latest buyer reviews, so a seller can see how
  /// buyers perceive their products and service. The full list, with the
  /// star breakdown and photos, is one tap away on My Reviews.
  Widget _buildShopReviewsSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                l10n.reviews,
                style: context.text.titleMedium,
              ),
            ),
            const SizedBox(width: AppSpace.sm),
            // Same "See all" as Recent orders; it needs the shop's seller id,
            // which comes back with the first reviews load.
            if (_myShopSellerId != null)
              TextButton(
                key: const Key('dashboardReviewsSeeAll'),
                onPressed: () => _goToMyReviews(context),
                child: Text(l10n.seeAll),
              ),
          ],
        ),

        const SizedBox(height: AppSpace.xs),

        if (_isLoadingReviews && _recentReviews.isEmpty)
          SkeletonColumn(
            itemCount: 2,
            semanticLabel: l10n.loadingReviews,
            itemBuilder: (_, _) => const SkeletonReviewTile(),
          )
        else if (_reviewsFailed && !_ratingSummary.hasReviews)
          _DashboardEmptyRow(
            icon: Icons.cloud_off_rounded,
            title: l10n.couldNotLoadYourReviews2,
            actionLabel: l10n.tryAgain2,
            onAction: _fetchShopReviews,
          )
        else if (!_ratingSummary.hasReviews)
          _DashboardEmptyRow(
            icon: Icons.rate_review_outlined,
            title: l10n.noReviewsYet,
            message: l10n.reviewsFromYourBuyersWillShow,
          )
        else
          Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // OVERALL RATING
                Padding(
                  padding: const EdgeInsets.all(AppSpace.md),
                  child: Wrap(
                    spacing: AppSpace.sm,
                    runSpacing: AppSpace.xxs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        _ratingSummary.averageLabel,
                        style: context.text.titleLarge,
                      ),
                      StarRatingDisplay(
                        rating: _ratingSummary.averageRating,
                        size: 18,
                      ),
                      Text(
                        _ratingSummary.countLabel,
                        style: context.text.bodySmall,
                      ),
                    ],
                  ),
                ),
                // LATEST REVIEWS
                for (final review in _recentReviews.take(3)) ...[
                  Divider(height: 1, color: AppColors.border),
                  _buildReviewRow(context, review),
                ],
              ],
            ),
          ),
      ],
    );
  }

  /// One recent review: stars, buyer and a short excerpt of the comment.
  Widget _buildReviewRow(BuildContext context, Review review) {
    final comment = review.reviewText.trim();
    return Padding(
      padding: const EdgeInsets.all(AppSpace.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              StarRatingDisplay(rating: review.rating.toDouble(), size: 16),
              const SizedBox(width: AppSpace.sm),
              Expanded(
                child: Text(
                  review.buyer.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: AppTextSize.body,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryText,
                  ),
                ),
              ),
              if (review.createdAt != null) ...[
                const SizedBox(width: AppSpace.sm),
                Text(review.formattedDate, style: context.text.bodySmall),
              ],
            ],
          ),
          if (comment.isNotEmpty) ...[
            const SizedBox(height: AppSpace.xxs),
            Text(
              comment,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: AppTextSize.body,
                color: AppColors.secondaryText,
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// The seller's My Reviews page (the same one Profile opens).
  void _goToMyReviews(BuildContext context) {
    final sellerId = _myShopSellerId;
    if (sellerId == null) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SellerReviewsScreen(
          sellerId: sellerId,
          shopName: context.read<AuthProvider>().shopName,
        ),
      ),
    );
  }

  // ============================================================
  // RECENT ORDERS SECTION
  // ============================================================

  Widget _buildRecentOrdersSection(BuildContext context) {
    // Cold load only; a refresh keeps the orders already listed.
    if (_isLoadingOrders && _recentOrders.isEmpty) {
      return SkeletonColumn(
        itemCount: 3,
        semanticLabel: l10n.loadingOrders,
        itemBuilder: (_, _) => const SkeletonOrderCard(showImage: false, showAction: false),
      );
    }

    if (_recentOrders.isEmpty && _ordersFailed) {
      return _DashboardEmptyRow(
        icon: Icons.cloud_off_rounded,
        title: l10n.couldNotLoadYourOrders,
        actionLabel: l10n.tryAgain2,
        onAction: _fetchSellerOrders,
      );
    }

    if (_recentOrders.isEmpty) {
      return _DashboardEmptyRow(
        icon: Icons.inbox_outlined,
        title: l10n.noOrdersYet,
        message: l10n.newOrdersFromBuyersWillShow,
      );
    }

    // Newest first, whatever order the server sent them in.
    DateTime placed(Map<String, dynamic> o) =>
        DateTime.tryParse(o['created_at']?.toString() ?? '') ??
        DateTime.fromMillisecondsSinceEpoch(0);
    final displayOrders = [..._recentOrders]
      ..sort((a, b) => placed(b).compareTo(placed(a)));
    return Column(
      children: displayOrders.take(3).map((orderMap) {
        final orderNum = orderMap['order_number']?.toString() ?? '#${orderMap['id']}';
        final items = orderMap['items'] as List?;
        String prodName = '';
        String quantity = '';
        if (items != null && items.isNotEmpty) {
          final firstItem = items.first;
          prodName = (firstItem['product_name'] ?? firstItem['name'] ?? '').toString();
          if (items.length > 1) {
            prodName = l10n.more3(prodName, items.length - 1);
            quantity = l10n.items3(items.length);
          } else {
            final qty = double.tryParse(firstItem['quantity']?.toString() ?? '');
            if (qty != null) {
              quantity = formatAmount(qty, firstItem['unit']?.toString());
            }
          }
        }
        final placedAt = DateTime.tryParse(orderMap['created_at']?.toString() ?? '');

        final buyerName = Order.buyerNameFromJson(orderMap);
        final total = double.tryParse(orderMap['total_amount']?.toString() ?? '') ?? 0.0;
        final status = orderMap['status']?.toString().toUpperCase() ?? '';

        final statusColor = detail.SellerOrderStatus.badgeBg(status);
        final statusTextColor = detail.SellerOrderStatus.badgeText(status);

        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpace.sm),
          child: InkWell(
            onTap: () => _openOrderDetail(context, orderMap),
            borderRadius: BorderRadius.circular(AppRadius.md),
            child: _buildOrderCard(
              name: prodName.isNotEmpty ? prodName : '#$orderNum',
              details: [
                if (buyerName.isNotEmpty) buyerName,
                if (quantity.isNotEmpty) quantity,
              ].join(' · '),
              date: placedAt == null
                  ? ''
                  : (placedAt.toLocal().year == DateTime.now().year
                      ? formatShortDate(placedAt)
                      : formatDate(placedAt)),
              price: formatPeso(total),
              // Words a seller understands instead of codes like "TO_SHIP".
              status: OrderProgress.sellerLabel(
                status,
                transactionMethod: orderMap['transaction_method']?.toString() ?? '',
              ),
              statusColor: statusColor,
              statusTextColor: statusTextColor,
            ),
          ),
        );
      }).toList(),
    );
  }

  /// Saves a status change; the dashboard only refreshes once the server has
  /// accepted it, and a failure is reported instead of pretending it worked.
  /// Orders with a status change in flight, so a double tap sends once.
  final Set<String> _updatingOrders = {};

  Future<void> _updateOrderStatus(
    BuildContext context,
    Object? orderId,
    String status,
    String doneMessage,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    if (orderId == null) return;
    final key = '$orderId';
    if (!_updatingOrders.add(key)) return;
    try {
      await apiService.patch('/api/orders/seller/$orderId/status/', body: {'status': status});
    } catch (e) {
      debugPrint('Failed to update order status: $e');
      _updatingOrders.remove(key);
      if (SellerAgreementGate.isRequiredError(e) && context.mounted) {
        await SellerAgreementGate.prompt(context);
        _checkAgreement();
        return;
      }
      messenger.showAppSnackBar(SnackBar(
        content: Text(friendlyError(e, l10n.couldNotUpdateTheOrderPlease)),
        backgroundColor: AppColors.error,
      ));
      _updatingOrders.remove(key);
      return;
    }
    _updatingOrders.remove(key);
    if (navigator.canPop()) navigator.pop();
    messenger.showAppSnackBar(SnackBar(
      content: Text(doneMessage),
      backgroundColor: AppColors.primaryGreen,
    ));
    await _fetchSellerOrders();
  }

  /// True while an order detail is open, so a quick double tap cannot push
  /// the same screen twice.
  bool _openingOrderDetail = false;

  Future<void> _openOrderDetail(BuildContext context, Map<String, dynamic> orderMap) async {
    if (_openingOrderDetail) return;
    final orderNum = (orderMap['order_number'] ?? orderMap['id'] ?? '').toString();
    final date = DateTime.tryParse(orderMap['created_at']?.toString() ?? '');
    final statusStr = orderMap['status']?.toString().toUpperCase() ?? '';

    final buyerName = Order.buyerNameFromJson(orderMap);
    final deliveryAddress = Address.cleanText(orderMap['delivery_address']?.toString());

    final itemsList = (orderMap['items'] as List?) ?? [];
    final List<detail.OrderItem> detailItems = itemsList.map((item) {
      return detail.OrderItem(
        name: (item['product_name'] ?? item['name'] ?? '').toString(),
        sellerName: authProvider.shopName,
        location: authProvider.sellerAddress,
        pricePerUnit: double.tryParse(item['price']?.toString() ?? '') ?? 0.0,
        unit: item['unit']?.toString() ?? '',
        qty: (double.tryParse(item['quantity']?.toString() ?? '') ?? 0).toInt(),
        // `image_url` is what OrderItemSerializer emits; the other two are only
        // ever present on legacy payloads.
        imageUrl:
            (item['image_url'] ?? item['product_image'] ?? item['image'])
                    ?.toString() ??
                '',
      );
    }).toList();

    final orderId = orderMap['id'];
    final detailOrder = detail.SellerOrder(
      orderId: orderNum,
      rawId: orderId is int ? orderId : int.tryParse(orderId?.toString() ?? ''),
      date: date,
      status: statusStr,
      buyerName: buyerName,
      transactionMethod: orderMap['transaction_method']?.toString() ?? '',
      meetupDetails: orderMap['meetup_details']?.toString() ?? '',
      buyerAddress: deliveryAddress,
      deliveryLocation: GeoPoint.tryParse(
        orderMap['delivery_latitude'],
        orderMap['delivery_longitude'],
      ),
      deliveryAddress: deliveryAddress,
      deliveryInstructions:
          (orderMap['delivery_instructions'] ?? orderMap['delivery_notes'])
                  ?.toString() ??
              '',
      sellerLocation: authProvider.sellerLocation,
      sellerAddress: authProvider.sellerAddress,
      distanceKm: GeoPoint.parseCoordinate(orderMap['estimated_distance_km']),
      items: detailItems,
      // Stored values only: the real fee, payment method and total.
      deliveryFee: double.tryParse(orderMap['shipping_fee']?.toString() ?? '') ?? 0.0,
      paymentMethod: (orderMap['payment_method_display'] ?? orderMap['payment_method'] ?? '').toString(),
      totalOverride: double.tryParse(orderMap['total_amount']?.toString() ?? ''),
      sellerSummary: orderMap['seller_summary'] is Map
          ? Map<String, dynamic>.from(orderMap['seller_summary'] as Map)
          : null,
    );

    _openingOrderDetail = true;
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (detailContext) => detail.SellerOrderDetailScreen(
          order: detailOrder,
          onAccept: () => _updateOrderStatus(detailContext, orderId, 'TO_SHIP', l10n.orderAccepted),
          // Marks the order ready (sent, or ready to meet / pick up); the
          // buyer then confirms receipt.
          onShipOut: () => _updateOrderStatus(
                detailContext,
                orderId,
                'TO_RECEIVE',
                l10n.orderMarked(OrderProgress.readyLabel(detailOrder.transactionMethod)),
              ),
          onComplete: () => _updateOrderStatus(detailContext, orderId, 'COMPLETED', l10n.orderCompleted),
        ),
      ),
    );
    _openingOrderDetail = false;
  }

  // ============================================================
  // ORDER CARD
  // ============================================================

  Widget _buildOrderCard({
    required String name,
    required String details,
    required String date,
    required String price,
    required String status,
    required Color statusColor,
    required Color statusTextColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppSpace.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: AppTextSize.body,
                    color: AppColors.primaryText,
                  ),
                ),
                if (details.isNotEmpty) ...[
                  const SizedBox(height: AppSpace.xxs),
                  Text(
                    details,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: AppTextSize.body, color: AppColors.secondaryText),
                  ),
                ],
                if (date.isNotEmpty) ...[
                  const SizedBox(height: AppSpace.xxs),
                  Text(date, style: context.text.bodySmall),
                ],
              ],
            ),
          ),
          const SizedBox(width: AppSpace.sm),
          // Status and total on the right, the two things a seller scans for.
          Flexible(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpace.sm, vertical: AppSpace.xxs),
                  decoration: BoxDecoration(
                    color: statusColor,
                    borderRadius: BorderRadius.circular(AppRadius.xl),
                  ),
                  child: Text(
                    status,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: AppTextSize.small,
                      fontWeight: FontWeight.w700,
                      color: statusTextColor,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpace.xs),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: Text(
                    price,
                    maxLines: 1,
                    style: context.text.titleMedium,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // BOTTOM NAVIGATION BAR
  // ============================================================

  /// Seller Mode navigation (see seller_navigation.dart). Add Product stays
  /// one tap away on the dashboard and the Products screen.
  Widget _buildBottomNavBar(BuildContext context) {
    return SellerBottomNav(
      current: SellerNavTab.dashboard,
      onSelect: (tab) async {
        if (tab == SellerNavTab.dashboard) {
          _fetchSellerOrders();
          _productRepo.fetchProducts();
          return;
        }
        if (tab == SellerNavTab.map) {
          await _goToShopMap(context);
          return;
        }
        openSellerTab(context, tab, from: SellerNavTab.dashboard);
      },
    );
  }

  // ============================================================
  // NAVIGATION HELPERS
  // ============================================================

  void _goToOrders(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const SellerOrdersScreen()),
    );
  }
}

/// A one-row empty or error note for a dashboard section: a small icon next
/// to the text, so an empty section takes a row instead of half the screen.
class _DashboardEmptyRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _DashboardEmptyRow({
    required this.icon,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: onAction != null,
      child: Container(
        padding: const EdgeInsets.all(AppSpace.md),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Icon(icon, size: 24, color: AppColors.secondaryText),
            const SizedBox(width: AppSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: AppTextSize.body,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryText,
                    ),
                  ),
                  if (message != null) ...[
                    const SizedBox(height: AppSpace.xxs),
                    Text(message!, style: context.text.bodySmall),
                  ],
                ],
              ),
            ),
            if (onAction != null && actionLabel != null) ...[
              const SizedBox(width: AppSpace.sm),
              TextButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}
