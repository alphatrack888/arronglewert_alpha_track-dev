import 'package:alpha_track/core/app_route/app_route.dart';
import 'package:alpha_track/screens/profile_screen/profile_screen_main/controller/profile_controller.dart';
import 'package:alpha_track/screens/profile_screen/settings_screen/delete_account/delete_account_service.dart';
import 'package:alpha_track/services/push_notification_service/push_notification_service.dart';
import 'package:alpha_track/services/socket_service/socket_service.dart';
import 'package:alpha_track/services/storage_services/storage_services.dart';
import 'package:alpha_track/utils/app_colors/app_colors.dart';
import 'package:alpha_track/utils/app_log/error_log.dart';
import 'package:alpha_track/utils/app_string/app_string.dart';
import 'package:alpha_track/utils/app_text_styles/app_text_styles.dart';
import 'package:alpha_track/widgets/app_snackbar/app_snackbar.dart';
import 'package:alpha_track/widgets/app_text_field/app_text_field.dart';
import 'package:alpha_track/widgets/ds/ds_auth_header.dart';
import 'package:alpha_track/widgets/ds/ds_buttons.dart';
import 'package:alpha_track/widgets/ds/ds_dialog.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// In-app account deletion (App Store 5.1.1(v)): explanation, password,
/// final confirmation, then the account is deleted and the user signed out.
class DeleteAccountScreen extends StatefulWidget {
  const DeleteAccountScreen({super.key});

  @override
  State<DeleteAccountScreen> createState() => _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends State<DeleteAccountScreen> {
  final _password = TextEditingController();
  final RxBool _isDeleting = false.obs;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  bool get _isSignedIn => StorageServices.instance.getAccessToken().isNotEmpty;

  Future<void> _delete() async {
    if (_isDeleting.value) return;
    if (!_isSignedIn) {
      AppSnackBar.error('deleteAccSignInFirst'.tr);
      Get.toNamed(AppRoute.loginScreen);
      return;
    }
    if (_password.text.isEmpty) {
      AppSnackBar.error('deleteAccEnterPassword'.tr);
      return;
    }

    final confirmed = await DsDialog.confirm(
      title: 'deleteAccConfirmTitle'.tr,
      message: 'deleteAccConfirmBody'.tr,
      confirmLabel: AppString.deleteAccount.tr,
      cancelLabel: AppString.cancel.tr,
      icon: LucideIcons.trash2,
      tone: DsDialogTone.danger,
    );
    if (!confirmed) return;

    _isDeleting(true);
    final result = await deleteMyAccount(password: _password.text);
    if (!result.success) {
      _isDeleting(false);
      AppSnackBar.error(deleteAccountErrorKey(result).tr);
      return;
    }

    // The account is gone server-side; clear everything local. Each step is
    // best-effort so a local failure can't leave the user signed in.
    try {
      await PushNotificationService.instance.deregisterCurrentToken();
    } catch (e) {
      errorLog('deleteAccount deregister', e);
    }
    try {
      AppSocketAllOperation.instance.disconnectAndClear();
      if (Get.isRegistered<ProfileController>()) {
        Get.find<ProfileController>().profileData.value = null;
      }
      await StorageServices.instance.storageClear();
    } catch (e) {
      errorLog('deleteAccount local cleanup', e);
    }
    _isDeleting(false);
    Get.offAllNamed(AppRoute.loginScreen);
    AppSnackBar.success('deleteAccDone'.tr);
  }

  Widget _bullet(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Container(
                width: 6,
                height: 6,
                decoration: const BoxDecoration(
                  color: AppColors.danger,
                  shape: BoxShape.circle,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(child: Text(text, style: AppTextStyles.body)),
          ],
        ),
      );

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
                title: AppString.deleteAccount.tr,
                subtitle: 'deleteAccSub'.tr,
              ),
              const SizedBox(height: 24),
              _bullet('deleteAccPoint1'.tr),
              _bullet('deleteAccPoint2'.tr),
              _bullet('deleteAccPoint3'.tr),
              _bullet('deleteAccPoint4'.tr),
              const SizedBox(height: 16),
              Text('password'.tr, style: AppTextStyles.bodyMedium),
              const SizedBox(height: 8),
              CustomTextField(
                hintText: 'deleteAccPasswordHint'.tr,
                height: 52,
                controller: _password,
                isPassword: true,
                prefixIcon: LucideIcons.lock,
                backgroundColor: AppColors.surface,
                borderColor: AppColors.stroke,
                borderRadius: 12,
                hintTextColor: AppColors.textMuted,
              ),
              const SizedBox(height: 28),
              Obx(
                () => PrimaryButton(
                  label: 'deleteAccButton'.tr,
                  isTranslate: false,
                  color: AppColors.danger,
                  isLoading: _isDeleting.value,
                  onTap: _delete,
                ),
              ),
              const SizedBox(height: 12),
              Center(
                child: TextButton(
                  onPressed: () => Get.back(),
                  child: Text(
                    AppString.cancel.tr,
                    style: AppTextStyles.bodySemibold
                        .copyWith(color: AppColors.textSecondary),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
