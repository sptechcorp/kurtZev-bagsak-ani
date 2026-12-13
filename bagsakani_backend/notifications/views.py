from rest_framework import generics, status
from rest_framework.permissions import IsAuthenticated
from rest_framework.response import Response
from rest_framework.views import APIView

from .models import Notification, NotificationPreference, DeviceToken
from .serializers import (
    NotificationSerializer,
    NotificationPreferenceSerializer,
    DeviceTokenSerializer,
)


class DeviceTokenView(APIView):
    """
    POST   /api/notifications/device-token/ - Register or refresh device push token.
    DELETE /api/notifications/device-token/ - Deactivate device push token on logout.
    """
    permission_classes = [IsAuthenticated]

    def post(self, request):
        serializer = DeviceTokenSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)

        token_str = serializer.validated_data['token'].strip()
        platform_str = serializer.validated_data.get('platform', DeviceToken.Platform.ANDROID)
        device_id_str = serializer.validated_data.get('device_id')

        # Prevent cross-account leakage: if this token previously belonged to another user
        # (e.g. phone switched accounts), deactivate the old registration
        DeviceToken.objects.filter(token=token_str).exclude(user=request.user).update(is_active=False)

        device_token, created = DeviceToken.objects.update_or_create(
            user=request.user,
            token=token_str,
            defaults={
                'platform': platform_str,
                'device_id': device_id_str,
                'is_active': True,
            }
        )

        resp_status = status.HTTP_201_CREATED if created else status.HTTP_200_OK
        return Response(DeviceTokenSerializer(device_token).data, status=resp_status)

    def delete(self, request):
        token_str = request.data.get('token') or request.query_params.get('token')
        if not token_str:
            return Response(
                {'detail': 'Token parameter is required to deactivate device.'},
                status=status.HTTP_400_BAD_REQUEST
            )

        updated = DeviceToken.objects.filter(
            user=request.user,
            token=token_str.strip()
        ).update(is_active=False)

        return Response({
            'status': 'ok',
            'message': 'Device token deactivated successfully.',
            'deactivated_count': updated
        }, status=status.HTTP_200_OK)


class NotificationUnreadCountView(APIView):
    """
    GET /api/notifications/unread-count/
    Fast endpoint to retrieve unread notification count.
    """
    permission_classes = [IsAuthenticated]

    def get(self, request):
        count = Notification.objects.filter(
            recipient=request.user,
            is_read=False
        ).count()
        return Response({'unread_count': count})


class NotificationListView(generics.ListAPIView):
    """
    GET /api/notifications/
    Returns authenticated user's notifications sorted newest first.
    Supports ?type=ORDER_CONFIRMED and ?is_read=false query filters.
    Includes unread_count in response metadata.
    """
    serializer_class = NotificationSerializer
    permission_classes = [IsAuthenticated]

    def get_queryset(self):
        queryset = Notification.objects.filter(
            recipient=self.request.user
        ).select_related('product', 'related_order', 'related_message').order_by('-created_at')

        notif_type = self.request.query_params.get('type')
        if notif_type:
            queryset = queryset.filter(notification_type=notif_type.upper())

        is_read_param = self.request.query_params.get('is_read')
        if is_read_param is not None:
            is_read_bool = is_read_param.lower() in ('true', '1', 'yes')
            queryset = queryset.filter(is_read=is_read_bool)

        return queryset

    def list(self, request, *args, **kwargs):
        queryset = self.get_queryset()
        unread_count = Notification.objects.filter(recipient=request.user, is_read=False).count()
        serializer = self.get_serializer(queryset, many=True, context={'request': request})
        return Response({
            'unread_count': unread_count,
            'notifications': serializer.data,
        })


class NotificationReadView(APIView):
    """
    PATCH /api/notifications/<id>/read/
    Marks a specific notification as read.
    """
    permission_classes = [IsAuthenticated]

    def patch(self, request, id):
        try:
            notification = Notification.objects.get(id=id, recipient=request.user)
        except Notification.DoesNotExist:
            return Response({'detail': 'Notification not found.'}, status=status.HTTP_404_NOT_FOUND)

        notification.is_read = True
        notification.save(update_fields=['is_read'])
        return Response({'status': 'ok', 'is_read': True})


class NotificationMarkAllReadView(APIView):
    """
    POST /api/notifications/mark-all-read/
    Marks all of the user's notifications as read.
    """
    permission_classes = [IsAuthenticated]

    def post(self, request):
        updated = Notification.objects.filter(
            recipient=request.user,
            is_read=False
        ).update(is_read=True)
        return Response({'status': 'ok', 'marked_read': updated})


class NotificationPreferenceView(APIView):
    """
    GET  /api/notifications/preferences/ - Get current notification preferences.
    PATCH /api/notifications/preferences/ - Update notification preferences.
    """
    permission_classes = [IsAuthenticated]

    def get(self, request):
        pref, _ = NotificationPreference.objects.get_or_create(user=request.user)
        serializer = NotificationPreferenceSerializer(pref)
        return Response(serializer.data)

    def patch(self, request):
        pref, _ = NotificationPreference.objects.get_or_create(user=request.user)
        serializer = NotificationPreferenceSerializer(pref, data=request.data, partial=True)
        serializer.is_valid(raise_exception=True)
        serializer.save()
        return Response(serializer.data)



class NotificationClearView(APIView):
    """
    DELETE /api/notifications/<id>/
    Removes one of the user's own notifications for good.
    """
    permission_classes = [IsAuthenticated]

    def delete(self, request, id):
        deleted, _ = Notification.objects.filter(id=id, recipient=request.user).delete()
        if not deleted:
            return Response({'detail': 'Notification not found.'}, status=status.HTTP_404_NOT_FOUND)
        return Response({'status': 'ok', 'cleared': 1})


class NotificationClearAllView(APIView):
    """
    POST /api/notifications/clear-all/
    Removes all of the user's own notifications.
    """
    permission_classes = [IsAuthenticated]

    def post(self, request):
        deleted, _ = Notification.objects.filter(recipient=request.user).delete()
        return Response({'status': 'ok', 'cleared': deleted})
