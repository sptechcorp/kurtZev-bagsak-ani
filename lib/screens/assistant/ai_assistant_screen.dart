import 'package:flutter/material.dart';

import '../../models/ai_chat.dart';
import '../../services/ai_chat_controller.dart';
import '../../services/ai_chat_service.dart';
import '../../services/order_service.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_tokens.dart';
import '../../widgets/anita_avatar.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/motion.dart';
import '../../widgets/state_view.dart';
import '../orders/order_details_screen.dart';
import '../product/product_detail_screen.dart';
import '../product/seller_shop_screen.dart';
import 'package:bagsak_ani/localization/l10n.dart';
import '../../widgets/app_back_button.dart';

/// Questions offered on the welcome screen. Seller Mode gets store questions.
/// Each one is answered by Anita's no-AI mode (assistant/simple_router.py), so
/// keep them to products, prices, deals, shops, orders and the help pages.
List<String> get kBuyerSuggestions => [
  l10n.whoSellsMangoesNearMe,
  l10n.whatAreTheCheapestTomatoesRight,
  l10n.whereIsMyOrder,
  l10n.howDoIPay,
  l10n.anyBagsakPresyoDealsToday,
  l10n.howDoITrackMyOrder,
];

/// Big one-tap starters on the buyer welcome screen: a short label and the
/// question sent to Anita AI when it is tapped.
List<({String label, IconData icon, String prompt})> get kBuyerQuickActions => [
  (label: l10n.findFreshProducts, icon: Icons.eco_outlined, prompt: l10n.whatFreshProductsAreAvailableToday),
  (label: l10n.checkMarketPrices, icon: Icons.sell_outlined, prompt: l10n.whatAreTheCurrentPricesOf),
  (label: l10n.findNearbyFarmers, icon: Icons.storefront_outlined, prompt: l10n.whichFarmersAndSellersAreNear),
  (label: l10n.trackMyOrders, icon: Icons.local_shipping_outlined, prompt: l10n.whereAreMyOrders),
  (label: l10n.helpUsingBagsakani, icon: Icons.help_outline_rounded, prompt: l10n.howDoIUseBagsakaniTo),
];

List<String> get kSellerSuggestions => [
  l10n.whatAreMyBestSellingProducts,
  l10n.whichOfMyProductsAreSelling,
  l10n.whichOrdersDoINeedTo,
  l10n.whatWereTheMostSoldVegetables,
  l10n.howDoesBagsakPresyoWork,
  l10n.howManyFreshnessScansDoI,
];

/// Anita AI, BagsakAni's assistant: answers about products, sellers, the
/// user's own orders, marketplace statistics and how the app works, from
/// BagsakAni's backend.
///
/// Opened from the "Ask Anita" button on the buyer Home tab and the seller
/// dashboard. All AI work happens on the server (POST /api/ai/chat/); the app
/// only sends the signed-in user's JWT.
class AiAssistantScreen extends StatefulWidget {
  const AiAssistantScreen({super.key, this.sellerMode = false, this.service});

  /// Shows seller-oriented suggestions.
  final bool sellerMode;

  /// For tests.
  final AiChatService? service;

  @override
  State<AiAssistantScreen> createState() => _AiAssistantScreenState();
}

class _AiAssistantScreenState extends State<AiAssistantScreen> {
  late final AiChatController _chat = AiChatController(service: widget.service);
  final TextEditingController _input = TextEditingController();
  final ScrollController _scroll = ScrollController();
  final FocusNode _inputFocus = FocusNode();
  final Set<String> _animated = {};
  int _seenCount = 0;
  bool _showJumpToLatest = false;

  List<String> get _suggestions => widget.sellerMode ? kSellerSuggestions : kBuyerSuggestions;

  @override
  void initState() {
    super.initState();
    _chat.addListener(_onChatChanged);
    _input.addListener(() => setState(() {}));
    _scroll.addListener(_onScroll);
  }

