import 'dart:async';
import 'dart:io';

import 'package:alpha_track/core/api_urls/api_urls.dart';
import 'package:alpha_track/services/api/api_call_result.dart';
import 'package:alpha_track/services/api/api_services.dart';
import 'package:alpha_track/utils/app_log/error_log.dart';
import 'package:dio/dio.dart';

/// DELETE /auth/delete-account. The backend checks the password, erases the
/// account's personal data and blocks the login. No global snackbars: the
/// screen shows the outcome.
Future<ApiCallResult<void>> deleteMyAccount({required String password}) async {
  try {
    final response = await ApiServices.instance.api.sendRequest.delete(
      ApiUrls.deleteAccount,
      data: {'password': password},
    );
    final status = response.statusCode ?? 0;
    final data = response.data;
    if (status >= 200 && status < 300 && data is Map && data['success'] == true) {
      return ApiCallResult.ok(null);
    }
    return ApiCallResult.fail(
      userMessage: extractApiMessage(data),
      statusCode: status,
      kind: failureKindFromStatusCode(status),
    );
  } on SocketException catch (e) {
    errorLog('deleteMyAccount socket', e);
    return ApiCallResult.fail(kind: ApiFailureKind.network);
  } on TimeoutException catch (e) {
    errorLog('deleteMyAccount timeout', e);
    return ApiCallResult.fail(kind: ApiFailureKind.timeout);
  } on DioException catch (e) {
    if (e.response == null) {
      return ApiCallResult.fail(kind: ApiFailureKind.network);
    }
    final status = e.response?.statusCode;
    return ApiCallResult.fail(
      userMessage: extractApiMessage(e.response?.data),
      statusCode: status,
      kind: failureKindFromStatusCode(status),
    );
  } catch (e) {
    errorLog('deleteMyAccount unexpected', e);
    return ApiCallResult.fail(kind: ApiFailureKind.unknown);
  }
}

/// Translation key for a failed deletion. The backend answers 400 for a
/// wrong password (the only 400 a valid request can get).
String deleteAccountErrorKey(ApiCallResult<void> result) {
  if (result.kind == ApiFailureKind.network ||
      result.kind == ApiFailureKind.timeout) {
    return 'noInternet';
  }
  if (result.statusCode == 400) return 'deleteAccWrongPassword';
  if (result.statusCode == 401 || result.statusCode == 403) {
    return 'deleteAccSessionExpired';
  }
  return 'deleteAccFailed';
}
