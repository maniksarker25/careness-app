import 'package:carenes/app/controller/owner_controller/owner_service_controller.dart';
import 'package:carenes/app/core/app_routes.dart';
import 'package:carenes/app/data/models/service_model.dart';
import 'package:carenes/app/global/widgets/custom_text/custom_text.dart';
import 'package:carenes/app/global/widgets/day_schedule_card/day_schedule_card.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CategorySection extends StatelessWidget {
  final ServiceList category;

  CategorySection({required this.category, super.key});

  final OwnerServiceController ownerServiceController =
      Get.find<OwnerServiceController>();

  void _showDeleteConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: CustomText(
            text: "Delete Category?".tr,
            fontWeight: FontWeight.bold,
            fontSize: 18,
            color: AppColors.black,
          ),
          content: CustomText(
            text:
                "Are you sure you want to delete the category '@name'? This will delete all services inside this category and cannot be undone."
                    .trParams({'name': category.categoryName ?? ''}),
            fontSize: 14,
            maxLines: 4,
            color: AppColors.secondaryDark,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: CustomText(
                text: "Cancel".tr,
                fontWeight: FontWeight.w600,
                color: AppColors.bodyGrayMedium,
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                ownerServiceController.categoryDelete(id: category.id ?? "");
              },
              child: CustomText(
                text: "Delete".tr,
                fontWeight: FontWeight.bold,
                color: AppColors.warning,
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Category Name & Actions Row
        Row(
          children: [
            CustomText(
              text: category.categoryName ?? '',
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.primaryColor,
              bottom: 15,
            ),
            const Spacer(),
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert),
              onSelected: (value) {
                if (value == 'edit') {
                  Get.toNamed(AppRoute.addCategory, arguments: [
                    'edit',
                    category.id,
                    category.categoryName,
                    category.appointmentColor
                  ]);
                } else if (value == 'delete') {
                  _showDeleteConfirmation(context);
                }
              },
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: 'edit',
                  child: Row(
                    children: [
                      const Icon(Icons.edit_outlined,
                          color: AppColors.primaryColor, size: 20),
                      const SizedBox(width: 8),
                      Text('Edit Category'.tr),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      const Icon(Icons.delete_outline_rounded,
                          color: AppColors.warning, size: 20),
                      const SizedBox(width: 8),
                      Text('Delete'.tr),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),

        // Services List
        if (category.services != null)
          ...category.services!.map(
            (service) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: DayScheduleCard(
                day: service.serviceName ?? '',
                timeRange:
                    '${service.durationMinutes ?? 0} ${'Min'.tr} — ${(service.price ?? 0).toStringAsFixed(2).replaceAll('.', ',')} €',
                isEdit: false,
                onEditTap: () {
                  Get.toNamed(AppRoute.addService, arguments: [
                    'edit',
                    service.id,
                    service.serviceName,
                    service.durationMinutes,
                    service.price,
                    service.availableFor,
                    category.id, // args[6] — categoryId
                    category.categoryName, // args[7] — categoryName
                  ]);
                },
                isChecked: false,
              ),
            ),
          ),

        const SizedBox(height: 16),
      ],
    );
  }
}
