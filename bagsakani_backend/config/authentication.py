from rest_framework.authentication import SessionAuthentication
from rest_framework_simplejwt.authentication import JWTAuthentication
from rest_framework_simplejwt.exceptions import InvalidToken, TokenError
from rest_framework_simplejwt.serializers import TokenRefreshSerializer
from rest_framework_simplejwt.settings import api_settings

from accounts.password_change import check_api_request


def token_predates_revocation(user, token):
    """
    True when ``token`` (access or refresh) was issued before the user's
    sessions were revoked (User.sessions_revoked_at, set by a password
    reset). Compared in whole seconds, like the token's ``iat``.
    """
    revoked_at = getattr(user, 'sessions_revoked_at', None)
    if revoked_at is None:
        return False
    issued_at = token.get('iat')
    if issued_at is None:
        return True
    return int(issued_at) < int(revoked_at.timestamp())


class OptionalJWTAuthentication(JWTAuthentication):
    """
    Same as JWTAuthentication, except a present-but-stale (expired/invalid)
    access token never turns into a hard failure on its own.

    DRF runs authentication before permission checks, so plain
    JWTAuthentication raising on a stale token blocks the request before a
    view's own permission_classes get a say -- even on endpoints that
    explicitly document GET as public (e.g. the product and category list
    views use "Safe methods (GET) are public" permission classes). Access
    tokens only live a day, so any buyer opening the app after that sees a
    401 and an empty product list instead of the public listing, even though
    they were never required to be logged in to browse.

    Returning None here makes DRF treat the request as anonymous, exactly as
    if no token had been sent -- the view's permission_classes then decide
    normally. Endpoints that actually require authentication still reject
    the (now-anonymous) request with 401, so the Flutter client's existing
    refresh-and-retry flow is unaffected.

    Tokens issued before the user's sessions were revoked count as stale.

    An account still on a temporary password gets 403
    password_change_required outside the few endpoints it may use
    (accounts.password_change).
    """

    def authenticate(self, request):
        try:
            result = super().authenticate(request)
        except (InvalidToken, TokenError):
            return None
        if result is not None:
            check_api_request(request, result[0])
        return result

    def get_user(self, validated_token):
        user = super().get_user(validated_token)
        if token_predates_revocation(user, validated_token):
            raise InvalidToken('Session has been revoked.')
        return user


class PasswordCheckingSessionAuthentication(SessionAuthentication):
    """DRF's session sign-in (admin, browsable API), with the same temporary-password rule."""

    def authenticate(self, request):
        result = super().authenticate(request)
        if result is not None:
            check_api_request(request, result[0])
        return result


class RevocationAwareTokenRefreshSerializer(TokenRefreshSerializer):
    """SimpleJWT's refresh, refusing refresh tokens issued before a revocation."""

    def validate(self, attrs):
        from django.contrib.auth import get_user_model

        refresh = self.token_class(attrs['refresh'])
        user_id = refresh.payload.get(api_settings.USER_ID_CLAIM)
        user = get_user_model().objects.filter(**{api_settings.USER_ID_FIELD: user_id}).first()
        if user is None:
            # The account was deleted. SimpleJWT's own lookup would raise
            # DoesNotExist (a 500), which the app reads as "server busy" and
            # keeps retrying; a 401 signs the app out cleanly instead.
            raise InvalidToken('This account no longer exists.')
        if token_predates_revocation(user, refresh):
            raise InvalidToken('Session has been revoked.')
        return super().validate(attrs)
