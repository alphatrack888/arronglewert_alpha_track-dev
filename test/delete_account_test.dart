import 'package:alpha_track/core/app_translation/app_translation.dart';
import 'package:alpha_track/screens/profile_screen/settings_screen/delete_account/delete_account_service.dart';
import 'package:alpha_track/services/api/api_call_result.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('every delete-account error key exists in every locale', () {
    final keys = AppTranslation().keys;
    const used = {
      'deleteAccWrongPassword',
      'deleteAccSessionExpired',
      'deleteAccFailed',
      'noInternet',
    };
    for (final locale in ['english', 'german', 'arabic', 'romanian']) {
      final missing = used.difference(keys[locale]!.keys.toSet());
      expect(missing, isEmpty, reason: '$locale is missing $missing');
    }
  });

  test('maps failures to messages', () {
    expect(deleteAccountErrorKey(ApiCallResult.fail(statusCode: 400)),
        'deleteAccWrongPassword');
    expect(deleteAccountErrorKey(ApiCallResult.fail(statusCode: 401)),
        'deleteAccSessionExpired');
    expect(
        deleteAccountErrorKey(ApiCallResult.fail(kind: ApiFailureKind.network)),
        'noInternet');
    expect(deleteAccountErrorKey(ApiCallResult.fail(statusCode: 500)),
        'deleteAccFailed');
  });
}
