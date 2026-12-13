import 'package:flutter/material.dart';
import '../../models/notification_item.dart';
import '../../services/notification_service.dart';
import 'package:bagsak_ani/widgets/app_snackbar.dart';
import '../../theme/app_colors.dart';
import '../../widgets/skeleton/skeleton_layouts.dart';
import '../../widgets/motion.dart';

import 'package:bagsak_ani/theme/app_tokens.dart';
import 'package:bagsak_ani/widgets/state_view.dart';
import 'package:bagsak_ani/utils/error_text.dart';
import 'package:bagsak_ani/localization/l10n.dart';
import '../../widgets/app_back_button.dart';
class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});


  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  /// Rows animate in on the first load only, not each time they scroll back.
  final _entranceGate = EntranceGate();

  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    // After the first frame: the fetch notifies the shared service, and the
    // unread badge in the top bar is already listening to it.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _loadNotifications();
    });
  }

  Future<void> _loadNotifications() async {
    setState(() => _isLoading = true);
    await notificationService.fetchNotifications();
    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _handleNotificationTap(NotificationItem item) async {
    if (!item.isRead) {
      await notificationService.markAsRead(item.id);
      if (mounted) setState(() {});
    }

    if (!mounted) return;
    await notificationService.handleNotificationTap(context, item);
  }

  void _showNotificationSettings() => NotificationSettingsSheet.show(context);

  @override
  Widget build(BuildContext context) {
    final notifications = notificationService.notifications;

    return Scaffold(
      backgroundColor: AppColors.primaryBackground,
      body: SafeArea(
        child: Column(
          children: [
            // HEADER
            Container(
              color: AppColors.surface,
              padding: const EdgeInsets.fromLTRB(AppSpace.xs, AppSpace.sm, AppSpace.sm, AppSpace.sm),
              child: Row(
                children: [
                  const AppBackButton(),
                  Expanded(
                    child: Text(
                      l10n.notifications,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.titleLarge!.copyWith(color: AppColors.primaryGreen),
                    ),
                  ),
                  if (notifications.isNotEmpty)
                    TextButton(
                      key: const Key('clear-all-notifications'),
                      onPressed: _confirmClearAll,
                      child: Text(l10n.clearAllNotifications),
                    ),
                  IconButton(
                    tooltip: l10n.notificationSettings,
                    onPressed: _showNotificationSettings,
                    icon: Icon(
                      Icons.settings_outlined,
                      color: AppColors.primaryGreen,
                      size: 26,
                    ),
                  ),
                ],
              ),
            ),

            if (notifications.any((n) => !n.isRead))
              Container(
                width: double.infinity,
                color: AppColors.surface,
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.fromLTRB(AppSpace.lg, 0, AppSpace.sm, AppSpace.sm),
                child: TextButton.icon(
                  onPressed: () async {
                    await notificationService.markAllAsRead();
                    if (mounted) setState(() {});
                  },
                  icon: const Icon(Icons.done_all_rounded, size: 22),
                  label: Text(l10n.markAllAsRead),
                ),
              ),

            // NOTIFICATION LIST
            Expanded(
              // Skeleton only on a cold load: notifications already held by the
              // shared service stay on screen while a refresh runs.
              child: _isLoading && notifications.isEmpty
                  ? SkeletonList(
                      padding: const EdgeInsets.symmetric(vertical: AppSpace.sm),
                      itemCount: 7,
                      semanticLabel: l10n.loadingNotifications,
                      separator: Divider(height: 1, color: AppColors.border),
                      itemBuilder: (_, _) => const SkeletonNotificationTile(),
                    )
                  : notifications.isEmpty
                      ? (notificationService.lastFetchError != null
                          ? Center(
                              child: SingleChildScrollView(
                                child: StateView.offline(
                                  title: l10n.couldNotLoadNotifications,
                                  message: friendlyError(
                                      notificationService.lastFetchError,
                                      l10n.checkYourInternetConnectionThenTry),
                                  onAction: _loadNotifications,
                                ),
                              ),
                            )
                          : _buildEmptyState())
                      : RefreshIndicator(
                          color: AppColors.primaryGreen,
                          onRefresh: _loadNotifications,
                          child: ListView.separated(
                            padding: const EdgeInsets.symmetric(vertical: AppSpace.sm),
                            itemCount: notifications.length,
                            separatorBuilder: (_, _) => Divider(
                              height: 1,
                              color: AppColors.border,
                            ),
                            itemBuilder: (context, index) {
                              final notif = notifications[index];
                              return Entrance(
                                stagger: true,
                                animate: _entranceGate.animate,
                                child: Dismissible(
                                  key: ValueKey('notice-${notif.id}'),
                                  background: _clearBackground(Alignment.centerLeft),
                                  secondaryBackground: _clearBackground(Alignment.centerRight),
                                  onDismissed: (_) => _clearOne(notif),
                                  child: _buildNotificationTile(notif),
                                ),
                              );
                            },
                          ),
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _clearBackground(Alignment alignment) {
    return Container(
      color: AppColors.errorSoft,
      alignment: alignment,
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.lg),
      child: Icon(Icons.delete_outline_rounded, color: AppColors.error),
    );
  }

  Future<void> _clearOne(NotificationItem notif) async {
    final ok = await notificationService.clearNotification(notif.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showAppSnackBar(
      SnackBar(content: Text(ok ? l10n.notificationCleared : l10n.couldNotSavePleaseTryAgain)),
    );
    if (!ok) await _loadNotifications();
  }

  Future<void> _confirmClearAll() async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.clearAllNotificationsTitle),
        content: Text(l10n.clearAllNotificationsBody),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.cancel)),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l10n.clearAllNotifications)),
        ],
      ),
    );
    if (yes != true || !mounted) return;
    final ok = await notificationService.clearAll();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showAppSnackBar(
      SnackBar(content: Text(ok ? l10n.notificationsCleared : l10n.couldNotSavePleaseTryAgain)),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: SingleChildScrollView(
        child: StateView.empty(
          title: l10n.noNotificationsYet,
          message: l10n.orderUpdatesAndBagsakPresyoAlerts,
          icon: Icons.notifications_none_outlined,
        ),
      ),
    );
  }

  Widget _buildNotificationTile(NotificationItem notif) {
    IconData iconData;
    Color iconColor;
    Color iconBg;

    switch (notif.notificationType) {
      case 'ORDER_CONFIRMED':
      case 'ORDER_HARVESTED':
      case 'ORDER_SHIPPED':
      case 'ORDER_OUT_FOR_DELIVERY':
      case 'ORDER_DELIVERED':
      case 'ORDER_UPDATE':
        iconData = Icons.local_shipping_outlined;
        iconColor = AppColors.brightAccent;
        iconBg = AppColors.elevatedSurface;
        break;
      case 'ORDER_CANCELLED':
        iconData = Icons.cancel_outlined;
        iconColor = AppColors.error;
        iconBg = AppColors.errorSoft;
        break;
      case 'NEW_ORDER':
        iconData = Icons.receipt_long_outlined;
        iconColor = AppColors.primaryGreen;
        iconBg = AppColors.elevatedSurface;
        break;
      case 'NEW_CHAT_MESSAGE':
        iconData = Icons.chat_bubble_outline_rounded;
        iconColor = AppColors.brightAccent;
        iconBg = AppColors.elevatedSurface;
        break;
      case 'BAGSAK_PRESYO':
        iconData = Icons.local_fire_department_rounded;
        iconColor = AppColors.warning;
        iconBg = AppColors.warningSoft;
        break;
      case 'PRODUCT_RECOMMENDATION':
        iconData = Icons.eco_outlined;
        iconColor = AppColors.primaryGreen;
        iconBg = AppColors.elevatedSurface;
        break;
      case 'NEW_FOLLOWER':
        iconData = Icons.person_add_alt_1_rounded;
        iconColor = AppColors.primaryGreen;
        iconBg = AppColors.elevatedSurface;
        break;
      case 'SUBSCRIPTION_RENEWAL_REMINDER':
      case 'SUBSCRIPTION_RENEWED':
      case 'SUBSCRIPTION_EXPIRED':
        iconData = Icons.stars_rounded;
        iconColor = AppColors.primaryGreen;
        iconBg = AppColors.elevatedSurface;
        break;
      default:
        iconData = Icons.notifications_active_outlined;
        iconColor = AppColors.warning;
        iconBg = AppColors.warningSoft;
    }

    return InkWell(
      onTap: () => _handleNotificationTap(notif),
      child: Container(
        color: notif.isRead ? AppColors.surface : AppColors.elevatedSurface,
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.lg, vertical: AppSpace.lg),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icon
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: iconBg,
                shape: BoxShape.circle,
              ),
              child: Icon(iconData, color: iconColor, size: 24),
            ),
            const SizedBox(width: AppSpace.md),

            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          notif.title,
                          style: TextStyle(
                            color: AppColors.primaryText,
                            fontSize: AppTextSize.body,
                            fontWeight: notif.isRead ? FontWeight.w600 : FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpace.sm),
                      Text(
                        notif.timeAgo,
                        style: TextStyle(
                          color: AppColors.secondaryText,
                          fontSize: AppTextSize.caption,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpace.xs),
                  Text(
                    notif.message,
                    style: TextStyle(
                      color: AppColors.primaryText,
                      fontSize: AppTextSize.body,
                      height: 1.35,
                    ),
                  ),
                  if (notif.formattedDistance != null) ...[
                    const SizedBox(height: AppSpace.sm),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.location_on_outlined, size: 18, color: AppColors.primaryGreen),
                        const SizedBox(width: AppSpace.xs),
                        Text(
                          notif.formattedDistance!,
                          style: TextStyle(
                            color: AppColors.primaryGreen,
                            fontSize: AppTextSize.small,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),

            IconButton(
              key: ValueKey('clear-notice-${notif.id}'),
              tooltip: l10n.clearNotification,
              visualDensity: VisualDensity.compact,
              onPressed: () => _clearOne(notif),
              icon: Icon(Icons.close_rounded, size: 20, color: AppColors.secondaryText),
            ),

            // Unread dot
            if (!notif.isRead) ...[
              const SizedBox(width: AppSpace.sm),
              Container(
                width: 10,
                height: 10,
                margin: const EdgeInsets.only(top: AppSpace.sm),
                decoration: BoxDecoration(
                  color: AppColors.primaryGreen,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// The notification switches, saved to the account. Opened from the
/// Notifications screen and from Settings.
class NotificationSettingsSheet extends StatefulWidget {
  const NotificationSettingsSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
      builder: (ctx) => const NotificationSettingsSheet(),
    );
  }

  @override
  State<NotificationSettingsSheet> createState() => _NotificationSettingsSheetState();
}

class _NotificationSettingsSheetState extends State<NotificationSettingsSheet> {
  bool _isLoading = true;
  bool _isSaving = false;

  bool _pushNotifications = true;
  bool _orderUpdates = true;
  bool _chatMessages = true;
  bool _bagsakPresyo = true;
  bool _productRecommendations = true;
  bool _subscriptionAlerts = true;

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    try {
      final prefs = await notificationService.fetchPreferences();
      if (prefs != null && mounted) {
        setState(() {
          _pushNotifications = prefs['push_notifications'] ?? true;
          _orderUpdates = prefs['order_updates'] ?? true;
          _chatMessages = prefs['chat_messages'] ?? true;
          _bagsakPresyo = prefs['bagsak_presyo'] ?? true;
          _productRecommendations = prefs['product_recommendations'] ?? true;
          _subscriptionAlerts = prefs['subscription_alerts'] ?? true;
          _isLoading = false;
        });
        return;
      }
    } catch (_) {}

    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _updatePreference(String key, bool value) async {
    setState(() => _isSaving = true);
    final success = await notificationService.updatePreferences({key: value});
    if (mounted) {
      setState(() => _isSaving = false);
      if (!success) {
        ScaffoldMessenger.of(context).showAppSnackBar(
          SnackBar(
          content: Text(l10n.couldNotSavePleaseTryAgain),
          backgroundColor: AppColors.error,
        ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 20,
        right: 12,
        top: 12,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.notificationSettings,
                  style: context.text.titleLarge,
                ),
              ),
              IconButton(
                tooltip: l10n.close,
                icon: const Icon(Icons.close, size: 28),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.xs),
          if (_isLoading)
            Center(
              child: Padding(
                padding: EdgeInsets.all(AppSpace.xl),
                child: CircularProgressIndicator(color: AppColors.primaryGreen),
              ),
            )
          else ...[
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              activeThumbColor: AppColors.primaryGreen,
              title: Text(l10n.allowNotifications),
              subtitle: Text(l10n.turnsAllAlertsOnOrOff),
              value: _pushNotifications,
              onChanged: _isSaving
                  ? null
                  : (val) {
                      setState(() => _pushNotifications = val);
                      _updatePreference('push_notifications', val);
                    },
            ),
            const Divider(),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              activeThumbColor: AppColors.primaryGreen,
              title: Text(l10n.orders),
              subtitle: Text(l10n.whenYourOrderChanges),
              value: _orderUpdates,
              onChanged: (_isSaving || !_pushNotifications)
                  ? null
                  : (val) {
                      setState(() => _orderUpdates = val);
                      _updatePreference('order_updates', val);
                    },
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              activeThumbColor: AppColors.primaryGreen,
              title: Text(l10n.chat),
              subtitle: Text(l10n.newMessages),
              value: _chatMessages,
              onChanged: (_isSaving || !_pushNotifications)
                  ? null
                  : (val) {
                      setState(() => _chatMessages = val);
                      _updatePreference('chat_messages', val);
                    },
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              activeThumbColor: AppColors.primaryGreen,
              title: Text(l10n.bagsakPresyoDeals),
              subtitle: Text(l10n.bigDiscountsNearby),
              value: _bagsakPresyo,
              onChanged: (_isSaving || !_pushNotifications)
                  ? null
                  : (val) {
                      setState(() => _bagsakPresyo = val);
                      _updatePreference('bagsak_presyo', val);
                    },
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              activeThumbColor: AppColors.primaryGreen,
              title: Text(l10n.suggestedProducts),
              subtitle: Text(l10n.freshHarvestNearYou),
              value: _productRecommendations,
              onChanged: (_isSaving || !_pushNotifications)
                  ? null
                  : (val) {
                      setState(() => _productRecommendations = val);
                      _updatePreference('product_recommendations', val);
                    },
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              activeThumbColor: AppColors.primaryGreen,
              title: Text(l10n.sellerPlan),
              subtitle: Text(l10n.renewalReminders),
              value: _subscriptionAlerts,
              onChanged: (_isSaving || !_pushNotifications)
                  ? null
                  : (val) {
                      setState(() => _subscriptionAlerts = val);
                      _updatePreference('subscription_alerts', val);
                    },
            ),
          ],
          const SizedBox(height: AppSpace.lg),
        ],
      ),
      ),
    );
  }
}
