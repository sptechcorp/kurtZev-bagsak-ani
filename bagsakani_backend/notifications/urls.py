from django.urls import path
from .views import (
    NotificationListView,
    NotificationReadView,
    NotificationMarkAllReadView,
    NotificationPreferenceView,
    DeviceTokenView,
    NotificationUnreadCountView,
    NotificationClearView,
    NotificationClearAllView,
)

urlpatterns = [
    path('', NotificationListView.as_view(), name='notification_list'),
    path('unread-count/', NotificationUnreadCountView.as_view(), name='notification_unread_count'),
    path('device-token/', DeviceTokenView.as_view(), name='notification_device_token'),
    path('mark-all-read/', NotificationMarkAllReadView.as_view(), name='notification_mark_all_read'),
    path('preferences/', NotificationPreferenceView.as_view(), name='notification_preferences'),
    path('<int:id>/read/', NotificationReadView.as_view(), name='notification_read'),
    path('clear-all/', NotificationClearAllView.as_view(), name='notification_clear_all'),
    path('<int:id>/', NotificationClearView.as_view(), name='notification_clear'),
]

