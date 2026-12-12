import 'package:alpha_track/core/app_translation/app_translation.dart';
import 'package:alpha_track/screens/auth_screen/access_request_screen/access_request_errors.dart';
import 'package:alpha_track/screens/auth_screen/access_request_screen/controller/access_request_controller.dart';
import 'package:alpha_track/services/api/api_call_result.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('access request error mapping', () {
    // The translation test only sees literal 'key'.tr; these keys are looked
    // up through a map, so check them here.
    test('every mapped key exists in every locale', () {
      final keys = AppTranslation().keys;
      final used = {
        ...accessRequestErrorKeys.values,
        'accessReqErrTooMany',
        'accessReqErrInvalid',
        'noInternet',
        'errGeneric',
      };
      for (final locale in ['english', 'german', 'arabic', 'romanian']) {
        final missing = used.difference(keys[locale]!.keys.toSet());
        expect(missing, isEmpty, reason: '$locale is missing $missing');
      }
    });

    test('maps backend codes, network failures and plain 429s', () {
      expect(
        accessRequestErrorKey(ApiCallResult.fail(
          errorCode: 'ACCESS_REQUEST_BLOCKED',
          statusCode: 403,
        )),
        'accessReqErrBlocked',
      );
      expect(
        accessRequestErrorKey(ApiCallResult.fail(kind: ApiFailureKind.network)),
        'noInternet',
      );
      // Route-level rate limit responses carry no errorCode.
      expect(
        accessRequestErrorKey(ApiCallResult.fail(statusCode: 429)),
        'accessReqErrTooMany',
      );
      expect(
        accessRequestErrorKey(ApiCallResult.fail(statusCode: 500)),
        'errGeneric',
      );
    });

    test('only "nothing left to verify" errors send the user back to the form', () {
      expect(
        accessRequestNeedsResubmit(ApiCallResult.fail(
            errorCode: 'ACCESS_REQUEST_NOT_AWAITING_VERIFICATION')),
        isTrue,
      );
      expect(
        accessRequestNeedsResubmit(
            ApiCallResult.fail(errorCode: 'ACCESS_REQUEST_OTP_INVALID')),
        isFalse,
      );
    });
  });

  group('access request form validation', () {
    late AccessRequestController c;

    setUp(() {
      c = AccessRequestController();
      c.companyEmail.text = 'owner@acme.com';
      c.name.text = 'Jane Doe';
      c.email.text = 'jane@example.com';
      c.phone.text = '+49 151 1234567';
    });

    test('accepts a complete form (designation and message optional)', () {
      expect(c.validateForm(), isNull);
    });

    test('rejects a bad company email first', () {
      c.companyEmail.text = 'acme';
      expect(c.validateForm(), 'accessReqErrCompanyEmail');
    });

    test('rejects using the company email as your own', () {
      c.email.text = 'OWNER@acme.com';
      expect(c.validateForm(), 'accessReqErrSameEmail');
    });

    test('rejects a short name and a bad phone', () {
      c.name.text = 'J';
      expect(c.validateForm(), 'accessReqErrName');
      c.name.text = 'Jane';
      c.phone.text = 'abc';
      expect(c.validateForm(), 'accessReqErrPhone');
    });
  });
}
