import 'package:alpha_track/core/app_route/app_route.dart';
import 'package:alpha_track/utils/app_colors/app_colors.dart';
import 'package:alpha_track/utils/app_text_styles/app_text_styles.dart';
import 'package:alpha_track/widgets/ds/ds_buttons.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Shown once the request reached the company. Approval arrives by email
/// (login details); there is nothing to poll in the app.
class AccessRequestSentScreen extends StatelessWidget {
  const AccessRequestSentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final args = Get.arguments is Map ? Get.arguments as Map : const {};
    final companyName = (args['companyName'] as String?)?.trim();
    final email = (args['email'] as String?) ?? '';
    final company = (companyName == null || companyName.isEmpty)
        ? 'accessReqYourCompany'.tr
        : companyName;

    return PopScope(
      // Back would return to a flow that is already finished.
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) Get.offAllNamed(AppRoute.loginScreen);
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Spacer(flex: 2),
                const Icon(
                  LucideIcons.mailCheck,
                  size: 72,
                  color: AppColors.primary,
                ),
                const SizedBox(height: 24),
                Text(
                  'accessReqSentTitle'.tr,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.headline,
                ),
                const SizedBox(height: 12),
                Text(
                  'accessReqSentBody'
                      .trParams({'company': company, 'email': email}),
                  textAlign: TextAlign.center,
                  style: AppTextStyles.subtitle
                      .copyWith(fontSize: 14, height: 1.5),
                ),
                const Spacer(flex: 3),
                PrimaryButton(
                  label: 'accessReqBackToLogin'.tr,
                  isTranslate: false,
                  onTap: () => Get.offAllNamed(AppRoute.loginScreen),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
