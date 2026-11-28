import 'package:carenes/app/global/helper/date_converter/date_converter.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:flutter/material.dart';

class DateItem {
  final String day; // Full date (YYYY-MM-DD)
  final String weekday; // Weekday name

  DateItem({required this.day, required this.weekday});
}

class DateCard extends StatelessWidget {
  final DateItem date;
  final bool isSelected;

  const DateCard({
    super.key,
    required this.date,
    required this.isSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 16),
      child: Container(
        width: 110,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppColors.primaryColor : Colors.grey[300]!,
            width: isSelected ? 2 : 1,
          ),
          color: isSelected ? AppColors.primaryColor : AppColors.gray10,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              DateConverter.formatDate(date.day), // Print the day (YYYY-MM-DD)
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: isSelected ? AppColors.white : Colors.black,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              date.weekday, // Print the weekday
              style: TextStyle(
                fontSize: 12,
                color: isSelected ? AppColors.white : Colors.black,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
