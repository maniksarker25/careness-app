import 'package:carenes/app/data/models/service_model.dart';
import 'package:carenes/app/global/helper/date_converter/date_converter.dart';
import 'package:carenes/app/global/widgets/custom_text/custom_text.dart';
import 'package:carenes/app/global/widgets/day_schedule_card/day_schedule_card.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SelfBookingCustomService extends StatefulWidget {
  final ServiceList category;
  final Function(Set<String> ids) onServiceSelected;
  final Function(Set<String> ids) onServiceDeselected;

  const SelfBookingCustomService({
    required this.category,
    required this.onServiceSelected,
    required this.onServiceDeselected,
    super.key,
  });

  @override
  State<SelfBookingCustomService> createState() =>
      _SelfBookingCustomServiceState();
}

class _SelfBookingCustomServiceState extends State<SelfBookingCustomService> {
  final Set<String> localSelectedServiceIds = {};

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomText(
          text: widget.category.categoryName ?? '',
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: AppColors.primaryColor,
          bottom: 15,
        ),
        ...widget.category.services!.map((service) {
          final isSelected = localSelectedServiceIds.contains(service.id);

          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: DayScheduleCard(
              day: service.serviceName ?? '',
              // format service price in standard German format (25,00 €)
              timeRange:
                  '${service.durationMinutes ?? 0} ${'min'.tr} - ${DateConverter.formatPrice((service.price ?? 0).toDouble())}',
              isEdit: true,
              isChecked: isSelected,
              onCheckboxChanged: (value) {
                setState(() {
                  if (value == true) {
                    localSelectedServiceIds.add(service.id!);
                    widget.onServiceSelected({service.id!});
                  } else {
                    localSelectedServiceIds.remove(service.id!);
                    widget.onServiceDeselected({service.id!});
                  }
                });
              },
            ),
          );
        }),
        const SizedBox(height: 16),
      ],
    );
  }
}
