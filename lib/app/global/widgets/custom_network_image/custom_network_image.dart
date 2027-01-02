import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class CustomNetworkImage extends StatelessWidget {
  final String imageUrl;
  final double height;
  final double width;
  final Border? border;
  final BorderRadius? borderRadius;
  final BoxShape boxShape;
  final Color? backgroundColor;
  final Widget? child;
  final ColorFilter? colorFilter;

  const CustomNetworkImage({
    super.key,
    required this.imageUrl,
    required this.height,
    required this.width,
    this.child,
    this.colorFilter,
    this.backgroundColor,
    this.border,
    this.borderRadius,
    this.boxShape = BoxShape.rectangle,
  });

  // Normalise the path: fix broken hosts and duplicate slashes
  static String _sanitizeUrl(String url) {
    if (url.isEmpty) return '';
    // Add the slash missing between baseUrl and uploads
    final String repairedHost = url.replaceAll('.msuploads/', '.ms/uploads/');
    final int schemeIndex = repairedHost.indexOf('://');
    if (schemeIndex == -1) return repairedHost;
    final String scheme = repairedHost.substring(0, schemeIndex + 3);
    final String rest = repairedHost
        .substring(schemeIndex + 3)
        .replaceAll(RegExp(r'/+'), '/');
    return '$scheme$rest';
  }

  // Decode only as large as drawn (aspect ratio kept; 1.5x headroom for BoxFit.cover)
  int? _decodeWidth(BuildContext context) {
    final media = MediaQuery.maybeOf(context);
    final double dpr = media?.devicePixelRatio ?? 3;
    final double w = width.isFinite && width > 0
        ? width
        : (media?.size.width ?? 400);
    final double h = height.isFinite && height > 0 ? height : w;
    final double side = w > h ? w : h;
    return (side * dpr * 1.5).clamp(64, 1440).round();
  }

  @override
  Widget build(BuildContext context) {
    final String clean = imageUrl.trim().replaceAll(r'\', '/');
    final String trimmedUrl = _sanitizeUrl(clean);
    final bool isInvalid = trimmedUrl.isEmpty || !trimmedUrl.startsWith('http');

    if (isInvalid) {
      return Container(
        height: height,
        width: width,
        decoration: BoxDecoration(
          border: border,
          color: const Color(0xFFF0F4F4),
          borderRadius: borderRadius,
          shape: boxShape,
        ),
        child: Center(
          child: Icon(
            Icons.storefront_outlined,
            color: const Color(0xFF347076).withValues(alpha: 0.5),
            size: (height > 0 && height < 50) ? 20 : 36,
          ),
        ),
      );
    }

    return CachedNetworkImage(
      memCacheWidth: _decodeWidth(context),
      imageUrl: trimmedUrl,
      imageBuilder: (context, imageProvider) => Container(
        height: height,
        width: width,
        decoration: BoxDecoration(
          color: Colors.grey.withValues(alpha: 0.4),
          border: border,
          borderRadius: borderRadius,
          shape: boxShape,
          image: DecorationImage(
            image: imageProvider,
            fit: BoxFit.cover,
            filterQuality: FilterQuality.high,
            colorFilter: colorFilter,
          ),
        ),
        child: child,
      ),
      placeholder: (context, url) => Shimmer.fromColors(
        baseColor: Colors.grey.withValues(alpha: 0.4),
        highlightColor: Colors.grey.withValues(alpha: 0.2),
        child: Container(
          height: height,
          width: width,
          decoration: BoxDecoration(
            border: border,
            color: backgroundColor ?? Colors.grey.withValues(alpha: 0.4),
            borderRadius: borderRadius,
            shape: boxShape,
          ),
        ),
      ),
      errorWidget: (context, url, error) => Container(
        height: height,
        width: width,
        decoration: BoxDecoration(
          border: border,
          color: const Color(0xFFF0F4F4),
          borderRadius: borderRadius,
          shape: boxShape,
        ),
        child: Center(
          child: Icon(
            Icons.storefront_outlined,
            color: const Color(0xFF347076).withValues(alpha: 0.5),
            size: (height > 0 && height < 50) ? 20 : 36,
          ),
        ),
      ),
    );
  }
}
