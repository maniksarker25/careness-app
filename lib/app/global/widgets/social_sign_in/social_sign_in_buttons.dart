import 'package:carenes/app/data/services/social_auth_service.dart';
import 'package:carenes/app/global/controllers/auth_controller/auth_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';

/// "oder" divider + "Weiter mit Google" / "Weiter mit Apple" (Apple on iOS only).
/// [role] is 'customer' / 'client' on the sign-up screen, null on sign-in.
/// [canStart] runs first (e.g. terms checkbox on the sign-up screen).
class SocialSignInButtons extends StatelessWidget {
  SocialSignInButtons({super.key, this.role, this.canStart});

  final String? role;
  final bool Function()? canStart;
  final AuthController authController = Get.find<AuthController>();

  @override
  Widget build(BuildContext context) {
    final showGoogle = SocialAuthService.isGoogleAvailable;
    final showApple = SocialAuthService.isAppleAvailable;
    if (!showGoogle && !showApple) return const SizedBox.shrink();

    void start(String provider) {
      if (canStart != null && !canStart!()) return;
      authController.socialSignIn(provider, role: role);
    }

    return Obx(() {
      final busy = authController.socialLoading.value;
      return Column(children: [
        Padding(
          padding: EdgeInsets.symmetric(vertical: 14.h),
          child: Row(children: [
            const Expanded(child: Divider()),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text('or'.tr, style: TextStyle(color: Colors.grey.shade600)),
            ),
            const Expanded(child: Divider()),
          ]),
        ),
        // Apple guideline: Apple button at least as prominent as the others
        if (showApple)
          _SocialButton(
            label: 'Continue with Apple'.tr,
            icon: const Icon(Icons.apple, color: Colors.white, size: 24),
            background: Colors.black,
            foreground: Colors.white,
            loading: busy == 'apple',
            onTap: busy.isEmpty ? () => start('apple') : null,
          ),
        if (showApple && showGoogle) SizedBox(height: 10.h),
        if (showGoogle)
          _SocialButton(
            label: 'Continue with Google'.tr,
            icon: SvgPicture.asset('assets/icons/google_g.svg', height: 20),
            background: Colors.white,
            foreground: Colors.black87,
            border: Colors.grey.shade400,
            loading: busy == 'google',
            onTap: busy.isEmpty ? () => start('google') : null,
          ),
      ]);
    });
  }
}

class _SocialButton extends StatelessWidget {
  const _SocialButton({
    required this.label,
    required this.icon,
    required this.background,
    required this.foreground,
    required this.loading,
    required this.onTap,
    this.border,
  });

  final String label;
  final Widget icon;
  final Color background;
  final Color foreground;
  final Color? border;
  final bool loading;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          backgroundColor: background,
          foregroundColor: foreground,
          disabledBackgroundColor: background.withValues(alpha: 0.6),
          side: BorderSide(color: border ?? background),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
        child: loading
            ? SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2, color: foreground),
              )
            : Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                icon,
                const SizedBox(width: 10),
                Flexible(
                  child: Text(label,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: foreground)),
                ),
              ]),
      ),
    );
  }
}
