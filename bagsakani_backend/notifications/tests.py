from decimal import Decimal
from django.contrib.auth import get_user_model
from django.test import TestCase
from rest_framework.test import APIClient
from rest_framework import status

from notifications.models import Notification, NotificationPreference, DeviceToken
from notifications.services import NotificationService
from notifications.fcm_service import send_push_multicast, deactivate_tokens
from orders.models import Order, OrderItem
from sellers.models import SellerProfile
from products.models import Product, Category
from chat.models import Conversation, Message

User = get_user_model()


class NotificationModelAndServiceTests(TestCase):
    def setUp(self):
        self.buyer = User.objects.create_user(
            email='buyer@example.com',
            name='Buyer Bob',
            password='password123',
            role='BUYER'
        )
        self.farmer_user = User.objects.create_user(
            email='farmer@example.com',
            name='Farmer Mar',
            password='password123',
            role='SELLER'
        )
        self.seller_profile = SellerProfile.objects.create(
            user=self.farmer_user,
            shop_name='Mar Farms',
            owner_name='Farmer Mar',
            status='APPROVED'
        )
        self.category = Category.objects.create(name='Vegetables')
        self.product = Product.objects.create(
            seller=self.seller_profile,
            name='Fresh Tomatoes',
            category=self.category,
            price=60.00,
            unit='kg',
            quantity=100
        )



    def test_device_token_creation_and_multicast_mock(self):
        token1 = DeviceToken.objects.create(
            user=self.buyer,
            token='fcm_token_buyer_phone',
            platform='android',
            is_active=True
        )
        token2 = DeviceToken.objects.create(
            user=self.buyer,
            token='fcm_token_buyer_tablet',
            platform='android',
            is_active=True
        )

        res = send_push_multicast(
            tokens=[token1.token, token2.token],
            title="Test Title",
            body="Test Body",
            data={'screen': 'home'},
        )
        self.assertIn(res['mode'], ['mock', 'firebase'])
        self.assertEqual(res['success_count'], 2)

    def test_deactivate_tokens(self):
        token1 = DeviceToken.objects.create(
            user=self.buyer,
            token='invalid_dead_token',
            platform='android',
            is_active=True
        )
        deactivated = deactivate_tokens(['invalid_dead_token'])
        self.assertEqual(deactivated, 1)
        token1.refresh_from_db()
        self.assertFalse(token1.is_active)

    def test_idempotent_event_notifications(self):
        # First call creates notification
        n1 = NotificationService.send_notification(
            recipient=self.buyer,
            title="Order Confirmed",
            message="Your order #123 has been confirmed.",
            notification_type=Notification.NotificationType.ORDER_CONFIRMED,
            event_id="order_123_confirmed"
        )
        self.assertIsNotNone(n1)

        # Duplicate call with identical event_id returns existing record without creating duplicate
        n2 = NotificationService.send_notification(
            recipient=self.buyer,
            title="Order Confirmed",
            message="Your order #123 has been confirmed.",
            notification_type=Notification.NotificationType.ORDER_CONFIRMED,
            event_id="order_123_confirmed"
        )
        self.assertEqual(n1.id, n2.id)
        self.assertEqual(Notification.objects.filter(recipient=self.buyer).count(), 1)

    def test_notification_preference_filtering(self):
        pref, _ = NotificationPreference.objects.get_or_create(user=self.buyer)
        pref.bagsak_presyo_enabled = False
        pref.save()

        notif = NotificationService.send_notification(
            recipient=self.buyer,
            title="Bagsak Presyo!",
            message="Tomatoes are 50% off.",
            notification_type=Notification.NotificationType.BAGSAK_PRESYO,
        )
        # Should be skipped because preference is disabled
        self.assertIsNone(notif)
        self.assertEqual(Notification.objects.filter(recipient=self.buyer).count(), 0)

    def test_order_placed_and_status_notifications(self):
        order = Order.objects.create(
            user=self.buyer,
            order_number='BSA-TEST001',
            status=Order.Status.TO_SHIP,
            total_amount=Decimal('120.00')
        )
        OrderItem.objects.create(
            order=order,
            product=self.product,
            seller=self.seller_profile,
            product_name=self.product.name,
            quantity=Decimal('2.0'),
            price=Decimal('60.00')
        )

        # 1. Notify order placed -> seller receives notification
        NotificationService.notify_order_placed(order)
        seller_notif = Notification.objects.filter(recipient=self.farmer_user).first()
        self.assertIsNotNone(seller_notif)
        self.assertEqual(seller_notif.notification_type, Notification.NotificationType.NEW_ORDER)
        self.assertEqual(seller_notif.related_order, order)

        # 2. Notify order status updated -> buyer receives notification
        NotificationService.notify_order_status_updated(order, Order.Status.TO_RECEIVE)
        buyer_notif = Notification.objects.filter(recipient=self.buyer).first()
        self.assertIsNotNone(buyer_notif)
        self.assertEqual(buyer_notif.notification_type, Notification.NotificationType.ORDER_SHIPPED)

    def test_chat_message_notification_presence_awareness(self):
        conv = Conversation.objects.create(
            buyer=self.buyer,
            farmer=self.farmer_user,
            product=self.product
        )
        msg = Message.objects.create(
            conversation=conv,
            sender=self.farmer_user,
            content="Is this delivery address correct?"
        )

        # If recipient is actively viewing chat, push should be skipped
        res_online = NotificationService.notify_chat_message(
            message=msg,
            recipient=self.buyer,
            is_recipient_in_chat=True
        )
        self.assertIsNone(res_online)

        # If recipient is NOT viewing chat, notification must be generated
        res_offline = NotificationService.notify_chat_message(
            message=msg,
            recipient=self.buyer,
            is_recipient_in_chat=False
        )
        self.assertIsNotNone(res_offline)
        self.assertEqual(res_offline.notification_type, Notification.NotificationType.NEW_CHAT_MESSAGE)
        self.assertIn("Farmer Mar", res_offline.title)


