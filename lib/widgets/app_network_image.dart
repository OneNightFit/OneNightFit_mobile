import 'package:flutter/material.dart';
import 'package:onenightfit_mobile/core/theme/app_theme.dart';

class AppNetworkImage extends StatelessWidget {
  const AppNetworkImage(
    this.url, {
    super.key,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.placeholderHeight,
  });

  final String url;
  final double? width;
  final double? height;
  final BoxFit fit;
  final double? placeholderHeight;

  @override
  Widget build(BuildContext context) {
    final boxHeight = height ?? placeholderHeight;

    final placeholder = Container(
      width: width,
      height: boxHeight,
      color: AppColors.primary700,
      child: const Center(child: Icon(Icons.broken_image_outlined, size: 40)),
    );
    if (url.isEmpty) return placeholder;

    return Image.network(
      url,
      width: width,
      height: height,
      fit: fit,
      webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
      errorBuilder: (context, error, stack) => placeholder,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return SizedBox(
          width: width,
          height: boxHeight,
          child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
        );
      },
    );
  }
}
