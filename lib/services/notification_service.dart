import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../models/follow.dart';
import '../models/notification_item.dart';
import 'api_service.dart';

// Screens for deep linking
import '../screens/orders/orders_screen.dart';
import '../screens/seller/seller_orders_screen.dart';
import '../screens/seller/seller_product_screen.dart';
import '../screens/chat/chat_with_seller_screen.dart';
import '../screens/chat/conversations_screen.dart';
import '../screens/product/product_detail_screen.dart';
import '../screens/reviews/seller_reviews_screen.dart';
import '../screens/social/follow_list_screen.dart';
import '../screens/profile/buyer_subscription_screen.dart';
import '../screens/seller/subscription_screen.dart';
import 'package:bagsak_ani/localization/l10n.dart';

class NotificationService extends ChangeNotifier {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final ApiService _api = ApiService();

  // Global navigator key for notification navigation from any context
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  List<NotificationItem> _notifications = [];
  int _unreadCount = 0;
  bool _isLoading = false;
  String? _fcmToken;

  List<NotificationItem> get notifications => _notifications;

  /// Drops the signed-out account's notifications and badge from memory.
  void resetForSignOut() {
    _notifications = [];
    _unreadCount = 0;
    _isLoading = false;
    notifyListeners();
  }
  int get unreadCount => _unreadCount;
  bool get isLoading => _isLoading;
  String? get fcmToken => _fcmToken;

  /// Lets tests stand in for the push token a phone would provide.
  @visibleForTesting
  set debugFcmToken(String? token) => _fcmToken = token;

  /// Phone push notifications are switched off for now: the Firebase
  /// project the old app used belongs to the previous developer, and the
  /// new one is not set up for these app ids yet. Nothing is sent to a
  /// phone; the in-app list ([fetchNotifications]) works as before. When
  /// push is added back it sets [_fcmToken] here and [registerDeviceToken]
  /// sends it on as before.
  Future<void> initialize() async {}

  /// Registers or refreshes current device token with Django backend
  Future<void> registerDeviceToken() async {
    if (_fcmToken == null || _fcmToken!.isEmpty) {
      debugPrint('[NotificationService] No FCM token available to register.');
      await syncLanguage();
      return;
    }

    try {
      final platformName = defaultTargetPlatform == TargetPlatform.android
          ? 'android'
          : defaultTargetPlatform == TargetPlatform.iOS
              ? 'ios'
              : 'web';

      await _api.post('/api/notifications/device-token/', body: {
        'token': _fcmToken,
        'platform': platformName,
      });
      debugPrint('[NotificationService] Registered device token successfully with backend.');
    } catch (e) {
      debugPrint('[NotificationService] Error registering device token: $e');
    }
    await syncLanguage();
  }

  /// Tells the backend which language to write push and in-app
  /// notifications in (Settings → Language). Older servers ignore the field.
  Future<void> syncLanguage() async {
    if (!await _api.isAuthenticated()) return;
    await updatePreferences({'language': localeController.language.code});
  }

  /// Deactivates device token on Django backend (e.g. during logout)
  Future<void> unregisterDeviceToken() async {
    if (_fcmToken == null || _fcmToken!.isEmpty) return;

    try {
      await _api.delete('/api/notifications/device-token/', body: {
        'token': _fcmToken,
      });
      debugPrint('[NotificationService] Unregistered device token on logout.');
    } catch (e) {
      debugPrint('[NotificationService] Error unregistering device token: $e');
    }
  }

  /// The error from the last [fetchNotifications] that failed, cleared by
  /// the next one that works, so a failed load never reads as "none yet".
  Object? lastFetchError;

