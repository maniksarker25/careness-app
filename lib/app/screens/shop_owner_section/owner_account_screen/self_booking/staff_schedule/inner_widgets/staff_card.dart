import 'package:carenes/app/utils/app_colors.dart';
import 'package:flutter/material.dart';

// staff card displayed inside the booking grid — width is controlled by the
// parent GridView cell so no hardcoded width is needed here
class StaffCard extends StatelessWidget {
  final String staffName;
  final String staffImage;
  final String? rating;
  final bool isSelected;

  const StaffCard({
    super.key,
    required this.isSelected,
    required this.staffName,
    required this.staffImage,
    this.rating,
  });

  // build widget tree for staff card in booking grid
  @override
  Widget build(BuildContext context) {
    const activeColor = AppColors.primaryColor;
    // only display rating badge when the staff member has received actual reviews (> 0)
    final double? parsedRating = rating != null
        ? double.tryParse(rating!.trim().replaceAll(',', '.'))
        : null;
    final bool hasValidRating = parsedRating != null && parsedRating > 0;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
      // no explicit width — GridView cell constrains it so the card is
      // fully responsive across all screen sizes.
      // clipBehavior prevents RenderFlex overflow on edge-case screen densities
      clipBehavior: Clip.antiAlias,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color:
            isSelected ? activeColor.withValues(alpha: 0.05) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isSelected ? activeColor : Colors.grey[200]!,
          width: isSelected ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: isSelected
                ? activeColor.withValues(alpha: 0.12)
                : Colors.black.withValues(alpha: 0.02),
            blurRadius: isSelected ? 8 : 4,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // avatar with animated selection ring and checkmark badge
          Stack(
            alignment: Alignment.center,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                padding: const EdgeInsets.all(1.5),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isSelected ? activeColor : Colors.transparent,
                    width: 1.5,
                  ),
                ),
                child: CircleAvatar(
                  backgroundImage: NetworkImage(staffImage),
                  radius: 26,
                ),
              ),
              // checkmark badge only visible when this staff is selected
              if (isSelected)
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: activeColor,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 1),
                    ),
                    child: const Icon(
                      Icons.check,
                      size: 8,
                      color: Colors.white,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          // staff name — ellipsis prevents overflow in narrow cells
          Text(
            staffName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              color: isSelected ? activeColor : Colors.black87,
            ),
          ),
          if (hasValidRating) ...[
            const SizedBox(height: 2),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.star, size: 10, color: Colors.amber),
                const SizedBox(width: 2),
                Text(
                  parsedRating.toStringAsFixed(1),
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
