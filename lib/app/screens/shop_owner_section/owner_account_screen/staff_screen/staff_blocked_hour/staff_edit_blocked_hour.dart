import 'package:carenes/app/controller/owner_controller/staff_business_controller.dart';
import 'package:carenes/app/global/widgets/custom_appbar/custom_appbar.dart';
import 'package:carenes/app/global/widgets/custom_button/custom_button.dart';
import 'package:carenes/app/global/widgets/custom_loader/custom_loader.dart';
import 'package:carenes/app/global/widgets/custom_text/custom_text.dart';
import 'package:carenes/app/global/widgets/custom_text_field/custom_text_field.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:carenes/app/utils/app_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class StaffEditBlockedHour extends StatefulWidget {
  const StaffEditBlockedHour({super.key});

  @override
  _BlockedEditState createState() => _BlockedEditState();
}

class _BlockedEditState extends State<StaffEditBlockedHour> {
  final List<Map<String, TextEditingController>> _blockedSlots = [];
  final String dayName = Get.arguments[0];
  final String id = Get.arguments[1];
  final String blockedHourLength = Get.arguments[2];
  final String? blockedHourId = Get.arguments[3];
  final StaffBusinessController businessController =
      Get.find<StaffBusinessController>();

  @override
  void dispose() {
    for (var slot in _blockedSlots) {
      slot['startTime']?.dispose();
      slot['endTime']?.dispose();
    }
    super.dispose();
  }

  void addAnotherBlock() {
    setState(() {
      _blockedSlots.add({
        'startTime': TextEditingController(),
        'endTime': TextEditingController(),
      });
    });
  }

  void removeAnotherBlock(int index) {
    setState(() {
      _blockedSlots[index]['startTime']?.dispose();
      _blockedSlots[index]['endTime']?.dispose();
      _blockedSlots.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: AppColors.white,
      appBar: CustomAppBar(
        appBarContent: dayName,
        iconData: Icons.arrow_back,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            /// Summary of Blocked Hours
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.primaryColor, width: 1.2),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Summary of Blocked Hours',
                    style: TextStyle(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryColor,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.lock_clock,
                          color: AppColors.primaryColor),
                      const SizedBox(width: 8),
                      Text(
                        '$blockedHourLength Blocked Slot${blockedHourLength == "1" ? "" : "s"}',
                        style: TextStyle(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w500,
                          color: Colors.black,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),

            /// List of Blocked Hours and New Slots
            Expanded(
              child: ListView(
                children: [
                  if (blockedHourLength == "0")
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      child: CustomText(
                        text: AppStrings.noBlockedHoursAvailable.tr,
                        fontWeight: FontWeight.w400,
                        fontSize: 16,
                      ),
                    )
                  else
                    Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: List.generate(
                          // Use the smaller value between blockedHourLength and businessHourList.length
                          (int.tryParse(blockedHourLength) ?? 0).clamp(
                              0, businessController.businessHourList.length),
                          (index) {
                            // Access the current business hour safely
                            var currentBusinessHour =
                                businessController.businessHourList[index];

                            // Set up TextEditingController for Start Time and End Time
                            TextEditingController startTimeController =
                                TextEditingController(
                              text: currentBusinessHour.blockHours != null &&
                                      currentBusinessHour.blockHours!.isNotEmpty
                                  ? currentBusinessHour
                                          .blockHours![0].startTime ??
                                      "No start time"
                                  : "No start time",
                            );

                            TextEditingController endTimeController =
                                TextEditingController(
                              text: currentBusinessHour.blockHours != null &&
                                      currentBusinessHour.blockHours!.isNotEmpty
                                  ? currentBusinessHour
                                          .blockHours![0].endTime ??
                                      "No end time"
                                  : "No end time",
                            );

                            // Return UI for the current row
                            return Padding(
                              padding:
                                  const EdgeInsets.symmetric(vertical: 8.0),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        CustomText(
                                          text: 'Start Time'.tr,
                                          fontWeight: FontWeight.w500,
                                          fontSize: 20,
                                          bottom: 6,
                                        ),
                                        CustomTextField(
                                          textEditingController:
                                              startTimeController,
                                          readOnly: true,
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        CustomText(
                                          text: 'End Time'.tr,
                                          fontWeight: FontWeight.w500,
                                          fontSize: 20,
                                          bottom: 6,
                                        ),
                                        CustomTextField(
                                          textEditingController:
                                              endTimeController,
                                          readOnly: true,
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.close,
                                        color: Colors.red),
                                    onPressed: () {
                                      businessController.deleteBlockedHour(
                                          blockedHourId: currentBusinessHour
                                                  .blockHours?[index].id ??
                                              "");
                                    },
                                  ),
                                ],
                              ),
                            );
                          },
                        )),

                  /// New Blocked Slots
                  ..._blockedSlots.map(
                    (slot) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  CustomText(
                                    text: 'Start Time'.tr,
                                    fontWeight: FontWeight.w500,
                                    fontSize: 20,
                                    bottom: 6,
                                  ),
                                  CustomTextField(
                                    onTap: () async {
                                      TimeOfDay? pickedTime =
                                          await showTimePicker(
                                        context: context,
                                        initialTime: TimeOfDay.now(),
                                      );
                                      if (pickedTime != null && context.mounted) {
                                        businessController.startTimeController
                                            .text = pickedTime.format(context);
                                      }
                                    },
                                    textEditingController:
                                        businessController.startTimeController,
                                    readOnly: true,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  CustomText(
                                    text: 'End Time'.tr,
                                    fontWeight: FontWeight.w500,
                                    fontSize: 20,
                                    bottom: 6,
                                  ),
                                  CustomTextField(
                                    onTap: () async {
                                      TimeOfDay? pickedTime =
                                          await showTimePicker(
                                        context: context,
                                        initialTime: TimeOfDay.now(),
                                      );
                                      if (pickedTime != null && context.mounted) {
                                        businessController.endTimeController
                                            .text = pickedTime.format(context);
                                      }
                                    },
                                    textEditingController:
                                        businessController.endTimeController,
                                    readOnly: true,
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.close, color: Colors.red),
                              onPressed: () => removeAnotherBlock(
                                _blockedSlots.indexOf(slot),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 10),

                  /// Add Blocked Slot Button
                  GestureDetector(
                    onTap: addAnotherBlock,
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        border: Border.all(
                            color: AppColors.bodyGrayMedium, width: 2),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.add, color: Colors.black),
                          const SizedBox(width: 8),
                          Text(
                            'Add Another Blocked Slot'.tr,
                            style: const TextStyle(
                              fontWeight: FontWeight.w500,
                              fontSize: 20,
                              color: Colors.black,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 15),

                  /// Submit Button
                  Obx(
                    () => businessController.isAddBlocked.value
                        ? const CustomLoader()
                        : CustomButton(
                            onTap: () {
                              businessController.addBlockedHour(
                                dayName: dayName,
                                entityId: id,
                              );
                            },
                            isRadius: true,
                            width: MediaQuery.of(context).size.width,
                            title: AppStrings.add.tr,
                          ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      );
  }
}
