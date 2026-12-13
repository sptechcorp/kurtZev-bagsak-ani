import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../screens/cart/cart_screen.dart';
import '../screens/chat/conversations_screen.dart';
import '../screens/home/notification_screen.dart';
import '../services/cart_service.dart';
import '../services/notification_service.dart';
import '../theme/app_colors.dart';
import 'motion.dart';
import '../guides/tour_target.dart';

import 'package:bagsak_ani/theme/app_tokens.dart';
import 'package:bagsak_ani/localization/l10n.dart';
/// The buyer's top-right navigation: Cart, Messages, Notifications.
///
/// These used to sit in the bottom bar (Cart and Chat) and in the Home header
/// (the bell). They are defined once here so every buyer surface shows the
/// same three buttons, opening the same existing screens — no duplicate
/// routes and no second Cart or Messages entry anywhere else.
///
/// Seller Mode has its own header buttons in the seller dashboard and never
/// shows a Cart, so buyer and seller navigation stay separate.
class TopNavActions extends StatelessWidget {
  /// Compact enough for three buttons plus a greeting on a small phone,
  /// and still the minimum comfortable tap target.
  static const double _size = 48;

  const TopNavActions({super.key, this.cartTourId});

  /// When set, a "How it works" guide can point at the Cart button alone.
  final String? cartTourId;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (cartTourId != null) TourTarget(id: cartTourId!, child: _cartButton(context)) else _cartButton(context),
        SizedBox(width: AppSpace.sm),
        _messagesButton(context),
        SizedBox(width: AppSpace.sm),
        TourTarget(id: 'nav-notifications', child: _notificationsButton(context)),
      ],
    );
  }

  // The existing Cart screen, with the live item count from CartService.
  Widget _cartButton(BuildContext context) {
    // Listens to the one shared CartService, like the bell listens to the
    // notification service, so the count is live on any buyer screen.
    return ListenableBuilder(
      listenable: cartService,
      builder: (context, _) {
        final count = cartService.count;
        return _iconButton(
          key: const ValueKey('top-nav-cart'),
          icon: Icons.shopping_cart_outlined,
          semanticLabel: count > 0 ? l10n.cart(count) : l10n.cart2,
          tooltip: l10n.cart2,
          badgeCount: count,
          badgeColor: AppColors.brightAccent,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ChangeNotifierProvider.value(
                value: cartService,
                child: const CartScreen(),
              ),
            ),
          ),
        );
      },
    );
  }

  // The existing Messages/Chat screen.
  Widget _messagesButton(BuildContext context) {
    return _iconButton(
      key: const ValueKey('top-nav-messages'),
      icon: Icons.chat_bubble_outline,
      semanticLabel: l10n.messages,
      tooltip: l10n.messages,
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const ConversationsScreen()),
      ),
    );
  }

  // The existing Notifications screen, with its real unread count.
  Widget _notificationsButton(BuildContext context) {
    return ListenableBuilder(
      listenable: notificationService,
      builder: (context, _) {
        final count = notificationService.unreadCount;
        return _iconButton(
          key: const ValueKey('top-nav-notifications'),
          icon: Icons.notifications_none,
          semanticLabel: count > 0
              ? l10n.notificationsUnread(count)
              : l10n.notifications,
          tooltip: l10n.notifications,
          badgeCount: count,
          badgeColor: AppColors.error,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const NotificationScreen()),
          ),
        );
      },
    );
  }

  /// One bordered, square icon button — the same treatment the bell already
  /// had on Home, sized so all three fit beside a greeting on a small phone.
  Widget _iconButton({
    required Key key,
    required IconData icon,
    required String semanticLabel,
    required String tooltip,
    required VoidCallback onTap,
    int badgeCount = 0,
    Color? badgeColor,
  }) {
    return PressScale(
      key: key,
      pressedScale: 0.94,
      child: Material(
        color: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          side: BorderSide(color: AppColors.border),
        ),
        child: Tooltip(
          message: tooltip,
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            onTap: onTap,
            child: Semantics(
              button: true,
              label: semanticLabel,
              excludeSemantics: true,
              child: SizedBox(
                width: _size,
                height: _size,
                child: Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.center,
                  children: [
                    Icon(icon, size: 25, color: AppColors.primaryGreen),
                    if (badgeCount > 0)
                      Positioned(
                        top: 4,
                        right: 4,
                        // Pops in when it first appears and pulses each time
                        // the count changes (an item added, a new notification).
                        child: PopOnChange(
                          value: badgeCount,
                          popIn: true,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: AppSpace.xs),
                            constraints: const BoxConstraints(
                              minWidth: 18,
                              minHeight: 18,
                            ),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: badgeColor ?? AppColors.error,
                              borderRadius: BorderRadius.circular(AppRadius.sm),
                              border: Border.all(
                                color: AppColors.surface,
                                width: 1.5,
                              ),
                            ),
                            child: Text(
                              badgeCount > 99 ? '99+' : '$badgeCount',
                              style: TextStyle(
                                color: AppColors.onPrimary,
                                fontSize: AppTextSize.caption,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
