import 'package:alpha_track/screens/auth_screen/access_request_screen/controller/access_request_controller.dart';
import 'package:alpha_track/utils/app_colors/app_colors.dart';
import 'package:alpha_track/utils/app_string/app_string.dart';
import 'package:alpha_track/utils/app_text_styles/app_text_styles.dart';
import 'package:alpha_track/widgets/ds/ds_auth_header.dart';
import 'package:alpha_track/widgets/ds/ds_buttons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_otp_text_field/flutter_otp_text_field.dart';
import 'package:get/get.dart';

/// Confirms the requester owns the email before the company sees the request.
class AccessRequestOtpScreen extends StatelessWidget {
  AccessRequestOtpScreen({super.key});
  final AccessRequestController controller = Get.find<AccessRequestController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DsAuthHeader(
                title: 'accessReqVerifyTitle'.tr,
                subtitle: 'accessReqVerifySub'
                    .trParams({'email': controller.submittedEmail}),
              ),
              const SizedBox(height: 32),
              OtpTextField(
                numberOfFields: 6,
                borderColor: AppColors.stroke,
                focusedBorderColor: AppColors.primary,
                fillColor: AppColors.surface,
                filled: true,
                keyboardType: TextInputType.number,
                showFieldAsBox: true,
                borderRadius: BorderRadius.circular(12),
                onCodeChanged: controller.updateOtp,
                onSubmit: (code) {
                  controller.updateOtp(code);
                  controller.verify();
                },
              ),
              const SizedBox(height: 20),
              Center(
                child: Obx(() {
                  if (controller.resendIn.value > 0) {
                    return Text(
                      'accessReqResendIn'.trParams(
                        {'seconds': '${controller.resendIn.value}'},
                      ),
                      style: AppTextStyles.body
                          .copyWith(color: AppColors.textMuted),
                    );
                  }
                  return TextButton(
                    onPressed:
                        controller.isResending.value ? null : controller.resend,
                    child: Text(
                      AppString.resendOtp.tr,
                      style: AppTextStyles.bodySemibold
                          .copyWith(color: AppColors.primary),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 28),
              Obx(
                () => PrimaryButton(
                  label: 'accessReqVerifyButton'.tr,
                  isTranslate: false,
                  isLoading: controller.isVerifying.value,
                  onTap: controller.verify,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
