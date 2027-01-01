import '../services/customer_api_client.dart';
import 'app_language.dart';

/// Translates an API failure; server messages are only available in English.
String apiErrorMessage(AppLocalizations l10n, CustomerApiException error) {
  return switch (error.code) {
    'network_unavailable' || 'network-request-failed' => l10n.errorNetwork,
    'request_timeout' => l10n.errorTimeout,
    'invalid_server_response' => l10n.errorInvalidResponse,
    'authentication_required' ||
    'invalid_firebase_token' ||
    'missing_firebase_token' => l10n.errorSessionExpired,
    'customer_suspended' => l10n.errorSuspended,
    'account_on_hold' => l10n.accountOnHold,
    'state_unavailable' => l10n.errorStateUnavailable,
    'invalid_email' => l10n.invalidEmail,
    'invalid_pin_code' => l10n.invalidPin,
    'invalid_profile_image' => l10n.photoTypeError,
    'invalid_profile' || 'invalid_request' => l10n.errorInvalidDetails,
    _ => l10n.errorGeneric,
  };
}
