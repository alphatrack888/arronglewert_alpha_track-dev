import 'dart:async';

import 'package:alpha_track/core/app_route/app_route.dart';
import 'package:alpha_track/screens/auth_screen/access_request_screen/access_request_errors.dart';
import 'package:alpha_track/services/repository/access_request_repository/access_request_repository.dart';
import 'package:alpha_track/utils/app_colors/app_colors.dart';
import 'package:alpha_track/widgets/app_snackbar/app_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Drives the access-request flow: form → email code → "request sent".
///
/// Registered by the form route's binding and shared with the code screen
/// (pushed on top, so the form route and this controller stay alive). The
/// "sent" screen replaces the whole stack and gets what it needs as
/// arguments, so this controller is disposed by then.
class AccessRequestController extends GetxController {
  static const int resendCooldownSeconds = 60;

  final companyEmail = TextEditingController();
  final name = TextEditingController();
  final email = TextEditingController();
  final phone = TextEditingController();
  final designation = TextEditingController();
  final message = TextEditingController();

  final RxBool isSubmitting = false.obs;
  final RxBool isVerifying = false.obs;
  final RxBool isResending = false.obs;
  final RxString otp = ''.obs;
  final RxInt resendIn = 0.obs;
  final RxString companyName = ''.obs;

  /// The email the code was sent to (the form may be edited afterwards).
  String submittedEmail = '';
  Timer? _resendTimer;

  static final RegExp _emailPattern = RegExp(r'^\S+@\S+\.\S+$');
  // Same rule as the backend (accessrequest.validation.ts).
  static final RegExp _phonePattern = RegExp(r'^\+?[0-9\s\-()]{6,20}$');

  /// Translation key of the first problem, or null if the form is valid.
  String? validateForm() {
    final company = companyEmail.text.trim();
    final own = email.text.trim();
    if (!_emailPattern.hasMatch(company)) return 'accessReqErrCompanyEmail';
    if (name.text.trim().length < 2) return 'accessReqErrName';
    if (!_emailPattern.hasMatch(own)) return 'accessReqErrEmail';
    if (own.toLowerCase() == company.toLowerCase()) {
      return 'accessReqErrSameEmail';
    }
    if (!_phonePattern.hasMatch(phone.text.trim())) return 'accessReqErrPhone';
    return null;
  }

  Future<void> submit() async {
    if (isSubmitting.value) return;
    final problem = validateForm();
    if (problem != null) {
      AppSnackBar.error(problem.tr);
      return;
    }

    isSubmitting(true);
    final result = await AccessRequestRepository.submit(
      companyEmail: companyEmail.text.trim().toLowerCase(),
      name: name.text.trim(),
      email: email.text.trim().toLowerCase(),
      phone: phone.text.trim(),
      designation: designation.text.trim(),
      message: message.text.trim(),
    );
    isSubmitting(false);

    if (!result.success) {
      AppSnackBar.error(accessRequestErrorKey(result).tr);
      return;
    }

    submittedEmail = email.text.trim().toLowerCase();
    companyName.value = (result.data?['companyName'] as String?) ?? '';
    otp.value = '';
    _startResendCooldown();
    AppSnackBar.customMessage('accessReqCodeSent'.tr, color: AppColors.mediumBlue);
    Get.toNamed(AppRoute.accessRequestOtpScreen);
  }

  void updateOtp(String code) => otp.value = code;

  Future<void> verify() async {
    if (isVerifying.value) return;
    if (submittedEmail.isEmpty) {
      Get.back();
      return;
    }
    if (!RegExp(r'^\d{6}$').hasMatch(otp.value)) {
      AppSnackBar.error('otpInvalid'.tr);
      return;
    }

    isVerifying(true);
    final result = await AccessRequestRepository.verify(
      email: submittedEmail,
      otp: otp.value,
    );
    isVerifying(false);

    if (!result.success) {
      AppSnackBar.error(accessRequestErrorKey(result).tr);
      if (accessRequestNeedsResubmit(result)) {
        // Nothing left to verify; let them fix the form and send again.
        Get.back();
      }
      return;
    }

    final company = (result.data?['companyName'] as String?) ?? companyName.value;
    Get.offAllNamed(
      AppRoute.accessRequestSentScreen,
      arguments: {'companyName': company, 'email': submittedEmail},
    );
  }

  Future<void> resend() async {
    if (isResending.value || resendIn.value > 0 || submittedEmail.isEmpty) {
      return;
    }
    isResending(true);
    final result = await AccessRequestRepository.resendOtp(email: submittedEmail);
    isResending(false);

    if (!result.success) {
      AppSnackBar.error(accessRequestErrorKey(result).tr);
      if (accessRequestNeedsResubmit(result)) Get.back();
      return;
    }
    otp.value = '';
    _startResendCooldown();
    AppSnackBar.customMessage('accessReqCodeSent'.tr, color: AppColors.mediumBlue);
  }

  void _startResendCooldown() {
    _resendTimer?.cancel();
    resendIn.value = resendCooldownSeconds;
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (resendIn.value <= 1) {
        resendIn.value = 0;
        t.cancel();
      } else {
        resendIn.value--;
      }
    });
  }

  @override
  void onClose() {
    _resendTimer?.cancel();
    companyEmail.dispose();
    name.dispose();
    email.dispose();
    phone.dispose();
    designation.dispose();
    message.dispose();
    super.onClose();
  }
}