  bool _precached = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_precached) {
      _precached = true;
      AnitaAvatar.precacheAll(context);
    }
  }

  @override
  void dispose() {
    _chat.removeListener(_onChatChanged);
    _chat.dispose();
    _input.dispose();
    _scroll.dispose();
    _inputFocus.dispose();
    super.dispose();
  }

  /// True while older messages are being prepended, so the view stays put
  /// instead of jumping to the newest message.
  bool _keepScrollPosition = false;

  void _onChatChanged() {
    final count = _chat.messages.length + (_chat.isSending ? 1 : 0);
    if (count != _seenCount) {
      _seenCount = count;
      if (!_keepScrollPosition) _scrollToLatest();
    }
    if (mounted) setState(() {});
  }

  Future<void> _loadEarlier() async {
    // Older messages are added at the far end of the reversed list, so the
    // view stays on the message being read; just don't jump to the newest.
    _keepScrollPosition = true;
    await _chat.loadEarlier();
    _keepScrollPosition = false;
    if (_chat.earlierError != null && mounted) _toast(_chat.earlierError!, error: true);
  }

  // The message list is reversed (newest at offset 0), the usual chat layout:
  // new answers appear at the bottom and older pages added "above" never move
  // the message being read.
  void _onScroll() {
    if (!_scroll.hasClients) return;
    final away = _scroll.offset > 240;
    if (away != _showJumpToLatest) setState(() => _showJumpToLatest = away);
  }

  void _scrollToLatest({bool animate = true}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      final target = _scroll.position.minScrollExtent;
      final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
      if (animate && !reduceMotion) {
        _scroll.animateTo(target, duration: AppMotion.medium, curve: Curves.easeOutCubic);
      } else {
        _scroll.jumpTo(target);
      }
    });
  }

  Future<void> _send([String? text]) async {
    final message = (text ?? _input.text).trim();
    // Never clear what the user typed unless it is actually sent: an
    // over-long message submitted with the keyboard's Send key used to be
    // cleared and silently dropped (diagnostic BUG-3).
    if (message.isEmpty || message.length > AiChatController.maxMessageLength || !_chat.canSend) return;
    if (text == null) _input.clear();
    await _chat.send(message);
  }

  Future<void> _confirmClear() async {
    if (_chat.isEmpty || _chat.isSending) return;
    final ok = await confirmAction(
      context,
      title: l10n.clearThisConversation,
      message: l10n.yourMessagesWithInThisConversation(AnitaBrand.name),
      confirmLabel: l10n.clear,
      destructive: true,
    );
    if (!ok || !mounted) return;
    try {
      await _chat.clearConversation();
    } on AiChatException catch (error) {
      if (mounted) _toast(error.message, error: true);
    }
  }

  void _toast(String message, {bool error = false}) {
    ScaffoldMessenger.of(context).showAppSnackBar(SnackBar(
      content: Text(message),
      backgroundColor: error ? AppColors.error : null,
    ));
  }

  Future<void> _openHistory() async {
    if (_chat.isSending) return;
    final choice = await showModalBottomSheet<Object>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
      builder: (_) => _HistorySheet(controller: _chat),
    );
    if (!mounted) return;
    if (choice == _HistorySheet.newConversation) {
      _chat.startNewConversation();
    } else if (choice is AiConversationSummary) {
      await _chat.openConversation(choice.id, title: choice.title);
      _scrollToLatest(animate: false);
    }
  }

  Future<void> _openCard(AiCard card) async {
    if (card.type == 'product') {
      Navigator.push(context, MaterialPageRoute(builder: (_) => ProductDetailScreen(productId: card.id)));
    } else if (card.type == 'seller') {
      Navigator.push(context, MaterialPageRoute(builder: (_) => SellerShopScreen(sellerId: card.id)));
    } else {
      try {
        final order = await OrderService().fetchOrder('${card.id}');
        if (!mounted) return;
        Navigator.push(context, MaterialPageRoute(builder: (_) => OrderDetailsScreen(order: order)));
      } catch (_) {
        if (mounted) _toast(l10n.couldNotOpenThisOrderPlease, error: true);
      }
    }
  }

  // ── Build ─────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryBackground,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: AppColors.surface,
        surfaceTintColor: AppColors.surface,
        automaticallyImplyLeading: false,
        toolbarHeight: 64,
        titleSpacing: 0,
        title: Row(
          children: [
            const AppBackButton(),
            const AnitaAvatar(circular: true, size: 44, semanticLabel: 'Anita'),
            const SizedBox(width: AppSpace.md),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(AnitaBrand.name, maxLines: 1, overflow: TextOverflow.ellipsis,
                      style: context.text.titleMedium),
                  Text(_chat.title?.isNotEmpty == true ? _chat.title! : AnitaBrand.tagline,
                      key: const ValueKey('ai-subtitle'),
                      maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.bodySmall),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            key: const ValueKey('ai-history'),
            tooltip: l10n.conversationHistory,
            onPressed: _chat.isSending ? null : _openHistory,
            icon: Icon(Icons.history_rounded, color: AppColors.primaryGreen),
          ),
          IconButton(
            key: const ValueKey('ai-clear'),
            tooltip: l10n.clearConversation,
            onPressed: _chat.isEmpty || _chat.isSending ? null : _confirmClear,
            icon: Icon(Icons.delete_sweep_outlined,
                color: _chat.isEmpty || _chat.isSending ? AppColors.secondaryText : AppColors.primaryGreen),
          ),
          const SizedBox(width: AppSpace.xs),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: Column(
              children: [
                Expanded(child: _buildBody()),
                _buildInputBar(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_chat.isLoadingConversation) {
      return Center(child: CircularProgressIndicator(color: AppColors.primaryGreen));
    }
    if (_chat.loadError != null) {
      return Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const AnitaAvatar(expression: AnitaExpression.error, size: 120),
              StateView.error(
                title: l10n.couldnTOpenThisConversation,
                message: _chat.loadError,
                actionLabel: l10n.tryAgain2,
                onAction: _chat.retryLoad,
              ),
            ],
          ),
        ),
      );
    }
    if (_chat.isEmpty) {
      return _Welcome(
        suggestions: _suggestions,
        quickActions: widget.sellerMode ? const [] : kBuyerQuickActions,
        onSuggestion: _send,
        enabled: _chat.canSend,
      );
    }

    final messages = _chat.messages;
    final header = _chat.hasEarlier ? 1 : 0;
    final itemCount = header + messages.length + (_chat.isSending ? 1 : 0);
    return Stack(
      children: [
        ListView.builder(
          key: const ValueKey('ai-messages'),
          controller: _scroll,
          reverse: true,
          padding: const EdgeInsets.fromLTRB(AppSpace.lg, AppSpace.md, AppSpace.lg, AppSpace.md),
          itemCount: itemCount,
          itemBuilder: (context, reversedIndex) {
            // Reversed list: index 0 is the bottom (newest) item.
            final rawIndex = itemCount - 1 - reversedIndex;
            if (rawIndex < header) {
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpace.md),
                child: Center(
                  child: _chat.isLoadingEarlier
                      ? SizedBox(width: 24, height: 24,
                          child: CircularProgressIndicator(strokeWidth: 2.4, color: AppColors.primaryGreen))
                      : TextButton.icon(
                          key: const ValueKey('ai-load-earlier'),
                          onPressed: _loadEarlier,
                          icon: const Icon(Icons.expand_less_rounded),
                          label: Text(l10n.loadEarlierMessages),
                        ),
                ),
              );
            }
            final index = rawIndex - header;
            if (index >= messages.length) return const _TypingBubble();
            final message = messages[index];
            // Only messages arriving now animate in; history (including
            // older pages loaded above) appears without motion.
            final isNew = _animated.add(message.localId) && index >= messages.length - 2;
            final isLast = index == messages.length - 1;
            return Entrance(
              key: ValueKey(message.localId),
              animate: isNew,
              offsetY: 10,
              child: message.isUser
                  ? _UserBubble(message: message, onRetry: _chat.canSend ? () => _chat.retry(message) : null)
                  : _AssistantBubble(
                      message: message,
                      onOption: isLast && _chat.canSend ? _send : null,
                      onCard: _openCard,
                    ),
            );
          },
        ),
        if (_showJumpToLatest)
          Positioned(
            right: AppSpace.lg,
            bottom: AppSpace.md,
            child: Material(
              color: AppColors.surface,
              shape: CircleBorder(side: BorderSide(color: AppColors.border)),
              elevation: 2,
              child: IconButton(
                key: const ValueKey('ai-jump-latest'),
                tooltip: l10n.goToLatestMessage,
                onPressed: () => _scrollToLatest(),
                icon: Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.primaryGreen),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildInputBar() {
    final text = _input.text.trim();
    final tooLong = text.length > AiChatController.maxMessageLength;
    final canSend = text.isNotEmpty && !tooLong && _chat.canSend;
    return Container(
      padding: const EdgeInsets.fromLTRB(AppSpace.md, AppSpace.sm, AppSpace.md, AppSpace.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border, width: 0.8)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: TextField(
              key: const ValueKey('ai-input'),
              controller: _input,
              focusNode: _inputFocus,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => _send(),
              minLines: 1,
              maxLines: 5,
              textCapitalization: TextCapitalization.sentences,
              style: const TextStyle(fontSize: AppTextSize.bodyLarge),
              decoration: InputDecoration(
                hintText: l10n.askAnitaAboutProductsSellersOr,
                hintStyle: TextStyle(fontSize: AppTextSize.body, color: AppColors.secondaryText),
                errorText: tooLong ? l10n.pleaseKeepItUnderCharacters(AiChatController.maxMessageLength) : null,
                filled: true,
                fillColor: AppColors.inputBackground,
                contentPadding: const EdgeInsets.symmetric(horizontal: AppSpace.lg, vertical: AppSpace.md),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.xl),
                  borderSide: BorderSide(color: AppColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.xl),
                  borderSide: BorderSide(color: AppColors.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.xl),
                  borderSide: BorderSide(color: AppColors.primaryGreen, width: 2),
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSpace.sm),
          Semantics(
            button: true,
            enabled: canSend,
            label: _chat.isSending ? l10n.waitingForTheAnswer : l10n.send,
            excludeSemantics: true,
            child: Material(
              color: canSend ? AppColors.primaryGreen : AppColors.border,
              shape: const CircleBorder(),
              child: InkWell(
                key: const ValueKey('ai-send'),
                customBorder: const CircleBorder(),
                onTap: canSend ? () => _send() : null,
                child: SizedBox(
                  width: 50,
                  height: 50,
                  child: Center(
                    child: _chat.isSending
                        ? SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(strokeWidth: 2.4, color: AppColors.primaryGreen),
                          )
                        : Icon(Icons.send_rounded, size: 24,
                            color: canSend ? AppColors.onPrimary : AppColors.secondaryText),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Pieces ────────────────────────────────────────────────────────────────

class _Welcome extends StatelessWidget {
  const _Welcome({
    required this.suggestions,
    required this.quickActions,
    required this.onSuggestion,
    required this.enabled,
  });

  final List<String> suggestions;
  final List<({String label, IconData icon, String prompt})> quickActions;
  final ValueChanged<String> onSuggestion;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      key: const ValueKey('ai-welcome'),
      padding: const EdgeInsets.fromLTRB(AppSpace.lg, AppSpace.lg, AppSpace.lg, AppSpace.lg),
      child: Entrance(
        child: Column(
          children: [
            AnitaAvatar(expression: AnitaExpression.wave, size: 132, semanticLabel: l10n.anitaWavingHello),
            const SizedBox(height: AppSpace.md),
            Text(l10n.hiIM(AnitaBrand.shortName), textAlign: TextAlign.center, style: context.text.titleLarge),
            const SizedBox(height: AppSpace.xs),
            Text(l10n.howCanIHelpYouToday, textAlign: TextAlign.center, style: context.text.titleMedium),
            const SizedBox(height: AppSpace.sm),
            Text(
              l10n.askMeAboutFreshProductsAnd,
              textAlign: TextAlign.center,
              style: context.text.bodyMedium?.copyWith(color: AppColors.secondaryText),
            ),
            if (quickActions.isNotEmpty) ...[
              const SizedBox(height: AppSpace.xl),
              Wrap(
                key: const ValueKey('ai-quick-actions'),
                alignment: WrapAlignment.center,
                spacing: AppSpace.sm,
                runSpacing: AppSpace.sm,
                children: [
                  for (final action in quickActions)
                    _QuickAction(
                      label: action.label,
                      icon: action.icon,
                      onTap: enabled ? () => onSuggestion(action.prompt) : null,
                    ),
                ],
              ),
            ],
            const SizedBox(height: AppSpace.xl),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(l10n.tryAsking, style: context.text.titleSmall),
            ),
            const SizedBox(height: AppSpace.sm),
            Wrap(
              key: const ValueKey('ai-suggestions'),
              spacing: AppSpace.sm,
              runSpacing: AppSpace.sm,
              children: [
                for (final suggestion in suggestions)
                  _SuggestionChip(label: suggestion, onTap: enabled ? () => onSuggestion(suggestion) : null),
              ],
            ),
            const SizedBox(height: AppSpace.xl),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline_rounded, size: 18, color: AppColors.secondaryText),
                const SizedBox(width: AppSpace.sm),
                Expanded(
                  child: Text(
                    l10n.pricesStockAndStatisticsComeFrom,
                    style: context.text.bodySmall,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Large, high-contrast quick action ("Find Fresh Products"): an icon and a
/// label in a pill, at least 48dp tall so it is easy to tap.
class _QuickAction extends StatelessWidget {
  const _QuickAction({required this.label, required this.icon, this.onTap});

  final String label;
  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    final color = enabled ? AppColors.primaryGreen : AppColors.secondaryText;
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.pill),
          side: BorderSide(color: enabled ? AppColors.primaryGreen : AppColors.border, width: 1.4),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.pill),
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 48),
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.md, vertical: AppSpace.sm),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 20, color: color),
                const SizedBox(width: AppSpace.sm),
                Flexible(
                  child: Text(
                    label,
                    style: TextStyle(fontSize: AppTextSize.body, fontWeight: FontWeight.w700, color: color),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Tap-to-ask chip in the seller-chat suggestion style, but able to wrap a
/// long question onto two lines instead of clipping it on small phones.
class _SuggestionChip extends StatelessWidget {
  const _SuggestionChip({required this.label, this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: AppColors.elevatedSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          side: BorderSide(color: AppColors.border),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 44),
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.md, vertical: AppSpace.sm),
            child: Text(
              label,
              style: TextStyle(
                fontSize: AppTextSize.body,
                fontWeight: FontWeight.w500,
                color: enabled ? AppColors.primaryGreen : AppColors.secondaryText,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

BoxConstraints _bubbleConstraints(BuildContext context) =>
    BoxConstraints(maxWidth: (MediaQuery.sizeOf(context).width * 0.8).clamp(240.0, 620.0));

String _time(DateTime time) {
  final hour = time.hour % 12 == 0 ? 12 : time.hour % 12;
  return '$hour:${time.minute.toString().padLeft(2, '0')} ${time.hour >= 12 ? 'PM' : 'AM'}';
}

class _UserBubble extends StatelessWidget {
  const _UserBubble({required this.message, this.onRetry});

  final AiChatMessage message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        margin: const EdgeInsets.only(bottom: AppSpace.md),
        constraints: _bubbleConstraints(context),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.lg, vertical: AppSpace.md),
              decoration: BoxDecoration(
                color: message.isFailed ? AppColors.errorSoft : AppColors.primaryGreen,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(AppRadius.lg),
                  topRight: Radius.circular(AppRadius.lg),
                  bottomLeft: Radius.circular(14),
                  bottomRight: Radius.circular(3),
                ),
                border: message.isFailed ? Border.all(color: AppColors.error) : null,
              ),
              child: SelectableText(
                message.text,
                style: TextStyle(
                  fontSize: AppTextSize.body,
                  height: 1.3,
                  color: message.isFailed ? AppColors.primaryText : AppColors.onPrimary,
                ),
              ),
            ),
            const SizedBox(height: AppSpace.xs),
            if (message.isFailed)
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    message.errorMessage ?? l10n.notSent,
                    textAlign: TextAlign.right,
                    style: TextStyle(fontSize: AppTextSize.small, color: AppColors.error),
                  ),
                  TextButton.icon(
                    key: ValueKey('ai-retry-${message.localId}'),
                    onPressed: onRetry,
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.error,
                      disabledForegroundColor: AppColors.secondaryText,
                      minimumSize: const Size(48, 40),
                      padding: const EdgeInsets.symmetric(horizontal: AppSpace.sm),
                    ),
                    icon: const Icon(Icons.refresh_rounded, size: 18),
                    label: Text(l10n.tryAgain2),
                  ),
                ],
              )
            else
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(_time(message.createdAt),
                      style: TextStyle(fontSize: AppTextSize.caption, color: AppColors.secondaryText)),
                  if (message.isSending) ...[
                    const SizedBox(width: AppSpace.xs),
                    Icon(Icons.access_time, size: 15, color: AppColors.secondaryText),
                  ],
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _AssistantBubble extends StatelessWidget {
  const _AssistantBubble({required this.message, required this.onCard, this.onOption});

  final AiChatMessage message;
  final ValueChanged<AiCard> onCard;
  final ValueChanged<String>? onOption;

  @override
  Widget build(BuildContext context) {
    final options = message.clarification?.options ?? const <String>[];
    final sources = message.sources.where((s) => !s.isGeneralKnowledge || message.generalInformation.isEmpty);
    // Anita's pose follows the answer: asking back, a confirmed answer, or
    // her everyday look. Her look never changes what the answer says.
    final expression = options.isNotEmpty
        ? AnitaExpression.question
        : message.verified
            ? AnitaExpression.happy
            : AnitaExpression.normal;
    return Align(
      alignment: Alignment.centerLeft,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpace.sm),
            child: AnitaAvatar(key: ValueKey('anita-${expression.name}'), expression: expression, size: 40),
          ),
          Flexible(child: _buildBubble(context, options, sources)),
        ],
      ),
    );
  }

  Widget _buildBubble(BuildContext context, List<String> options, Iterable<AiSource> sources) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpace.md),
      constraints: _bubbleConstraints(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.lg, vertical: AppSpace.md),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(AppRadius.lg),
                topRight: Radius.circular(AppRadius.lg),
                bottomLeft: Radius.circular(3),
                bottomRight: Radius.circular(14),
              ),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(AnitaBrand.name,
                    style: TextStyle(fontSize: AppTextSize.caption, fontWeight: FontWeight.w700,
                        color: AppColors.primaryGreen)),
                const SizedBox(height: AppSpace.xs),
                SelectableText(
                  message.text,
                  style: TextStyle(fontSize: AppTextSize.body, height: 1.35, color: AppColors.primaryText),
                ),
                if (message.generalInformation.isNotEmpty && message.generalInformation != message.text) ...[
                  const SizedBox(height: AppSpace.sm),
                  _GeneralInfo(text: message.generalInformation),
                ],
                if (!message.verified) ...[
                  const SizedBox(height: AppSpace.sm),
                  Text(l10n.someDetailsCouldNotBeConfirmed,
                      style: TextStyle(fontSize: AppTextSize.small, color: AppColors.warning)),
                ],
                if (message.cards.isNotEmpty) ...[
                  const SizedBox(height: AppSpace.sm),
                  Wrap(
                    spacing: AppSpace.sm,
                    runSpacing: AppSpace.xs,
                    children: [
                      for (final card in message.cards.take(6))
                        OutlinedButton(
                          key: ValueKey('ai-card-${card.type}-${card.id}'),
                          onPressed: () => onCard(card),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.primaryGreen,
                            side: BorderSide(color: AppColors.primaryGreen),
                            minimumSize: const Size(48, 40),
                            padding: const EdgeInsets.symmetric(horizontal: AppSpace.md),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.xl)),
                          ),
                          child: Text(card.label),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          if (sources.isNotEmpty) ...[
            const SizedBox(height: AppSpace.xs),
            Wrap(
              spacing: AppSpace.xs,
              runSpacing: AppSpace.xs,
              children: [for (final source in sources) _SourceChip(source: source)],
            ),
          ],
          if (options.isNotEmpty) ...[
            const SizedBox(height: AppSpace.sm),
            Wrap(
              spacing: AppSpace.sm,
              runSpacing: AppSpace.sm,
              children: [
                for (final option in options)
                  _SuggestionChip(label: option, onTap: onOption == null ? null : () => onOption!(option)),
              ],
            ),
          ],
          const SizedBox(height: AppSpace.xs),
          Text(_time(message.createdAt),
              style: TextStyle(fontSize: AppTextSize.caption, color: AppColors.secondaryText)),
        ],
      ),
    );
  }
}