class NotificationAPITests(TestCase):
    def setUp(self):
        self.client = APIClient()
        self.user_a = User.objects.create_user(
            email='user_a@example.com',
            name='User A',
            password='password123'
        )
        self.user_b = User.objects.create_user(
            email='user_b@example.com',
            name='User B',
            password='password123'
        )

    def test_device_token_registration_and_switching(self):
        self.client.force_authenticate(user=self.user_a)
        res = self.client.post('/api/notifications/device-token/', {
            'token': 'device_token_xyz_123',
            'platform': 'android',
            'device_id': 'pixel_8_pro'
        })
        self.assertEqual(res.status_code, status.HTTP_201_CREATED)
        self.assertTrue(DeviceToken.objects.filter(user=self.user_a, token='device_token_xyz_123', is_active=True).exists())

        # Now User B logs into the same physical phone (account switching)
        self.client.force_authenticate(user=self.user_b)
        res_b = self.client.post('/api/notifications/device-token/', {
            'token': 'device_token_xyz_123',
            'platform': 'android',
            'device_id': 'pixel_8_pro'
        })
        self.assertEqual(res_b.status_code, status.HTTP_201_CREATED)

        # Old user A association must be deactivated to prevent notification leakage
        token_a = DeviceToken.objects.get(user=self.user_a, token='device_token_xyz_123')
        self.assertFalse(token_a.is_active)

        # User B association is active
        token_b = DeviceToken.objects.get(user=self.user_b, token='device_token_xyz_123')
        self.assertTrue(token_b.is_active)

    def test_device_token_deactivation_on_logout(self):
        self.client.force_authenticate(user=self.user_a)
        self.client.post('/api/notifications/device-token/', {
            'token': 'token_to_logout',
            'platform': 'android'
        })

        del_res = self.client.delete('/api/notifications/device-token/', {
            'token': 'token_to_logout'
        })
        self.assertEqual(del_res.status_code, status.HTTP_200_OK)
        token_obj = DeviceToken.objects.get(user=self.user_a, token='token_to_logout')
        self.assertFalse(token_obj.is_active)

    def test_user_isolation_and_unread_count(self):
        # Create notifications for User A and User B
        Notification.objects.create(recipient=self.user_a, title="A1", message="Msg A1", is_read=False)
        Notification.objects.create(recipient=self.user_a, title="A2", message="Msg A2", is_read=True)
        Notification.objects.create(recipient=self.user_b, title="B1", message="Msg B1", is_read=False)

        # Authenticate as User A
        self.client.force_authenticate(user=self.user_a)

        # 1. Unread count endpoint
        res_count = self.client.get('/api/notifications/unread-count/')
        self.assertEqual(res_count.status_code, status.HTTP_200_OK)
        self.assertEqual(res_count.data['unread_count'], 1)

        # 2. List notifications - User A must NEVER see User B's notifications
        res_list = self.client.get('/api/notifications/')
        self.assertEqual(res_list.status_code, status.HTTP_200_OK)
        self.assertEqual(len(res_list.data['notifications']), 2)
        titles = [n['title'] for n in res_list.data['notifications']]
        self.assertIn('A1', titles)
        self.assertIn('A2', titles)
        self.assertNotIn('B1', titles)

    def test_mark_as_read_and_mark_all_read(self):
        n1 = Notification.objects.create(recipient=self.user_a, title="N1", message="M1", is_read=False)
        n2 = Notification.objects.create(recipient=self.user_a, title="N2", message="M2", is_read=False)

        self.client.force_authenticate(user=self.user_a)

        # Mark single as read
        patch_res = self.client.patch(f'/api/notifications/{n1.id}/read/')
        self.assertEqual(patch_res.status_code, status.HTTP_200_OK)
        n1.refresh_from_db()
        self.assertTrue(n1.is_read)

        # Mark all as read
        post_res = self.client.post('/api/notifications/mark-all-read/')
        self.assertEqual(post_res.status_code, status.HTTP_200_OK)
        n2.refresh_from_db()
        self.assertTrue(n2.is_read)

    def test_preference_update(self):
        self.client.force_authenticate(user=self.user_a)
        res = self.client.patch('/api/notifications/preferences/', {
            'order_updates_enabled': False,
            'bagsak_presyo_enabled': False,
        })
        self.assertEqual(res.status_code, status.HTTP_200_OK)
        pref = NotificationPreference.objects.get(user=self.user_a)
        self.assertFalse(pref.order_updates_enabled)
        self.assertFalse(pref.bagsak_presyo_enabled)


