import 'package:flutter/material.dart';
import 'package:onenightfit_mobile/core/config/api_config.dart';
import 'package:onenightfit_mobile/core/theme/app_theme.dart';

/// Image.network dengan fallback Flutter Web (CORS) + placeholder.
///
/// [placeholderHeight] dipakai untuk tinggi placeholder/loading saat [height]
/// tidak diberikan (mis. gambar di halaman detail).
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

  /// Kalau backend HTTPS tapi URL gambar dari server masih http://,
  /// naikkan ke https:// (Android memblokir HTTP polos).
  static String _normalize(String url) {
    final uri = Uri.tryParse(url);
    final base = Uri.tryParse(ApiConfig.baseUrl);
    if (uri != null &&
        base != null &&
        uri.scheme == 'http' &&
        base.scheme == 'https' &&
        uri.host == base.host) {
      return uri.replace(scheme: 'https', port: null).toString();
    }
    return url;
  }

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
      _normalize(url),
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