import 'package:carenes/app/controller/user_controller/booking_controller.dart';
import 'package:carenes/app/global/widgets/custom_appbar/custom_appbar.dart';
import 'package:carenes/app/global/widgets/custom_button/custom_button.dart';
import 'package:carenes/app/global/widgets/custom_loader/custom_loader.dart';
import 'package:carenes/app/global/widgets/custom_text_field/custom_text_field.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:carenes/app/utils/app_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:get/get.dart';

class RatingScreen extends StatefulWidget {
  const RatingScreen({super.key});

  @override
  State<RatingScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<RatingScreen> {
  double salonRating = 5.0; // Store the rating for the salon
  double staffRating = 5.0; // Store the rating for the staff

  final BookingController bookingController = Get.find<BookingController>();
  late String shopId;
  late String staffId;
  late String shopName;

  @override
  void initState() {
    super.initState();
    final args = Get.arguments;
    if (args is List) {
      shopId = args.isNotEmpty ? args[0].toString() : "";
      staffId = args.length > 1 ? args[1].toString() : "";
      shopName = args.length > 2 && args[2] != null && args[2].toString().isNotEmpty
          ? args[2].toString()
          : "the salon";
    } else {
      shopId = args?.toString() ?? "";
      staffId = "";
      shopName = "the salon";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,

      ///: <<<<<<======🗄️🗄️🗄️🗄️🗄️🗄️💡💡ratings appbar💡💡🗄️🗄️🗄️🗄️🗄️🗄️🗄️>>>>>>>>===========
      appBar: CustomAppBar(
        appBarContent: AppStrings.ratings.tr,
        iconData: Icons.arrow_back,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Obx(() {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ///: <<<<<<======🗄️🗄️🗄️🗄️🗄️🗄️💡💡ratings Shop💡💡🗄️🗄️🗄️🗄️🗄️🗄️🗄️>>>>>>>>===========
              Text(
                "${'Rate your experience with'.tr} '$shopName':",
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              RatingBar.builder(
                initialRating: salonRating,
                minRating: 1,
                direction: Axis.horizontal,
                allowHalfRating: true,
                itemCount: 5,
                itemPadding: const EdgeInsets.symmetric(horizontal: 4.0),
                itemBuilder: (context, _) => const Icon(
                  Icons.star,
                  color: Colors.amber,
                ),
                onRatingUpdate: (rating) {
                  setState(() {
                    salonRating = rating;
                  });
                },
              ),
              const SizedBox(height: 24),

              ///: <<<<<<======🗄️🗄️🗄️🗄️🗄️🗄️💡💡Comment💡💡🗄️🗄️🗄️🗄️🗄️🗄️🗄️>>>>>>>>===========
              Text(
                AppStrings.writeYourOverallExperience.tr,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              CustomTextField(
                textEditingController:
                    bookingController.shopRatingDescriptionController,
                maxLines: 5,
                hintText: AppStrings.writeSomething.tr,
              ),
              const SizedBox(height: 24),

              ///: <<<<<<======🗄️🗄️🗄️🗄️🗄️🗄️💡💡ratings Staff💡💡🗄️🗄️🗄️🗄️🗄️🗄️🗄️>>>>>>>>===========
              if (staffId.isNotEmpty) ...[
                Text(
                  "Rate your experience with the selected staff:".tr,
                  style:
                      const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                RatingBar.builder(
                  initialRating: staffRating,
                  minRating: 1,
                  direction: Axis.horizontal,
                  allowHalfRating: true,
                  itemCount: 5,
                  itemPadding: const EdgeInsets.symmetric(horizontal: 4.0),
                  itemBuilder: (context, _) => const Icon(
                    Icons.star,
                    color: Colors.amber,
                  ),
                  onRatingUpdate: (rating) {
                    setState(() {
                      staffRating = rating;
                    });
                  },
                ),
                const SizedBox(height: 32),
              ],

              ///: <<<<<<======🗄️🗄️🗄️🗄️🗄️🗄️💡💡Submit Button💡💡🗄️🗄️🗄️🗄️🗄️🗄️🗄️>>>>>>>>===========

              bookingController.isRatingLoading.value
                  ? const CustomLoader()
                  : Center(
                      child: CustomButton(
                      isRadius: true,
                      onTap: () {
                        bookingController.ratingCreate(
                            shopId: shopId.toString(),
                            staffId: staffId.toString(),
                            shopRating: salonRating.round(),
                            staffRating: staffRating.round());
                      },
                      title: AppStrings.submit.tr,
                    )),
            ],
          );
        }),
      ),
    );
  }
}