class NotificationClearTests(TestCase):
    """People clear their own notifications, one or all, and never anyone else's."""

    def setUp(self):
        self.client = APIClient()
        self.a = User.objects.create_user(email='clear_a@example.com', name='A', password='password123')
        self.b = User.objects.create_user(email='clear_b@example.com', name='B', password='password123')

    def test_clear_one_only_own(self):
        mine = Notification.objects.create(recipient=self.a, title='mine', message='m')
        theirs = Notification.objects.create(recipient=self.b, title='theirs', message='t')
        self.client.force_authenticate(user=self.a)
        self.assertEqual(self.client.delete(f'/api/notifications/{theirs.id}/').status_code, status.HTTP_404_NOT_FOUND)
        self.assertTrue(Notification.objects.filter(id=theirs.id).exists())
        self.assertEqual(self.client.delete(f'/api/notifications/{mine.id}/').status_code, status.HTTP_200_OK)
        self.assertFalse(Notification.objects.filter(id=mine.id).exists())

    def test_clear_all_only_own(self):
        Notification.objects.create(recipient=self.a, title='1', message='1')
        Notification.objects.create(recipient=self.a, title='2', message='2')
        Notification.objects.create(recipient=self.b, title='3', message='3')
        self.client.force_authenticate(user=self.a)
        res = self.client.post('/api/notifications/clear-all/')
        self.assertEqual(res.status_code, status.HTTP_200_OK)
        self.assertEqual(Notification.objects.filter(recipient=self.a).count(), 0)
        self.assertEqual(Notification.objects.filter(recipient=self.b).count(), 1)

    def test_needs_sign_in(self):
        self.assertIn(self.client.post('/api/notifications/clear-all/').status_code,
                      (status.HTTP_401_UNAUTHORIZED, status.HTTP_403_FORBIDDEN))
