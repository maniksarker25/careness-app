import 'dart:ui';
import 'package:carenes/app/screens/user_section/account_screen/account_screen.dart';
import 'package:carenes/app/screens/user_section/booking_screen/booking_screen.dart';
import 'package:carenes/app/screens/user_section/home_screen/home_screen.dart';
import 'package:carenes/app/screens/user_section/saved_screen/saved_screen.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:carenes/app/utils/app_strings.dart';
import 'package:carenes/app/utils/custom_assets/assets.gen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class NavBar extends StatefulWidget {
  final int currentIndex;

  const NavBar({required this.currentIndex, super.key});

  @override
  State<NavBar> createState() => _NavBarState();
}

class _NavBarState extends State<NavBar> {
  late int bottomNavIndex;

  List<String> get textList => [
        AppStrings.home.tr,
        AppStrings.booking.tr,
        AppStrings.saved.tr,
        AppStrings.account.tr
      ];

  @override
  void initState() {
    bottomNavIndex = widget.currentIndex;
    super.initState();
  }

  Widget _buildIcon(int index, bool isSelected) {
    final color =
        isSelected ? Colors.white : Colors.white.withValues(alpha: 0.6);
    final filter = ColorFilter.mode(color, BlendMode.srcIn);
    switch (index) {
      case 0:
        return Assets.icons.home
            .svg(colorFilter: filter, height: 20.h, width: 20.w);
      case 1:
        return Assets.icons.booking
            .svg(colorFilter: filter, height: 20.h, width: 20.w);
      case 2:
        return Assets.icons.saved
            .svg(colorFilter: filter, height: 20.h, width: 20.w);
      case 3:
      default:
        return Assets.icons.account
            .svg(colorFilter: filter, height: 20.h, width: 20.w);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16.w,
        0,
        16.w,
        16 + MediaQuery.of(context).viewPadding.bottom,
      ),
      child: Container(
        height: 64.h,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(36),
          boxShadow: [
            BoxShadow(
              blurRadius: 24,
              offset: const Offset(0, 8),
              color: Colors.black.withValues(alpha: 0.18),
            ),
            // Brand glow shadow (#2E6B70)
            BoxShadow(
              blurRadius: 16,
              offset: const Offset(0, 4),
              color: AppColors.brandColor.withValues(alpha: 0.35),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(36),
          child: BackdropFilter(
            // Frosted glass blur
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(
              height: 64.h,
              decoration: BoxDecoration(
                // Brand colour #2E6B70 at 88% keeps it translucent
                color: AppColors.brandColor.withValues(alpha: 0.88),
                borderRadius: BorderRadius.circular(36),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.25),
                  width: 1.0,
                ),
              ),
              padding: EdgeInsets.symmetric(horizontal: 10.w),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: List.generate(
                  textList.length,
                  (index) {
                    final isSelected = bottomNavIndex == index;
                    return Expanded(
                      child: InkWell(
                        onTap: () => onTap(index),
                        splashColor: Colors.transparent,
                        highlightColor: Colors.transparent,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: EdgeInsets.symmetric(vertical: 6.h),
                          decoration: isSelected
                              ? BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.16),
                                  borderRadius: BorderRadius.circular(20.r),
                                )
                              : null,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _buildIcon(index, isSelected),
                              SizedBox(height: 3.h),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  textList[index],
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: isSelected
                                        ? FontWeight.w600
                                        : FontWeight.w400,
                                    color: isSelected
                                        ? Colors.white
                                        : Colors.white.withValues(alpha: 0.7),
                                  ),
                                  maxLines: 1,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Keep the stack [home, tab]: stacked tab pages crashed on language change
  void _openTab(Widget Function() page) {
    Get.offUntil(
      GetPageRoute(page: page),
      (route) => route.isFirst,
    );
  }

  void onTap(int index) {
    if (index == 0) {
      if (!(widget.currentIndex == 0)) {
        Get.offAll(() => const HomeScreen());
      }
    } else if (index == 1) {
      if (!(widget.currentIndex == 1)) {
        _openTab(() => const BookingScreen());
      }
    } else if (index == 2) {
      if (!(widget.currentIndex == 2)) {
        _openTab(() => SavedScreen());
      }
    } else if (index == 3) {
      if (!(widget.currentIndex == 3)) {
        _openTab(() => const AccountScreen());
      }
    }
  }
}
