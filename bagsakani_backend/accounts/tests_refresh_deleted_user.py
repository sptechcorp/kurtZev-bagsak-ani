"""A refresh token whose account was deleted gets a 401, never a 500."""

from rest_framework import status
from rest_framework.test import APITestCase
from rest_framework_simplejwt.tokens import RefreshToken

from accounts.models import User

REFRESH = '/api/auth/token/refresh/'


class RefreshDeletedUserTests(APITestCase):
    def test_refresh_for_deleted_account_is_401(self):
        user = User.objects.create_user(
            email='gone@example.com', name='Gone', password='Str0ng-pass-123', is_verified=True
        )
        refresh = str(RefreshToken.for_user(user))
        user.delete()

        response = self.client.post(REFRESH, {'refresh': refresh}, format='json')

        self.assertEqual(response.status_code, status.HTTP_401_UNAUTHORIZED)

    def test_refresh_for_existing_account_still_works(self):
        user = User.objects.create_user(
            email='here@example.com', name='Here', password='Str0ng-pass-123', is_verified=True
        )
        refresh = str(RefreshToken.for_user(user))

        response = self.client.post(REFRESH, {'refresh': refresh}, format='json')

        self.assertEqual(response.status_code, status.HTTP_200_OK)
        self.assertIn('access', response.data)
