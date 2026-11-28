import 'package:carenes/app/global/widgets/custom_text/custom_text.dart';
import 'package:carenes/app/utils/app_colors.dart';
import 'package:flutter/material.dart';

class ReviewItem extends StatelessWidget {
  final String comment;
  final String userName;
  final String location;
  final String rating;

  const ReviewItem({
    super.key,
    required this.comment,
    required this.userName,
    required this.location,
    required this.rating,
  });

  @override
  Widget build(BuildContext context) {
    final double parsedRating = double.tryParse(rating) ?? 0.0;

    // Get initials for avatar
    String initials = "";
    if (userName.trim().isNotEmpty) {
      List<String> parts = userName.trim().split(" ");
      if (parts.isNotEmpty) {
        if (parts[0].isNotEmpty) {
          initials += parts[0][0].toUpperCase();
        }
        if (parts.length > 1 && parts[1].isNotEmpty) {
          initials += parts[1][0].toUpperCase();
        }
      }
    }
    if (initials.isEmpty) initials = "U";

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: AppColors.primaryColor.withOpacity(0.1),
            child: Text(
              initials,
              style: const TextStyle(
                color: AppColors.primaryColor,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: CustomText(
                        text: userName,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppColors.secondaryDark,
                        textAlign: TextAlign.start,
                      ),
                    ),
                    Row(
                      children: List.generate(5, (index) {
                        return Icon(
                          Icons.star,
                          size: 16,
                          color: index < parsedRating.round()
                              ? AppColors.reviewColor
                              : Colors.grey[300],
                        );
                      }),
                    ),
                  ],
                ),
                if (location.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  CustomText(
                    text: location,
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    color: AppColors.bodyGrayMedium,
                    textAlign: TextAlign.start,
                  ),
                ],
                const SizedBox(height: 8),
                CustomText(
                  text: comment.isEmpty ? "No comment provided." : comment,
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: Colors.grey[700]!,
                  textAlign: TextAlign.start,
                  maxLines: 8,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
