import 'package:carenes/app/global/widgets/custom_network_image/custom_network_image.dart';
import 'package:carenes/app/global/widgets/custom_text/custom_text.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:carenes/app/utils/custom_assets/assets.gen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

class ServiceCard extends StatefulWidget {
  final String imageUrl;
  final String title;
  final String subtitle;
  final String location;
  final String discount;
  final bool isLove;
  final bool isSave;
  final VoidCallback? onTapFavorite;

  const ServiceCard({
    required this.imageUrl,
    required this.title,
    required this.subtitle,
    required this.location,
    required this.discount,
    this.isLove = false,
    this.isSave = false,
    this.onTapFavorite,
    super.key,
  });

  @override
  State<ServiceCard> createState() => _ServiceCardState();
}

class _ServiceCardState extends State<ServiceCard> {
  bool isLove = false;

  toggleFavorite() {
    widget.onTapFavorite!();
    setState(() {
      isLove = !isLove;
    });
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      isLove = widget.isLove;
    });
  }

  /// Returns the last meaningful comma-segment of [address] as a short city label.
  static String _shortAddress(String address) {
    if (address.isEmpty) return address;
    final parts = address.split(',').map((p) => p.trim()).where((p) => p.isNotEmpty).toList();
    if (parts.length <= 1) return address;
    // Return the last two segments at most (e.g. "Mohakhali, Dhaka")
    return parts.length >= 2
        ? '${parts[parts.length - 2]}, ${parts[parts.length - 1]}'
        : parts.last;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: MediaQuery.of(context).size.width,
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.bodyGrayLight),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              CustomNetworkImage(
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(8),
                  bottomRight: Radius.circular(8),
                ),
                imageUrl: widget.imageUrl,
                height: 145.h,
                width: MediaQuery.of(context).size.width,
              ),
              if (widget.isSave && widget.discount.isNotEmpty)
                Positioned(
                  top: 10,
                  right: 10,
                  child: Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2E7D32),
                      borderRadius: BorderRadius.circular(6.r),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.local_offer_outlined,
                          color: Colors.white,
                          size: 12.r,
                        ),
                        SizedBox(width: 4.w),
                        CustomText(
                          text: widget.discount,
                          color: AppColors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 9.sp,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomText(
                  text: widget.title,
                  color: AppColors.black,
                  fontWeight: FontWeight.w500,
                  fontSize: 14.sp,
                ),
                CustomText(
                  text: widget.subtitle,
                  color: AppColors.black,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
                Row(
                  children: [
                    Assets.icons.location.svg(),
                    Gap(5.w),
                    Expanded(
                      child: CustomText(
                        textAlign: TextAlign.start,
                        text: _shortAddress(widget.location),
                        color: AppColors.bodyGrayMedium,
                        fontSize: 12.sp,
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                    const Spacer(),
                    // InkWell(
                    //   onTap: toggleFavorite,
                    //   child: isLove
                    //       ? const Icon(
                    //           Icons.favorite,
                    //           color: Colors.red,
                    //         ) // ❤️ ফিল্ড আইকন
                    //       : Assets.icons.love.svg(), // 🤍 আউটলাইন আইকন
                    // ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
