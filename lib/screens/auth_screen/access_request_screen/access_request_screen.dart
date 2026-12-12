import 'package:alpha_track/core/app_route/app_route.dart';
import 'package:alpha_track/screens/auth_screen/access_request_screen/controller/access_request_controller.dart';
import 'package:alpha_track/utils/app_colors/app_colors.dart';
import 'package:alpha_track/utils/app_string/app_string.dart';
import 'package:alpha_track/utils/app_text_styles/app_text_styles.dart';
import 'package:alpha_track/widgets/app_text_field/app_text_field.dart';
import 'package:alpha_track/widgets/ds/ds_auth_header.dart';
import 'package:alpha_track/widgets/ds/ds_buttons.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Replaces self sign-up: accounts are created by the company, so the
/// person asks their company for one.
class AccessRequestScreen extends StatelessWidget {
  AccessRequestScreen({super.key});
  final AccessRequestController controller = Get.find<AccessRequestController>();

  Widget _field({
    required String label,
    required String hint,
    required TextEditingController textController,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    int? maxLines,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.bodyMedium),
        const SizedBox(height: 8),
        CustomTextField(
          hintText: hint,
          height: maxLines == null ? 52 : null,
          maxLines: maxLines,
          controller: textController,
          prefixIcon: icon,
          backgroundColor: AppColors.surface,
          borderColor: AppColors.stroke,
          borderRadius: 12,
          hintTextColor: AppColors.textMuted,
          keyboardType: keyboardType,
        ),
        const SizedBox(height: 20),
      ],
    );
  }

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
                title: 'requestAccess'.tr,
                subtitle: 'accessReqSub'.tr,
              ),
              const SizedBox(height: 32),
              //! Company (identified by the email it signs in with)
              _field(
                label: 'accessReqCompanyEmail'.tr,
                hint: 'accessReqCompanyEmailHint'.tr,
                textController: controller.companyEmail,
                icon: LucideIcons.building2,
                keyboardType: TextInputType.emailAddress,
              ),
              Transform.translate(
                offset: const Offset(0, -12),
                child: Text(
                  'accessReqCompanyEmailHelp'.tr,
                  style: AppTextStyles.body.copyWith(
                    color: AppColors.textMuted,
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              _field(
                label: AppString.fullName.tr,
                hint: AppString.enterYourFullName.tr,
                textController: controller.name,
                icon: LucideIcons.user,
                keyboardType: TextInputType.name,
              ),
              _field(
                label: 'accessReqYourEmail'.tr,
                hint: 'enterYourEmail'.tr,
                textController: controller.email,
                icon: LucideIcons.mail,
                keyboardType: TextInputType.emailAddress,
              ),
              _field(
                label: AppString.contactNumber.tr,
                hint: AppString.enterYourContactNumber.tr,
                textController: controller.phone,
                icon: LucideIcons.phone,
                keyboardType: TextInputType.phone,
              ),
              _field(
                label: 'accessReqDesignationOptional'.tr,
                hint: AppString.enterYourDesignation.tr,
                textController: controller.designation,
                icon: LucideIcons.idCard,
                keyboardType: TextInputType.name,
              ),
              _field(
                label: 'accessReqMessage'.tr,
                hint: 'accessReqMessageHint'.tr,
                textController: controller.message,
                icon: LucideIcons.messageSquare,
                keyboardType: TextInputType.multiline,
                maxLines: 3,
              ),
              const SizedBox(height: 8),
              Obx(
                () => PrimaryButton(
                  label: 'accessReqSend'.tr,
                  isTranslate: false,
                  isLoading: controller.isSubmitting.value,
                  onTap: controller.submit,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    AppString.alreadyhaveAnAccount.tr,
                    style: AppTextStyles.body
                        .copyWith(color: AppColors.textSecondary),
                  ),
                  const SizedBox(width: 5),
                  InkWell(
                    onTap: () => Get.offNamed(AppRoute.loginScreen),
                    splashColor: Colors.transparent,
                    highlightColor: Colors.transparent,
                    child: Text(
                      AppString.login.tr,
                      style: AppTextStyles.bodySemibold
                          .copyWith(color: AppColors.primary),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
