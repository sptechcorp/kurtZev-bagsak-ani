import 'dart:async';
import 'package:flutter/material.dart';

import '../../services/read_aloud/read_aloud_service.dart';
import '../../widgets/read_aloud_button.dart';
import 'package:provider/provider.dart';

import '../../models/geo_point.dart';
import '../../models/paginated.dart';
import '../../models/product.dart';
import '../../models/category.dart';
import '../../services/api_service.dart';
import '../../services/product_service.dart';
import '../../services/store_service.dart';
import '../../services/cart_service.dart';
import '../../services/home_feed_cache.dart';
import '../../services/location_service.dart';
import '../../services/notification_service.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/category_chip.dart';
import '../../widgets/freshness_badge.dart';
import '../../widgets/product_card.dart';
import '../../widgets/search_bar.dart';
import '../../guides/guides.dart';
import '../../guides/tour_target.dart';
import '../../widgets/responsive_layout.dart';
import '../../widgets/top_nav_actions.dart';

import '../product/product_detail_screen.dart';
import 'categories_screen.dart';
import '../orders/orders_screen.dart';
import '../profile/profile_screen.dart';
import '../seller/seller_dashboard_screen.dart';
import '../seller/seller_application_status_screen.dart';
import '../stores/nearby_stores_screen.dart';
import '../../services/auth_provider.dart';
import '../../theme/app_colors.dart';
import '../../widgets/skeleton/skeleton.dart';
import '../../widgets/skeleton/skeleton_layouts.dart';
import '../../widgets/motion.dart';

