import 'package:flutter/material.dart';
import 'package:onenightfit_mobile/core/config/api_config.dart';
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

  /// URL gambar upload dari backend kadang http:// atau localhost.
  /// Tulis ulang supaya selalu memakai skema + host + port dari API_BASE_URL.
  /// Gambar eksternal (Fake Store, dll.) dibiarkan.
  static String _normalize(String url) {
    final uri = Uri.tryParse(url);
    final base = Uri.tryParse(ApiConfig.baseUrl);
    if (uri == null || base == null || !uri.hasAuthority) return url;

    const localHosts = {'localhost', '127.0.0.1', '10.0.2.2'};
    final isBackendImage =
        uri.host == base.host || localHosts.contains(uri.host);
    if (!isBackendImage) return url;

    return Uri(
      scheme: base.scheme,
      host: base.host,
      port: base.hasPort ? base.port : null,
      path: uri.path,
      query: uri.hasQuery ? uri.query : null,
    ).toString();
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