import 'package:carenes/app/controller/info_controller.dart';
import 'package:carenes/app/global/widgets/custom_appbar/custom_appbar.dart';
import 'package:carenes/app/global/widgets/custom_loader/custom_loader.dart';
import 'package:carenes/app/global/widgets/custom_text/custom_text.dart';
import 'package:carenes/app/global/widgets/genarel_error/genarel_error.dart';
import 'package:carenes/app/global/widgets/no_internet_screen/no_internet_screen.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:carenes/app/utils/app_constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import 'package:get/get.dart';

/// Imprint (Impressum, § 5 DDG). Shared by the customer and the shop-owner
/// account screens. The text is maintained by the admin in the dashboard.
class ImprintScreen extends StatefulWidget {
  const ImprintScreen({super.key});

  @override
  State<ImprintScreen> createState() => _ImprintScreenState();
}

class _ImprintScreenState extends State<ImprintScreen> {
  final InfoController infoController = Get.find<InfoController>();

  @override
  void initState() {
    super.initState();
    infoController.rxImprintStatus.value = Status.loading;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      infoController.getImprint();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: CustomAppBar(
        appBarContent: "Imprint".tr,
        iconData: Icons.arrow_back,
      ),
      body: Obx(() {
        switch (infoController.rxImprintStatus.value) {
          case Status.loading:
            return const CustomLoader();

          case Status.internetError:
            return NoInternetScreen(onTap: infoController.getImprint);

          case Status.error:
            return GeneralErrorScreen(onTap: infoController.getImprint);

          case Status.completed:
            final String rawDesc =
                infoController.imprintData.value.description ?? "";

            if (rawDesc.trim().isEmpty) {
              return Center(
                child: Padding(
                  padding: EdgeInsets.all(24.r),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.business_outlined,
                        size: 56.r,
                        color: Colors.grey[400],
                      ),
                      SizedBox(height: 16.h),
                      CustomText(
                        text: "The imprint will be added shortly.".tr,
                        fontSize: 15,
                        maxLines: 3,
                        textAlign: TextAlign.center,
                        color: AppColors.bodyGrayMedium,
                      ),
                    ],
                  ),
                ),
              );
            }

            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.symmetric(vertical: 20.h, horizontal: 16.w),
              child: HtmlWidget(
                rawDesc,
                textStyle: const TextStyle(
                  fontSize: 15,
                  height: 1.5,
                  color: AppColors.secondaryDark,
                ),
              ),
            );
        }
      }),
    );
  }
}