class _GeneralInfo extends StatelessWidget {
  const _GeneralInfo({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpace.md),
      decoration: BoxDecoration(
        color: AppColors.elevatedSurface,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.generalInformationNotBagsakaniData,
              style: TextStyle(fontSize: AppTextSize.caption, fontWeight: FontWeight.w700,
                  color: AppColors.secondaryText)),
          const SizedBox(height: AppSpace.xs),
          Text(text, style: TextStyle(fontSize: AppTextSize.small, height: 1.35, color: AppColors.primaryText)),
        ],
      ),
    );
  }
}

class _SourceChip extends StatelessWidget {
  const _SourceChip({required this.source});

  final AiSource source;

  IconData get _icon {
    if (source.isDocumentation) return Icons.menu_book_outlined;
    if (source.isMarketplaceData) return Icons.insights_outlined;
    if (source.isAccountData) return Icons.person_outline_rounded;
    return Icons.eco_outlined;
  }

  void _showDetails(BuildContext context) {
    final asOf = source.asOf;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Icon(_icon, color: AppColors.primaryGreen),
                const SizedBox(width: AppSpace.sm),
                Expanded(child: Text(source.label, style: context.text.titleMedium)),
              ]),
              const SizedBox(height: AppSpace.md),
              Text(source.description, style: context.text.bodyMedium),
              if (asOf != null) ...[
                const SizedBox(height: AppSpace.sm),
                Text(l10n.asOf(asOf.year, asOf.month.toString().padLeft(2, '0'), asOf.day.toString().padLeft(2, '0'), _time(asOf)),
                    style: context.text.bodySmall),
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: l10n.source2(source.label),
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.pill),
        onTap: () => _showDetails(context),
        child: Container(
          constraints: const BoxConstraints(minHeight: 32),
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.sm, vertical: AppSpace.xs),
          decoration: BoxDecoration(
            color: AppColors.primaryBackground,
            borderRadius: BorderRadius.circular(AppRadius.pill),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(_icon, size: 14, color: AppColors.secondaryText),
              const SizedBox(width: AppSpace.xs),
              Flexible(
                child: Text(source.label, maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: AppTextSize.caption, color: AppColors.secondaryText)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Anita is thinking": her thinking pose and three pulsing dots (static when the
/// system asks for reduced motion).
class _TypingBubble extends StatefulWidget {
  const _TypingBubble();

  @override
  State<_TypingBubble> createState() => _TypingBubbleState();
}

class _TypingBubbleState extends State<_TypingBubble> with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1200));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (reduce) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Semantics(
        liveRegion: true,
        label: l10n.isThinking(AnitaBrand.shortName),
        excludeSemantics: true,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            const Padding(
              padding: EdgeInsets.only(right: AppSpace.sm, bottom: AppSpace.md),
              child: AnitaAvatar(expression: AnitaExpression.thinking, size: 48),
            ),
            Flexible(
              child: Container(
                key: const ValueKey('ai-typing'),
                margin: const EdgeInsets.only(bottom: AppSpace.md),
                padding: const EdgeInsets.symmetric(horizontal: AppSpace.lg, vertical: AppSpace.md),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(child: Text(l10n.isThinking(AnitaBrand.shortName), style: context.text.bodySmall)),
                    const SizedBox(width: AppSpace.sm),
                    AnimatedBuilder(
                      animation: _controller,
                      builder: (context, _) => Row(
                        mainAxisSize: MainAxisSize.min,
                        children: List.generate(3, (i) {
                          final phase = (_controller.value * 3 - i).clamp(0.0, 1.0);
                          final opacity = 0.3 + 0.7 * (phase < 0.5 ? phase * 2 : (1 - phase) * 2);
                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 2),
                            child: Opacity(
                              opacity: _controller.isAnimating ? opacity : 0.7,
                              child: Container(
                                width: 7,
                                height: 7,
                                decoration: BoxDecoration(color: AppColors.primaryGreen, shape: BoxShape.circle),
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The user's saved conversations, a page at a time, with rename and delete.
/// Pops a conversation to open it, or [newConversation].
class _HistorySheet extends StatefulWidget {
  const _HistorySheet({required this.controller});

  static const String newConversation = '__new__';

  final AiChatController controller;

  @override
  State<_HistorySheet> createState() => _HistorySheetState();
}

class _HistorySheetState extends State<_HistorySheet> {
  final List<AiConversationSummary> _items = [];
  int _page = 0;
  bool _hasMore = true;
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadMore();
  }

  Future<void> _loadMore({bool reset = false}) async {
    if (_loading) return;
    setState(() {
      _loading = true;
      _error = null;
      if (reset) {
        _items.clear();
        _page = 0;
        _hasMore = true;
      }
    });
    try {
      final page = await widget.controller.loadHistory(page: _page + 1);
      if (!mounted) return;
      setState(() {
        _page += 1;
        _items.addAll(page.items.where((item) => _items.every((existing) => existing.id != item.id)));
        _hasMore = page.hasMore;
      });
    } on AiChatException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _toast(String message, {bool error = false}) {
    ScaffoldMessenger.of(context).showAppSnackBar(
        SnackBar(content: Text(message), backgroundColor: error ? AppColors.error : null));
  }

  Future<void> _rename(AiConversationSummary item) async {
    final title = await showDialog<String>(
      context: context,
      builder: (_) => _RenameDialog(initial: item.title),
    );
    if (title == null || title.trim().isEmpty || title.trim() == item.title || !mounted) return;
    try {
      final saved = await widget.controller.rename(item.id, title);
      if (!mounted) return;
      setState(() {
        final index = _items.indexWhere((i) => i.id == item.id);
        if (index >= 0) _items[index] = _items[index].copyWith(title: saved.title);
      });
    } on AiChatException catch (error) {
      if (mounted) _toast(error.message, error: true);
    }
  }

  Future<void> _delete(AiConversationSummary item) async {
    final ok = await confirmAction(
      context,
      title: l10n.deleteThisConversation,
      message: l10n.andItsMessagesWillBeDeleted(item.title.isEmpty ? l10n.conversation : item.title),
      confirmLabel: l10n.delete,
      destructive: true,
    );
    if (!ok) return;
    try {
      await widget.controller.deleteFromHistory(item.id);
      if (mounted) setState(() => _items.removeWhere((i) => i.id == item.id));
    } on AiChatException catch (error) {
      if (mounted) _toast(error.message, error: true);
    }
  }

  String _when(DateTime time) {
    final now = DateTime.now();
    if (time.year == now.year && time.month == now.month && time.day == now.day) return l10n.today(_time(time));
    final months = [l10n.monthJan, l10n.monthFeb, l10n.monthMar, l10n.monthApr, l10n.monthMay, l10n.monthJun, l10n.monthJul, l10n.monthAug, l10n.monthSep, l10n.monthOct, l10n.monthNov, l10n.monthDec];
    return '${months[time.month - 1]} ${time.day}, ${_time(time)}';
  }

  Widget _content() {
    if (_items.isEmpty && _loading) {
      return Padding(
        padding: const EdgeInsets.all(AppSpace.xl),
        child: Center(child: CircularProgressIndicator(color: AppColors.primaryGreen)),
      );
    }
    if (_items.isEmpty && _error != null) {
      return SingleChildScrollView(
        child: StateView.error(
          compact: true,
          title: l10n.couldnTLoadYourConversations,
          message: _error,
          actionLabel: l10n.tryAgain2,
          onAction: () => _loadMore(reset: true),
        ),
      );
    }
    if (_items.isEmpty) {
      return SingleChildScrollView(
        child: StateView.empty(
          compact: true,
          title: l10n.noConversationsYet,
          message: l10n.yourQuestionsToWillAppearHere(AnitaBrand.name),
          icon: Icons.forum_outlined,
        ),
      );
    }
    final footer = _hasMore || _error != null ? 1 : 0;
    return ListView.separated(
      shrinkWrap: true,
      itemCount: _items.length + footer,
      separatorBuilder: (_, _) => Divider(height: 1, color: AppColors.border),
      itemBuilder: (context, i) {
        if (i >= _items.length) {
          return Padding(
            padding: const EdgeInsets.all(AppSpace.md),
            child: Center(
              child: _loading
                  ? SizedBox(width: 24, height: 24,
                      child: CircularProgressIndicator(strokeWidth: 2.4, color: AppColors.primaryGreen))
                  : TextButton(
                      key: const ValueKey('ai-history-more'),
                      onPressed: _loadMore,
                      child: Text(_error != null ? l10n.tryAgain2 : l10n.loadMore),
                    ),
            ),
          );
        }
        final item = _items[i];
        final current = item.id == widget.controller.conversationId;
        return ListTile(
          key: ValueKey('ai-history-${item.id}'),
          selected: current,
          selectedTileColor: AppColors.elevatedSurface,
          leading: Icon(Icons.chat_outlined, color: AppColors.primaryGreen),
          title: Text(item.title.isEmpty ? l10n.conversation : item.title, maxLines: 1, overflow: TextOverflow.ellipsis),
          subtitle: Text(_when(item.updatedAt)),
          trailing: PopupMenuButton<String>(
            key: ValueKey('ai-history-menu-${item.id}'),
            tooltip: l10n.conversationOptions,
            icon: Icon(Icons.more_vert_rounded, color: AppColors.secondaryText),
            onSelected: (action) => action == 'rename' ? _rename(item) : _delete(item),
            itemBuilder: (_) => [
              PopupMenuItem(
                value: 'rename',
                child: ListTile(leading: Icon(Icons.edit_outlined), title: Text(l10n.rename), contentPadding: EdgeInsets.zero),
              ),
              PopupMenuItem(
                value: 'delete',
                child: ListTile(
                  leading: Icon(Icons.delete_outline_rounded, color: AppColors.error),
                  title: Text(l10n.delete, style: TextStyle(color: AppColors.error)),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
          onTap: () => Navigator.pop(context, item),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.75),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpace.xl, AppSpace.lg, AppSpace.md, AppSpace.sm),
              child: Row(
                children: [
                  Expanded(child: Text(l10n.conversations, style: context.text.titleMedium)),
                  TextButton.icon(
                    key: const ValueKey('ai-new-conversation'),
                    onPressed: () => Navigator.pop(context, _HistorySheet.newConversation),
                    icon: const Icon(Icons.add_rounded),
                    label: Text(l10n.newLabel),
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: AppColors.border),
            Flexible(child: _content()),
          ],
        ),
      ),
    );
  }
}

class _RenameDialog extends StatefulWidget {
  const _RenameDialog({required this.initial});

  final String initial;

  @override
  State<_RenameDialog> createState() => _RenameDialogState();
}

class _RenameDialogState extends State<_RenameDialog> {
  late final TextEditingController _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    final value = _controller.text.trim();
    if (value.isNotEmpty) Navigator.pop(context, value);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(l10n.renameConversation),
      content: TextField(
        key: const ValueKey('ai-rename-field'),
        controller: _controller,
        autofocus: true,
        maxLength: 80,
        textInputAction: TextInputAction.done,
        onSubmitted: (_) => _save(),
        onChanged: (_) => setState(() {}),
        decoration: InputDecoration(hintText: l10n.conversationName),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
        TextButton(
          key: const ValueKey('ai-rename-save'),
          onPressed: _controller.text.trim().isEmpty ? null : _save,
          child: Text(l10n.save),
        ),
      ],
    );
  }
}