  /// Fetches latest notifications and unread count from backend
  Future<List<NotificationItem>> fetchNotifications() async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _api.get('/api/notifications/');
      lastFetchError = null;
      if (response is Map && response['notifications'] is List) {
        _unreadCount = response['unread_count'] is int ? response['unread_count'] : 0;
        final list = response['notifications'] as List;
        _notifications = list
            .map((item) => NotificationItem.fromJson(item as Map<String, dynamic>))
            .toList();
      }
    } catch (e) {
      debugPrint('[NotificationService] Error fetching notifications: $e');
      lastFetchError = e;
    } finally {
      _isLoading = false;
      notifyListeners();
    }

    return _notifications;
  }

  /// Marks a specific notification as read
  Future<bool> markAsRead(int id) async {
    try {
      await _api.patch('/api/notifications/$id/read/');
      final idx = _notifications.indexWhere((n) => n.id == id);
      if (idx != -1 && !_notifications[idx].isRead) {
        if (_unreadCount > 0) _unreadCount--;
        _notifications[idx] = NotificationItem(
          id: _notifications[idx].id,
          title: _notifications[idx].title,
          message: _notifications[idx].message,
          notificationType: _notifications[idx].notificationType,
          data: _notifications[idx].data,
          productId: _notifications[idx].productId,
          productName: _notifications[idx].productName,
          productImage: _notifications[idx].productImage,
          relatedOrderId: _notifications[idx].relatedOrderId,
          relatedOrderNumber: _notifications[idx].relatedOrderNumber,
          relatedMessageId: _notifications[idx].relatedMessageId,
          distanceKm: _notifications[idx].distanceKm,
          distanceTier: _notifications[idx].distanceTier,
          interestScore: _notifications[idx].interestScore,
          isRead: true,
          pushStatus: _notifications[idx].pushStatus,
          timeAgo: _notifications[idx].timeAgo,
          createdAt: _notifications[idx].createdAt,
        );
        notifyListeners();
      }
      return true;
    } catch (e) {
      debugPrint('[NotificationService] Error marking as read: $e');
      return false;
    }
  }

  /// Removes one notification from this person's list for good.
  Future<bool> clearNotification(int id) async {
    try {
      await _api.delete('/api/notifications/$id/');
      final idx = _notifications.indexWhere((n) => n.id == id);
      if (idx != -1) {
        if (!_notifications[idx].isRead && _unreadCount > 0) _unreadCount--;
        _notifications.removeAt(idx);
        notifyListeners();
      }
      return true;
    } catch (e) {
      debugPrint('[NotificationService] Error clearing notification: $e');
      return false;
    }
  }

  /// Removes every notification from this person's list for good.
  Future<bool> clearAll() async {
    try {
      await _api.post('/api/notifications/clear-all/');
      _notifications.clear();
      _unreadCount = 0;
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('[NotificationService] Error clearing notifications: $e');
      return false;
    }
  }

  /// Marks all notifications as read
  Future<bool> markAllAsRead() async {
    try {
      await _api.post('/api/notifications/mark-all-read/');
      _unreadCount = 0;
      for (var i = 0; i < _notifications.length; i++) {
        final n = _notifications[i];
        _notifications[i] = NotificationItem(
          id: n.id,
          title: n.title,
          message: n.message,
          notificationType: n.notificationType,
          data: n.data,
          productId: n.productId,
          productName: n.productName,
          productImage: n.productImage,
          relatedOrderId: n.relatedOrderId,
          relatedOrderNumber: n.relatedOrderNumber,
          relatedMessageId: n.relatedMessageId,
          distanceKm: n.distanceKm,
          distanceTier: n.distanceTier,
          interestScore: n.interestScore,
          isRead: true,
          pushStatus: n.pushStatus,
          timeAgo: n.timeAgo,
          createdAt: n.createdAt,
        );
      }
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('[NotificationService] Error marking all as read: $e');
      return false;
    }
  }

  /// Fetches notification preferences
  Future<Map<String, dynamic>?> fetchPreferences() async {
    try {
      final res = await _api.get('/api/notifications/preferences/');
      if (res is Map<String, dynamic>) {
        return res;
      }
    } catch (e) {
      debugPrint('[NotificationService] Error fetching preferences: $e');
    }
    return null;
  }

  /// Updates notification preferences
  Future<bool> updatePreferences(Map<String, dynamic> updates) async {
    try {
      await _api.patch('/api/notifications/preferences/', body: updates);
      return true;
    } catch (e) {
      debugPrint('[NotificationService] Error updating preferences: $e');
      return false;
    }
  }

  /// Navigates to appropriate destination screen based on NotificationItem
  Future<void> handleNotificationTap(BuildContext context, NotificationItem item) async {
    if (!item.isRead) {
      await markAsRead(item.id);
    }

    if (!context.mounted) return;

    final data = Map<String, dynamic>.from(item.data);
    data['notification_type'] = item.notificationType;
    if (item.productId != null) data['product_id'] = item.productId;
    if (item.relatedOrderId != null) data['order_id'] = item.relatedOrderId;
    if (item.relatedMessageId != null) data['message_id'] = item.relatedMessageId;

    handlePayloadNavigation(data, explicitContext: context);
  }

  /// Deep-links to appropriate screen from payload map
  void handlePayloadNavigation(Map<String, dynamic> data, {BuildContext? explicitContext}) {
    final navContext = explicitContext ?? navigatorKey.currentContext;
    if (navContext == null) {
      debugPrint('[NotificationService] Cannot navigate: navigation context is null.');
      return;
    }

    final screen = (data['screen'] ?? '').toString().toLowerCase();
    final notifType = (data['notification_type'] ?? '').toString().toUpperCase();

    debugPrint('[NotificationService] Navigating for screen: $screen, type: $notifType');

    // 0. Seller product reminders (low stock, listing expiring, scheduled sale)
    if (screen == 'seller_products' ||
        notifType == 'LOW_STOCK_REMINDER' ||
        notifType == 'LISTING_EXPIRATION_REMINDER') {
      Navigator.push(
        navContext,
        MaterialPageRoute(builder: (_) => const SellerProductScreen()),
      );
      return;
    }

    // 1. Seller Orders (New Order received by seller)
    if (screen == 'seller_order_detail' || screen == 'seller_orders' || notifType == 'NEW_ORDER') {
      Navigator.push(
        navContext,
        MaterialPageRoute(builder: (_) => const SellerOrdersScreen()),
      );
      return;
    }

    // 2. Buyer Order Details / Orders
    if (screen == 'order_details' ||
        screen == 'orders' ||
        notifType == 'ORDER_CONFIRMED' ||
        notifType == 'ORDER_HARVESTED' ||
        notifType == 'ORDER_SHIPPED' ||
        notifType == 'ORDER_OUT_FOR_DELIVERY' ||
        notifType == 'ORDER_DELIVERED' ||
        notifType == 'ORDER_CANCELLED' ||
        notifType == 'ORDER_UPDATE' ||
        notifType == 'PREORDER_AVAILABLE') {
      Navigator.push(
        navContext,
        MaterialPageRoute(builder: (_) => const OrdersScreen()),
      );
      return;
    }

    // 3. Buyer Reviews received by the seller
    if (screen == 'seller_reviews' || notifType == 'NEW_REVIEW') {
      final sellerId = int.tryParse(data['seller_id']?.toString() ?? '');
      if (sellerId != null) {
        Navigator.push(
          navContext,
          MaterialPageRoute(
            builder: (_) => SellerReviewsScreen(sellerId: sellerId),
          ),
        );
      }
      return;
    }

    // 3b. New follower: the recipient's own Followers list, newest first, so
    // the new follower is at the top with a Follow-back button.
    if (screen == 'followers' || notifType == 'NEW_FOLLOWER') {
      final userId = int.tryParse(data['user_id']?.toString() ?? '');
      if (userId != null) {
        Navigator.push(
          navContext,
          MaterialPageRoute(
            builder: (_) => FollowListScreen(userId: userId, kind: FollowListKind.followers),
          ),
        );
      }
      return;
    }

    // 4. Chat Messages
    if (screen == 'chat' || notifType == 'NEW_CHAT_MESSAGE') {
      final convId = int.tryParse(data['conversation_id']?.toString() ?? '');
      final senderName = data['sender_name']?.toString() ?? l10n.chat;
      if (convId != null) {
        Navigator.push(
          navContext,
          MaterialPageRoute(
            builder: (_) => ChatWithSellerScreen(
              conversationId: convId,
              sellerName: senderName,
            ),
          ),
        );
      } else {
        Navigator.push(
          navContext,
          MaterialPageRoute(builder: (_) => const ConversationsScreen()),
        );
      }
      return;
    }

    // 5. Product Details (Bagsak Presyo & Recommendations)
    if (screen == 'product_detail' ||
        notifType == 'BAGSAK_PRESYO' ||
        notifType == 'NEW_HARVEST' ||
        notifType == 'PRODUCT_RECOMMENDATION') {
      final prodId = int.tryParse(data['product_id']?.toString() ?? '');
      if (prodId != null) {
        Navigator.push(
          navContext,
          MaterialPageRoute(
            builder: (_) => ProductDetailScreen(productId: prodId),
          ),
        );
      }
      return;
    }

    // 6. Subscription Reminders & Lifecycle
    if (screen == 'buyer_subscription') {
      Navigator.push(
        navContext,
        MaterialPageRoute(builder: (_) => const BuyerSubscriptionScreen()),
      );
      return;
    }
    if (screen == 'subscription' ||
        notifType == 'SUBSCRIPTION_RENEWAL_REMINDER' ||
        notifType == 'SUBSCRIPTION_RENEWED' ||
        notifType == 'SUBSCRIPTION_EXPIRED') {
      Navigator.push(
        navContext,
        MaterialPageRoute(builder: (_) => const SubscriptionScreen()),
      );
      return;
    }

    // Default fallback: open Orders if order number is present
    if (data['order_number'] != null || data['order_id'] != null) {
      Navigator.push(
        navContext,
        MaterialPageRoute(builder: (_) => const OrdersScreen()),
      );
    }
  }
}

final NotificationService notificationService = NotificationService();

