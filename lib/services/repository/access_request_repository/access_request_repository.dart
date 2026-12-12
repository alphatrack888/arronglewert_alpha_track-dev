import 'dart:async';
import 'dart:io';

import 'package:alpha_track/core/api_urls/api_urls.dart';
import 'package:alpha_track/services/api/api_call_result.dart';
import 'package:alpha_track/services/api/api_services.dart';
import 'package:alpha_track/utils/app_log/app_log.dart';
import 'package:alpha_track/utils/app_log/error_log.dart';
import 'package:dio/dio.dart';

/// Public (no account) calls for employee access requests.
///
/// Uses the raw Dio client instead of [ApiServices.apiPostServices] so the
/// screen decides what to show: each failure carries the backend's
/// `errorCode` (see access_request_errors.dart) instead of a global
/// snackbar with English server text.
class AccessRequestRepository {
  AccessRequestRepository._();

  /// Sends the request; the backend emails a 6-digit code to [email].
  /// On success `data` has `companyName` and `otpExpiresInSeconds`.
  static Future<ApiCallResult<Map<String, dynamic>>> submit({
    required String companyEmail,
    required String name,
    required String email,
    required String phone,
    String? designation,
    String? message,
  }) {
    return _post('submit', ApiUrls.accessRequest, {
      'companyEmail': companyEmail,
      'name': name,
      'email': email,
      'phone': phone,
      if (designation != null && designation.isNotEmpty)
        'designation': designation,
      if (message != null && message.isNotEmpty) 'message': message,
    });
  }

  /// Confirms the email; only then does the company see the request.
  /// On success `data` has `status` ("pending") and `companyName`.
  static Future<ApiCallResult<Map<String, dynamic>>> verify({
    required String email,
    required String otp,
  }) {
    return _post('verify', ApiUrls.accessRequestVerify, {
      'email': email,
      'otp': otp,
    });
  }

  static Future<ApiCallResult<Map<String, dynamic>>> resendOtp({
    required String email,
  }) {
    return _post('resendOtp', ApiUrls.accessRequestResendOtp, {
      'email': email,
    });
  }

  static Future<ApiCallResult<Map<String, dynamic>>> _post(
    String label,
    String url,
    Map<String, dynamic> body,
  ) async {
    try {
      final response =
          await ApiServices.instance.api.sendRequest.post(url, data: body);
      final status = response.statusCode ?? 0;
      final data = response.data;

      if (status >= 200 && status < 300 && data is Map && data['success'] == true) {
        final payload = data['data'];
        return ApiCallResult.ok(
          payload is Map ? Map<String, dynamic>.from(payload) : <String, dynamic>{},
        );
      }
      return ApiCallResult.fail(
        userMessage: extractApiMessage(data),
        errorCode: extractApiErrorCode(data),
        statusCode: status,
        kind: failureKindFromStatusCode(status),
      );
    } on SocketException catch (e) {
      errorLog('accessRequest.$label socket', e);
      return ApiCallResult.fail(kind: ApiFailureKind.network);
    } on TimeoutException catch (e) {
      errorLog('accessRequest.$label timeout', e);
      return ApiCallResult.fail(kind: ApiFailureKind.timeout);
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      appLog('accessRequest.$label DioException status=$status');
      if (e.response == null) {
        return ApiCallResult.fail(kind: ApiFailureKind.network);
      }
      return ApiCallResult.fail(
        userMessage: extractApiMessage(e.response?.data),
        errorCode: extractApiErrorCode(e.response?.data),
        statusCode: status,
        kind: failureKindFromStatusCode(status),
      );
    } catch (e) {
      errorLog('accessRequest.$label unexpected', e);
      return ApiCallResult.fail(kind: ApiFailureKind.unknown);
    }
  }
}