import 'package:bagsak_ani/theme/app_tokens.dart';
import 'package:bagsak_ani/widgets/ai_assistant_button.dart';
import 'package:bagsak_ani/widgets/app_nav_bar.dart';
import 'package:bagsak_ani/widgets/section_header.dart';
import 'package:bagsak_ani/widgets/state_view.dart';
import 'package:bagsak_ani/utils/peso.dart';
import 'package:bagsak_ani/localization/l10n.dart';
import '../seller/seller_navigation.dart';
import '../../widgets/start_home_button.dart';
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with GuideHome {
  @override
  String get guideHomeKey => 'buyer';

  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  Timer? _debounce;

  String selectedCategory = l10n.all;
  int? selectedCategoryId;

  // Destinations this screen renders itself. Cart, Messages and Orders open
  // as their own pages — Cart and Messages from the top bar.
  static const int _homeTab = 0;
  static const int _categoriesTab = 1;
  static const int _mapTab = 3;
  static const int _profileTab = 4;

  int _selectedIndex = _homeTab;

  bool _isLoading = true;

  /// A new search, town or category is loading while the previous
  /// results stay on screen.
  bool _isFiltering = false;
  int _fetchSeq = 0;
  String? _errorMessage;

  // Buyer Location & Recommendation State
  LocationCoordinates? _buyerLocation;

  // PRODUCTS & CATEGORIES
  //
  // `allProducts` holds the pages fetched so far, not the whole catalogue:
  // /api/products/ is paginated, and more arrive as the buyer scrolls.
  List<Product> allProducts = [];
  List<Product> featuredProducts = [];
  List<Category> apiCategories = [];

  // Paging state for the product feed.
  int _productPage = 1;
  bool _hasMoreProducts = false;
  bool _isLoadingMore = false;
  /// Set when a page beyond the first fails, so the footer can offer a retry
  /// without replacing the products already on screen with an error state.
  bool _loadMoreFailed = false;

  // Nearby town filter — populated automatically from live nearby farms
  // around the buyer's location (nearest first), never hardcoded.
  String selectedMunicipality = 'All 4th District';
  List<String> _nearbyTowns = const [];

  List<String> get _townFilters {
    final list = <String>['All 4th District', 'Near Me', ..._nearbyTowns];
    if (selectedMunicipality != 'All 4th District' &&
        selectedMunicipality != 'Near Me' &&
        !list.any((t) => t.toLowerCase() == selectedMunicipality.toLowerCase())) {
      list.add(selectedMunicipality);
    }
    return list;
  }

  static String _extractTown(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return '';
    if (trimmed.contains(',')) {
      final parts = trimmed.split(',').map((p) => p.trim()).where((p) => p.isNotEmpty).toList();
      if (parts.isNotEmpty) return parts.last;
    }
    return trimmed;
  }

  Future<void> _loadNearbyTowns(LocationCoordinates? loc) async {
    try {
      final res = await StoreService().fetchNearbyStores(
        origin: loc == null ? null : GeoPoint(loc.latitude, loc.longitude),
        radiusKm: null,
        limit: 100,
      );
      final seen = <String>{};
      final towns = <String>[];
      for (final store in res.stores) {
        final town = _extractTown(store.address);
        if (town.isNotEmpty && seen.add(town.toLowerCase())) {
          towns.add(town);
        }
      }
      for (final p in allProducts) {
        final town = _extractTown(p.municipality);
        if (town.isNotEmpty && seen.add(town.toLowerCase())) {
          towns.add(town);
        }
      }
      if (mounted) {
        setState(() => _nearbyTowns = towns);
      }
    } catch (e) {
      debugPrint('[HomeScreen] Nearby towns lookup skipped: $e');
    }
  }

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    guideShowHome.addListener(_guideWantsHome);
    _showSavedFeed();
    _loadInitialData();
  }

  /// True while no search, category or town filter is applied: the only
  /// view that is saved to and shown from [HomeFeedCache].
  bool get _isDefaultView =>
      _searchController.text.trim().isEmpty &&
      selectedCategoryId == null &&
      selectedMunicipality == 'All 4th District';

  /// Shows the feed saved on the last visit straight away, under the thin
  /// refresh bar, while [_loadInitialData] fetches the live one. Does nothing
  /// once fresh data (or a filter) has replaced the skeleton.
  Future<void> _showSavedFeed() async {
    final saved = await HomeFeedCache.load();
    if (saved == null || !mounted || !_isLoading || allProducts.isNotEmpty || !_isDefaultView) {
      return;
    }
    setState(() {
      allProducts = saved.products.items;
      apiCategories = saved.categories;
      featuredProducts = saved.featured;
      _productPage = 1;
      // Paging continues from the live feed once it arrives, never from a
      // saved page that the live ranking may have reordered.
      _hasMoreProducts = false;
      _isLoading = false;
      _isFiltering = true;
    });
  }

  void _guideWantsHome() {
    if (mounted && _selectedIndex != _homeTab) setState(() => _selectedIndex = _homeTab);
  }

  @override
  void dispose() {
    guideShowHome.removeListener(_guideWantsHome);
    _debounce?.cancel();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  /// Pulls the next page in once the buyer is within a screenful of the end,
  /// so the grid keeps filling ahead of them instead of stopping at a spinner.
  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 600) {
      _loadMoreProducts();
    }
  }

  Future<void> _loadInitialData() async {
    // Products already on screen (the saved feed, or a pull-to-refresh)
    // stay visible under the thin refresh bar instead of the skeleton.
    final seq = ++_fetchSeq;
    final hasContent = allProducts.isNotEmpty;
    setState(() {
      _isLoading = !hasContent;
      _isFiltering = hasContent;
      _errorMessage = null;
    });
    final cacheForHome = _isDefaultView;

    try {
      // Categories and notifications do not depend on the buyer's location.
      // Notifications load in the background so they never block the grid.
      final categoriesFuture = productService.getCategories(cacheForHome: cacheForHome);
      notificationService.fetchNotifications().then<void>((_) {}, onError: (Object _) {});
      categoriesFuture.then<void>((_) {}, onError: (Object _) {});

      // 1. Use cached/default location immediately so the feed never stalls on
      // a slow or unanswered browser/OS GPS permission prompt.
      LocationCoordinates? loc;
      try {
        loc = await locationService.getInitialLocation();
        _buyerLocation = loc;
      } catch (e) {
        debugPrint('[HomeScreen] Could not get initial location: $e');
      }

      // 2. Fetch Location-First Smart Newsfeed for 4th District, keeping
      // whatever search, town and category the buyer has chosen, so a
      // refresh or "Try again" never shows an unfiltered feed under
      // filters that still look selected.
      final isNear = selectedMunicipality == 'Near Me';
      final search = _searchController.text.trim();
      final productsFuture = productService.getProducts(
        search: search.isEmpty ? null : search,
        categoryId: selectedCategoryId,
        feed: true,
        lat: loc?.latitude,
        lon: loc?.longitude,
        municipality: (selectedMunicipality == 'All 4th District' || isNear)
            ? null
            : selectedMunicipality,
        nearMe: isNear,
        cacheForHome: cacheForHome,
      );
      final featuredFuture = productService.getFeaturedProducts(
        lat: loc?.latitude,
        lon: loc?.longitude,
        cacheForHome: cacheForHome,
      );

      final results = await Future.wait([categoriesFuture, productsFuture, featuredFuture]);
      if (mounted && seq == _fetchSeq) {
        final firstPage = results[1] as PaginatedResult<Product>;
        setState(() {
          apiCategories = results[0] as List<Category>;
          allProducts = firstPage.items;
          _productPage = firstPage.page;
          _hasMoreProducts = firstPage.hasMore;
          _loadMoreFailed = false;
          featuredProducts = results[2] as List<Product>;
          _isLoading = false;
          _isFiltering = false;
        });
      }

      // Refine location with live GPS in the background and populate nearby
      // towns from live farms around the buyer's location.
      _loadNearbyTowns(loc);
      _refreshLocationInBackground(loc);
    } catch (e) {
      if (!mounted || seq != _fetchSeq) return;
      if (allProducts.isNotEmpty) {
        // Keep what the buyer is already looking at; say it is not live.
        setState(() {
          _isLoading = false;
          _isFiltering = false;
        });
        ScaffoldMessenger.of(context).showAppSnackBar(SnackBar(
          content: Text(l10n.couldnTRefreshShowingProductsFrom),
        ));
        return;
      }
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
        _isFiltering = false;
      });
    }
  }

  Future<void> _refreshLocationInBackground(LocationCoordinates? initial) async {
    try {
      final live = await locationService.getCurrentLocation(syncToBackend: true);
      if (!mounted) return;
      _buyerLocation = live;
      if (live.source != 'GPS') return;
      final moved = initial == null ||
          (live.latitude - initial.latitude).abs() > 0.005 ||
          (live.longitude - initial.longitude).abs() > 0.005;
      if (moved) {
        _loadNearbyTowns(live);
        if (allProducts.isNotEmpty) {
          await _fetchProducts(
            search: _searchController.text.trim(),
            categoryId: selectedCategoryId,
          );
        }
      }
    } catch (e) {
      debugPrint('[HomeScreen] Background GPS refresh skipped: $e');
    }
  }

  void _onMunicipalitySelected(String municipality) {
    setState(() {
      selectedMunicipality = municipality;
    });

    final isNearMe = municipality == 'Near Me';
    final munFilter = (municipality == 'All 4th District' || isNearMe) ? null : municipality;

    _fetchProducts(
      search: _searchController.text.trim(),
      categoryId: selectedCategoryId,
      municipality: munFilter,
      nearMe: isNearMe,
    );
  }

  Future<void> _fetchProducts({
    String? search,
    int? categoryId,
    String? municipality,
    bool? nearMe,
  }) async {
    final seq = ++_fetchSeq;
    setState(() => _isFiltering = true);
    try {
      final isNear = nearMe ?? (selectedMunicipality == 'Near Me');
      final targetMun = municipality ??
          ((selectedMunicipality == 'All 4th District' || isNear) ? null : selectedMunicipality);

      final firstPage = await productService.getProducts(
        search: search,
        categoryId: categoryId,
        feed: true,
        lat: _buyerLocation?.latitude,
        lon: _buyerLocation?.longitude,
        municipality: targetMun,
        nearMe: isNear,
        // Returning to the unfiltered feed refreshes the saved copy too.
        cacheForHome: (search == null || search.isEmpty) && categoryId == null && targetMun == null && !isNear,
      );
      if (mounted && seq == _fetchSeq) {
        setState(() {
          // A new filter or search is a new result set, so paging restarts
          // from page 1 rather than appending to the previous query's pages.
          allProducts = firstPage.items;
          _productPage = firstPage.page;
          _hasMoreProducts = firstPage.hasMore;
          _loadMoreFailed = false;
          _errorMessage = null;
          _isLoading = false;
          _isFiltering = false;
        });
      }
    } catch (e) {
      if (mounted && seq == _fetchSeq) {
        setState(() {
          _errorMessage = e.toString();
          _isLoading = false;
          _isFiltering = false;
        });
      }
    }
  }

  /// Appends the next page of the current query to the grid.
  ///
  /// The scroll listener fires on every frame near the bottom, so this is
  /// guarded to keep one request in flight and to stop at the last page. A
  /// failure leaves the products already on screen alone and surfaces a retry
  /// in the footer.
  Future<void> _loadMoreProducts() async {
    if (_isLoadingMore || !_hasMoreProducts || _isLoading || _loadMoreFailed) {
      return;
    }

    setState(() => _isLoadingMore = true);

    final isNear = selectedMunicipality == 'Near Me';
    final targetMun = (selectedMunicipality == 'All 4th District' || isNear)
        ? null
        : selectedMunicipality;

    try {
      final next = await productService.getProducts(
        search: _searchController.text.trim(),
        categoryId: selectedCategoryId,
        feed: true,
        lat: _buyerLocation?.latitude,
        lon: _buyerLocation?.longitude,
        municipality: targetMun,
        nearMe: isNear,
        page: _productPage + 1,
      );
      if (!mounted) return;
      setState(() {
        // Guard against a product arriving on two pages: the feed is ranked
        // in Python over a live queryset, so a listing published mid-scroll
        // can shift across the page boundary.
        final seen = allProducts.map((p) => p.id).toSet();
        allProducts = [
          ...allProducts,
          ...next.items.where((p) => seen.add(p.id)),
        ];
        _productPage = next.page;
        _hasMoreProducts = next.hasMore;
        _isLoadingMore = false;
      });
    } catch (e) {
      debugPrint('[HomeScreen] Could not load page ${_productPage + 1}: $e');
      if (!mounted) return;
      setState(() {
        _isLoadingMore = false;
        _loadMoreFailed = true;
      });
    }
  }

  void _retryLoadMore() {
    setState(() => _loadMoreFailed = false);
    _loadMoreProducts();
  }

  void _onSearchChanged(String value) {
    if (_debounce?.isActive ?? false) _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      final query = value.trim();
      if (query.isNotEmpty) {
        productService.recordSearch(query, selectedCategoryId);
      }
      _fetchProducts(
        search: query,
        categoryId: selectedCategoryId,
      );
    });
  }

  void _onCategorySelected(String categoryName, int? categoryId) {
    setState(() {
      selectedCategory = categoryName;
      selectedCategoryId = categoryId;
    });

    _fetchProducts(
      search: _searchController.text.trim(),
      categoryId: categoryId,
    );
  }

  List<String> get categoryLabels {
    return [l10n.all, ...apiCategories.map((c) => c.name)];
  }

  /// Categories shown on the Home row: "All" plus the first few from the
  /// fetched list, in the order the backend returns them. The rest stay one
  /// tap away behind "More". A selected category outside that set is kept
  /// visible so the active filter never disappears.
  static const int _homeCategoryCount = 3;

  List<String> get homeCategoryLabels {
    final visible = [l10n.all, ...apiCategories.take(_homeCategoryCount).map((c) => c.name)];
    if (!visible.contains(selectedCategory) && categoryLabels.contains(selectedCategory)) {
      visible.add(selectedCategory);
    }
    return visible;
  }

  // OPEN PRODUCT DETAILS
  void _openProductDetail(Product product, {Object? heroTag}) {
    productService.recordProductView(product.id);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) {
          // Use Bagsak Presyo price if active, otherwise normal price
          final displayPrice = product.hasActiveBagsakPresyo
              ? formatPeso(product.bagsakPrice!)
              : formatPeso(product.price);
          return ProductDetailScreen(
            productId: product.id,
            sellerId: product.sellerId,
            productName: product.name,
            productPrice: displayPrice,
            productUnit: product.unit ?? '',
            productImage: product.image ?? '',
            sellerName: product.seller,
            sellerLocation: product.sellerLocation,
            sellerRating: product.sellerRating,
            sellerImage: product.sellerImage,
            productDescription: product.description,
            stock: product.stock,
            product: product,
            heroTag: heroTag,
          );
        },
      ),
    );
  }

  /// True while the Profile tab's editor is open; it handles Back itself.
  bool _profileEditing = false;

  // BUILD
  @override
  Widget build(BuildContext context) {
    // System Back on the Map, Categories or Profile tab returns to the Home
    // tab; only Back on Home leaves the app. The profile editor handles Back
    // on its own while it is open.
    // The editor's flag only counts while the Profile tab is showing.
    final editing = _profileEditing && _selectedIndex == _profileTab;
    return PopScope(
      canPop: _selectedIndex == _homeTab && !editing,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop || editing) return;
        if (_selectedIndex != _homeTab) {
          setState(() => _selectedIndex = _homeTab);
        }
      },
      child: _buildTab(context),
    );
  }

  Widget _buildTab(BuildContext context) {

    // PROFILE — keeps the same bottom bar as every other buyer tab.
    if (_selectedIndex == _profileTab) {
      return ProfileScreen(
        bottomBar: _buildBottomNav(AppColors.primaryGreen),
        onEditingChanged: (editing) =>
            setState(() => _profileEditing = editing),
      );
    }

    // MAP — full-bleed, so it skips the scrolling page wrapper below. The
    // bottom navigation stays visible underneath it.
    if (_selectedIndex == _mapTab) {
      return ChangeNotifierProvider.value(
        value: cartService,
        child: Scaffold(
          backgroundColor: AppColors.primaryBackground,
          body: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: Entrance(
                    offsetY: 0,
                    child: NearbyStoresScreen(embedded: true),
                  ),
                ),
                _buildBottomNav(AppColors.primaryGreen),
              ],
            ),
          ),
        ),
      );
    }

    // BODY
    Widget body;
    if (_selectedIndex == _categoriesTab) {
      body = CategoriesScreen(
        onBack: () {
          setState(() {
            _selectedIndex = _homeTab;
          });
        },
      );
    } else {
      body = _buildHomeContent(AppColors.primaryGreen);
    }

    return ChangeNotifierProvider.value(
      value: cartService,
      child: Scaffold(
        backgroundColor: AppColors.primaryBackground,
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: ResponsiveBreakpoints.desktopMaxWidth,
              ),
              child: Column(
                children: [
                  Expanded(
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: RefreshIndicator(
                            color: AppColors.primaryGreen,
                            onRefresh: _loadInitialData,
                            child: SingleChildScrollView(
                              controller: _scrollController,
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding: EdgeInsets.fromLTRB(
                                Responsive.value(context: context, mobile: 16.0, tablet: 24.0, desktop: 32.0),
                                16.0,
                                Responsive.value(context: context, mobile: 16.0, tablet: 24.0, desktop: 32.0),
                                16.0,
                              ),
                              child: Entrance(
                                key: ValueKey('buyer-tab-$_selectedIndex'),
                                child: body,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  _buildBottomNav(AppColors.primaryGreen),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // HOME CONTENT
  Widget _buildHomeContent(Color primary) {
    final auth = context.watch<AuthProvider>();
    final greetingName = auth.displayName.isNotEmpty ? auth.displayName : l10n.buyer;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // HEADER — Home (back to Sell / Buy), then Read to me, Cart,
        // Messages and Notifications. The one home already greets by name,
        // so the name is only spoken here, not printed a second time.
        LayoutBuilder(builder: (context, box) => Row(
          children: [
            // With its label while it fits next to the four buttons; just
            // the house on a narrow phone or with large text.
            StartHomeButton(
              compact: box.maxWidth < 344 || MediaQuery.textScalerOf(context).scale(10) > 13,
            ),
            const Spacer(),
            ReadAloudButton(
              parts: () => [
                TextPart(l10n.hello(greetingName)),
                PhrasePart('buy.help', (s) => s.buyHomeSpoken),
              ],
            ),
            const TopNavActions(cartTourId: 'buyer-cart'),
          ],
        )),

        SizedBox(height: AppSpace.lg),

        // First visit: "New here? Show me how" (never forced).
        const GuideOfferCard(role: 'buyer'),

        // SELLER MODE BANNER / SWITCHER
        if (auth.isSellerApproved)
          _buildModeBanner(
            icon: Icons.storefront_rounded,
            title: auth.shopName.isNotEmpty ? auth.shopName : l10n.yourShop,
            titleColor: AppColors.onPrimary,
            background: primary,
            buttonLabel: l10n.sellerMode,
            buttonBackground: AppColors.surface,
            buttonForeground: primary,
            onPressed: () async {
              await auth.switchMode('seller');
              if (mounted) {
                Navigator.pushReplacement(
                  context,
                  FadeScalePageRoute(
                    settings: const RouteSettings(name: kSellerDashboardRoute),
                    builder: (_) => const SellerDashboardScreen()),
                );
              }
            },
          )
        else if (auth.isSellerPending)
          _buildModeBanner(
            icon: Icons.hourglass_top_rounded,
            title: l10n.sellerApprovalPending,
            titleColor: AppColors.warning,
            background: AppColors.warningSoft,
            borderColor: AppColors.warning,
            buttonLabel: l10n.view,
            buttonBackground: AppColors.warning,
            buttonForeground: AppColors.onStatus,
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const SellerApplicationStatusScreen(),
                ),
              );
            },
          ),

        // SEARCH BAR
        SizedBox(
          width: double.infinity,
          child: TourTarget(
            id: 'buyer-search',
            child: AppSearchBar(
              controller: _searchController,
              onChanged: _onSearchChanged,
            ),
          ),
        ),

        const SizedBox(height: AppSpace.lg),

        // NEARBY TOWN FILTER (automatic from live nearby farms)
        SizedBox(
          height: context.scaledByText(56),
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _townFilters.length,
            separatorBuilder: (context, index) => const SizedBox(width: AppSpace.sm),
            itemBuilder: (context, index) {
              final item = _townFilters[index];
              final isSelected = selectedMunicipality == item;
              final isNearMe = item == 'Near Me';
              final isAll = item == 'All 4th District';
              final color = isSelected ? AppColors.onPrimary : AppColors.primaryText;

              return ChoiceChip(
                showCheckmark: false,
                label: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isNearMe || isAll) ...[
                      Icon(
                        isNearMe ? Icons.my_location : Icons.location_on_outlined,
                        size: 17,
                        color: isSelected ? AppColors.onPrimary : primary,
                      ),
                      const SizedBox(width: AppSpace.xs),
                    ],
                    Text(
                      isAll ? l10n.allTowns : (isNearMe ? l10n.nearMe : item),
                      style: TextStyle(
                        fontSize: AppTextSize.small,
                        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                        color: color,
                      ),
                    ),
                  ],
                ),
                selected: isSelected,
                selectedColor: primary,
                backgroundColor: AppColors.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.xl),
                  side: BorderSide(
                    color: isSelected ? primary : AppColors.border,
                  ),
                ),
                onSelected: (selected) {
                  if (selected) {
                    _onMunicipalitySelected(item);
                  }
                },
              );
            },
          ),
        ),

        const SizedBox(height: AppSpace.sm),

        // CATEGORIES — a few on Home, swipeable; "More" opens the full
        // Categories page.
        SizedBox(
          height: context.scaledByText(56),
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: homeCategoryLabels.length + 1,
            itemBuilder: (context, index) {
              final labels = homeCategoryLabels;
              if (index == labels.length) {
                return CategoryChip(
                  label: l10n.more,
                  icon: Icons.grid_view_rounded,
                  onTap: () => setState(() => _selectedIndex = _categoriesTab),
                );
              }

              final catName = labels[index];
              int? catId;
              if (catName != l10n.all) {
                final match = apiCategories.where((c) => c.name == catName).firstOrNull;
                catId = match?.id;
              }

              return CategoryChip(
                label: catName,
                icon: categoryIconFor(catName),
                // "All" is selected whenever no category id is set, so it
                // stays right after a language change.
                selected: catName == l10n.all ? selectedCategoryId == null : selectedCategory == catName,
                onTap: () {
                  _onCategorySelected(catName, catId);
                },
              );
            },
          ),
        ),

        const SizedBox(height: AppSpace.lg),

        // PRODUCTS SECTION — swap cleanly between loading, error, empty and
        // the feed without overlapping faded cards behind the empty state.
        SizedBox(
          key: ValueKey(
            _isLoading
                ? 'loading'
                : _errorMessage != null
                    ? 'error'
                    : allProducts.isEmpty
                        ? 'empty'
                        : 'feed',
          ),
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: _buildProductsSection(),
          ),
        ),

        const SizedBox(height: AppSpace.xl),
      ],
    );
  }

  /// The products area under the category chips: the loading skeleton, an
  /// error or empty state, or the featured row, spotlight and product grid.
  List<Widget> _buildProductsSection() {
    return [
      // A filter change keeps the old results visible under a thin bar, so
      // a slow connection still shows that something is happening.
      if (_isFiltering && !_isLoading)
        Padding(
          padding: EdgeInsets.only(bottom: AppSpace.sm),
          child: LinearProgressIndicator(semanticsLabel: l10n.loadingProducts),
        ),
      if (_isLoading)
        SkeletonProductGrid(gridDelegate: productGridDelegate(context))
      else if (_errorMessage != null)
        _buildErrorState()
      else if (allProducts.isEmpty)
        _buildEmptyProductsState()
      else ...[
        // FEATURED (Pro/Premium placements, ranked by the server)
        if (featuredProducts.isNotEmpty) ...[
          SectionHeader(title: l10n.featured, icon: Icons.star_rounded),
          const SizedBox(height: AppSpace.md),
          SizedBox(
            key: const Key('featuredProductsSection'),
            height: context.scaledByText(104),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: featuredProducts.length,
              itemBuilder: (context, index) {
                final product = featuredProducts[index];
                return GestureDetector(
                  onTap: () => _openProductDetail(product),
                  child: _buildPopularProductCard(product),
                );
              },
            ),
          ),
          const SizedBox(height: AppSpace.lg),
        ],
        if (allProducts.any((p) => p.hasActiveBagsakPresyo)) ...[
          _buildBagsakPresyoSpotlight(),
          const SizedBox(height: AppSpace.lg),
        ],
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: allProducts.length,
          gridDelegate: productGridDelegate(context),
          itemBuilder: (context, index) {
            final product = allProducts[index];
            final heroTag = 'home-product-$index-${product.id}';

            return GestureDetector(
              onTap: () {
                _openProductDetail(product, heroTag: heroTag);
              },
              child: index == 0
                  ? TourTarget(id: 'buyer-first-product', child: ProductCard(product: product, heroTag: heroTag))
                  : ProductCard(product: product, heroTag: heroTag),
            );
          },
        ),
        _buildFeedFooter(),
      ],
    ];
  }

  /// What sits under the product grid: a spinner while the next page loads, a
  /// retry when one failed, and nothing at all once the catalogue is
  /// exhausted — an "end of list" label would just be noise on a marketplace
  /// that is meant to keep growing.
  Widget _buildFeedFooter() {
    if (_loadMoreFailed) {
      return Padding(
        padding: const EdgeInsets.only(top: AppSpace.xl),
        child: Column(
          children: [
            Text(
              l10n.couldNotLoadMoreProducts,
              style: context.text.bodySmall,
            ),
            const SizedBox(height: AppSpace.sm),
            OutlinedButton.icon(
              onPressed: _retryLoadMore,
              icon: const Icon(Icons.refresh, size: 18),
              label: Text(l10n.tryAgain2),
            ),
          ],
        ),
      );
    }

    if (_isLoadingMore) {
      return const Padding(
        padding: EdgeInsets.only(top: AppSpace.xl),
        child: Center(
          child: SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(strokeWidth: 2.5),
          ),
        ),
      );
    }

    return const SizedBox.shrink();
  }

  /// One-line banner for switching to Seller Mode (or checking a pending
  /// seller application).
  Widget _buildModeBanner({
    required IconData icon,
    required String title,
    required Color titleColor,
    required Color background,
    Color? borderColor,
    required String buttonLabel,
    required Color buttonBackground,
    required Color buttonForeground,
    required VoidCallback onPressed,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(AppSpace.lg, AppSpace.md, AppSpace.md, AppSpace.md),
      margin: const EdgeInsets.only(bottom: AppSpace.lg),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: borderColor == null ? null : Border.all(color: borderColor),
      ),
      child: Builder(builder: (context) {
        final label = Row(
          children: [
            Icon(icon, color: titleColor, size: 24),
            const SizedBox(width: AppSpace.md),
            Expanded(
              child: Text(
                title,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: titleColor,
                  fontWeight: FontWeight.w700,
                  fontSize: AppTextSize.body,
                ),
              ),
            ),
          ],
        );
        final button = PressScale(child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: buttonBackground,
            foregroundColor: buttonForeground,
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.lg),
            minimumSize: const Size(48, 48),
          ),
          child: Text(
            buttonLabel,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: AppTextSize.body),
          ),
        ));
        // With a large font the button moves under the text instead of
        // squeezing it off the screen.
        if (MediaQuery.textScalerOf(context).scale(1) > 1.35) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [label, const SizedBox(height: AppSpace.md), button],
          );
        }
        return Row(
          children: [
            Expanded(child: label),
            const SizedBox(width: AppSpace.sm),
            button,
          ],
        );
      }),
    );
  }

  // FEATURED PRODUCT CARD
  Widget _buildPopularProductCard(Product product) {
    return Container(
      width: 260,
      margin: const EdgeInsets.only(right: AppSpace.md),
      padding: const EdgeInsets.all(AppSpace.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 75,
            height: 75,
            decoration: BoxDecoration(
              color: AppColors.inputBackground,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            clipBehavior: Clip.antiAlias,
            child: _buildImageWidget(product.image),
          ),

          const SizedBox(width: AppSpace.md),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  product.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: AppTextSize.body),
                ),

                // Seller name only when the backend gave one — never a
                // made-up "Local Farmer".
                if (product.seller.isNotEmpty)
                Text(
                  product.seller,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.secondaryText,
                    fontSize: AppTextSize.caption,
                  ),
                ),

                const SizedBox(height: AppSpace.xxs),

                // Price, and the freshness badge beside it when the product
                // has a current AI scan (the card has no room for another line).
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        formatPesoPerUnit(product.currentEffectivePrice, product.unit),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: AppTextSize.body,
                          color: AppColors.primaryGreen,
                        ),
                      ),
                    ),
                    if (product.hasFreshnessBadge) ...[
                      const SizedBox(width: AppSpace.xs),
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: FreshnessBadge.forProduct(product),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // 🔥 BAGSAK PRESYO SPOTLIGHT
  Widget _buildBagsakPresyoSpotlight() {
    final deals = allProducts.where((p) => p.hasActiveBagsakPresyo).toList();
    if (deals.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: l10n.bagsakPresyoDeals,
          icon: Icons.local_fire_department_rounded,
          iconColor: AppColors.warning,
        ),
        const SizedBox(height: AppSpace.md),
        SizedBox(
          height: context.scaledByText(124),
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: deals.length,
            itemBuilder: (context, index) {
              final product = deals[index];
              return GestureDetector(
                onTap: () => _openProductDetail(product),
                child: _buildBagsakSpotlightCard(product),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildBagsakSpotlightCard(Product product) {
    final origPrice = product.originalPrice ?? product.price;
    final bagsakPrice = product.bagsakPrice ?? product.price;
    final discount = product.discountPercentString;

    return Container(
      width: 250,
      margin: const EdgeInsets.only(right: AppSpace.md),
      padding: const EdgeInsets.all(AppSpace.md),
      decoration: BoxDecoration(
        color: AppColors.warningSoft,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.warning, width: 1.2),
      ),
      child: Row(
        children: [
          Stack(
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: AppColors.warningSoft,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                clipBehavior: Clip.antiAlias,
                child: _buildImageWidget(product.image),
              ),
              if (discount.isNotEmpty)
                Positioned(
                  top: 3,
                  left: 3,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpace.xs, vertical: 1),
                    decoration: BoxDecoration(
                      color: AppColors.warning,
                      borderRadius: BorderRadius.circular(AppRadius.xs),
                    ),
                    child: Text(
                      discount,
                      style: TextStyle(
                        color: AppColors.onStatus,
                        fontSize: AppTextSize.caption,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(width: AppSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  product.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: AppTextSize.body,
                    color: AppColors.primaryText,
                  ),
                ),
                // Seller name only when the backend gave one — never a
                // made-up "Local Farmer".
                if (product.seller.isNotEmpty)
                Text(
                  product.seller,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: AppColors.secondaryText, fontSize: AppTextSize.caption),
                ),
                const SizedBox(height: AppSpace.xs),
                Text(
                  formatPesoPerUnit(bagsakPrice, product.unit),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: AppTextSize.body,
                    fontWeight: FontWeight.bold,
                    color: AppColors.warning,
                  ),
                ),
                Text(
                  formatPeso(origPrice),
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: AppTextSize.caption,
                    color: AppColors.secondaryText,
                    decoration: TextDecoration.lineThrough,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Product photos are uploaded at up to 1200 px; a grid card is ~180 dp
  /// wide. Decoding at this width (3x density) instead of full size keeps
  /// scrolling smooth and memory low on budget phones; it looks the same.
  static const int _cardImageDecodeWidth = 600;

  Widget _buildImageWidget(String? imageSource) {
    if (imageSource == null || imageSource.trim().isEmpty) {
      return Icon(Icons.image_outlined, color: AppColors.secondaryText);
    }
    final trimmed = imageSource.trim();
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return Image.network(
        trimmed,
        frameBuilder: skeletonImageFrameBuilder,
        cacheWidth: _cardImageDecodeWidth,
        fit: BoxFit.cover,
        errorBuilder: (c, e, s) => Icon(Icons.image_outlined, color: AppColors.secondaryText),
      );
    }
    if (trimmed.startsWith('/media/') || trimmed.startsWith('media/')) {
      final url = trimmed.startsWith('/') ? '${ApiService.baseUrl}$trimmed' : '${ApiService.baseUrl}/$trimmed';
      return Image.network(
        url,
        frameBuilder: skeletonImageFrameBuilder,
        cacheWidth: _cardImageDecodeWidth,
        fit: BoxFit.cover,
        errorBuilder: (c, e, s) => Icon(Icons.image_outlined, color: AppColors.secondaryText),
      );
    }
    return Image.asset(
      trimmed,
      fit: BoxFit.cover,
      errorBuilder: (c, e, s) => Icon(Icons.image_outlined, color: AppColors.secondaryText),
    );
  }

  // ERROR STATE
  Widget _buildErrorState() {
    // The raw error is for developers; buyers get what to do next.
    return Center(
      child: StateView.offline(
        title: l10n.couldNotLoadProducts,
        onAction: _loadInitialData,
      ),
    );
  }

  // EMPTY PRODUCTS
  Widget _buildEmptyProductsState() {
    return Center(
      child: TourTarget(
        id: 'buyer-products',
        child: StateView.empty(
        title: _isDefaultView ? l10n.noProductsYet : l10n.noProductsFound,
        icon: _isDefaultView ? Icons.shopping_basket_outlined : Icons.search_off_rounded,
        ),
      ),
    );
  }

  // BOTTOM NAVIGATION
  // Buy | Orders | Map | Profile. Cart and Messages live in the top bar,
  // and Categories stays one tap away from the Home tab's category row.
  Widget _buildBottomNav(Color primary) {
    // One navigation bar for every buyer tab (Home and Map included), so
    // the Map reads as part of BagsakAni rather than a separate app. It is
    // the same bar Seller mode uses, with buyer destinations.
    final int? selected = switch (_selectedIndex) {
      _homeTab || _categoriesTab => 0,
      _mapTab => 2,
      _profileTab => 3,
      _ => null,
    };
    return AppNavBar(
      keyPrefix: 'buyer-nav',
      selectedIndex: selected,
      // Anita AI: in the bar, so she never covers an Add to cart button.
      trailing: const AiAssistantButton(dimension: 44),
      items: [
        // "Buy", the same name and picture as on the one home; the bar has
        // the same order as the seller's (first tab, Orders, Map, Profile).
        AppNavItem(
          icon: Icons.shopping_basket_outlined,
          activeIcon: Icons.shopping_basket_rounded,
          label: l10n.simpleHomeBuy,
        ),
        AppNavItem(
          icon: Icons.receipt_long_outlined,
          activeIcon: Icons.receipt_long,
          label: l10n.orders,
          tourId: 'nav-orders',
        ),
        AppNavItem(icon: Icons.map_outlined, activeIcon: Icons.map, label: l10n.map),
        AppNavItem(icon: Icons.person_outline, activeIcon: Icons.person, label: l10n.profile),
      ],
      onTap: (index) {
        switch (index) {
          case 0:
            setState(() => _selectedIndex = _homeTab);
          case 1:
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const OrdersScreen()),
            );
          case 2:
            setState(() => _selectedIndex = _mapTab);
          case 3:
            setState(() => _selectedIndex = _profileTab);
        }
      },
    );
  }
}
