import 'package:alpha_track/services/api/api_call_result.dart';

/// Backend `errorCode`s for access requests (time-tracker
/// accessrequest.constants.ts) mapped to translation keys.
const Map<String, String> accessRequestErrorKeys = {
  'ACCESS_REQUEST_COMPANY_NOT_FOUND': 'accessReqErrCompanyNotFound',
  'ACCESS_REQUEST_ACCOUNT_EXISTS': 'accessReqErrAccountExists',
  'ACCESS_REQUEST_BLOCKED': 'accessReqErrBlocked',
  'ACCESS_REQUEST_ALREADY_PENDING': 'accessReqErrPending',
  'ACCESS_REQUEST_IN_PROGRESS': 'accessReqErrInProgress',
  'ACCESS_REQUEST_NOT_AWAITING_VERIFICATION': 'accessReqErrNotAwaiting',
  'ACCESS_REQUEST_OTP_INVALID': 'accessReqErrOtpInvalid',
  'ACCESS_REQUEST_OTP_EXPIRED': 'accessReqErrOtpExpired',
  'ACCESS_REQUEST_OTP_TOO_MANY_ATTEMPTS': 'accessReqErrOtpAttempts',
  'ACCESS_REQUEST_RESEND_COOLDOWN': 'accessReqErrResendCooldown',
  'ACCESS_REQUEST_TOO_MANY_REQUESTS': 'accessReqErrTooMany',
};

/// Translation key to show for a failed access-request call.
String accessRequestErrorKey(ApiCallResult<dynamic> result) {
  final mapped = accessRequestErrorKeys[result.errorCode];
  if (mapped != null) return mapped;
  if (result.kind == ApiFailureKind.network ||
      result.kind == ApiFailureKind.timeout) {
    return 'noInternet';
  }
  // Route-level rate limit (no errorCode) or anything else over the limit.
  if (result.statusCode == 429) return 'accessReqErrTooMany';
  if (result.kind == ApiFailureKind.validation) return 'accessReqErrInvalid';
  return 'errGeneric';
}

/// The request no longer exists server-side: go back to the form.
bool accessRequestNeedsResubmit(ApiCallResult<dynamic> result) =>
    result.errorCode == 'ACCESS_REQUEST_NOT_AWAITING_VERIFICATION' ||
    result.errorCode == 'ACCESS_REQUEST_COMPANY_NOT_FOUND' ||
    result.errorCode == 'ACCESS_REQUEST_ACCOUNT_EXISTS' ||
    result.errorCode == 'ACCESS_REQUEST_BLOCKED';
