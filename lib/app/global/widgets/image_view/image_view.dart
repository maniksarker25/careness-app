import 'package:cached_network_image/cached_network_image.dart';
import 'package:carenes/app/utils/app_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:photo_view/photo_view.dart';
import 'package:shimmer/shimmer.dart';

class ImageView extends StatelessWidget {
  const ImageView({super.key, required this.imageUrl});
  final String imageUrl;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        PhotoView.customChild(
          child: CachedNetworkImage(
            imageUrl: imageUrl,
            fit: BoxFit.contain,
            placeholder: (context, url) => Shimmer.fromColors(
              baseColor: Colors.grey.withOpacity(0.3),
              highlightColor: Colors.grey.withOpacity(0.1),
              child: Container(
                color: Colors.white24,
                width: double.infinity,
                height: double.infinity,
              ),
            ),
            errorWidget: (context, url, error) {
              return CachedNetworkImage(
                imageUrl: AppConstants.emptyImage,
                fit: BoxFit.contain,
                placeholder: (context, url) => Shimmer.fromColors(
                  baseColor: Colors.grey.withOpacity(0.3),
                  highlightColor: Colors.grey.withOpacity(0.1),
                  child: Container(
                    color: Colors.white24,
                    width: double.infinity,
                    height: double.infinity,
                  ),
                ),
                errorWidget: (context, url, err) => Container(
                  color: Colors.black,
                  width: double.infinity,
                  height: double.infinity,
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.broken_image,
                    color: Colors.white54,
                    size: 64,
                  ),
                ),
              );
            },
          ),
        ),
        Positioned(
            top: 40,
            right: 10,
            child: IconButton(
              onPressed: () => Get.back(),
              icon: const Icon(
                Icons.cancel,
                color: Colors.white,
                size: 40,
              ),
            ))
      ],
    );
  }
}
