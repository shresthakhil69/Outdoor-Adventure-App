import 'package:flutter/material.dart';

/// Shows a web image ("https://...") or a bundled asset, with a placeholder
/// when there is no image or it fails to load.
class AppImage extends StatelessWidget {
  final String path;
  const AppImage(this.path, {super.key});

  Widget _fallback() => Container(
        color: const Color(0x592C694E),
        child: const Icon(Icons.landscape, color: Colors.white70, size: 40),
      );

  @override
  Widget build(BuildContext context) {
    if (path.startsWith('http')) {
      return Image.network(
        path,
        fit: BoxFit.cover,
        loadingBuilder: (_, child, progress) => progress == null
            ? child
            : Container(
                color: const Color(0xFFE7E9E5),
                alignment: Alignment.center,
                child: const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
        errorBuilder: (context, error, stack) => _fallback(),
      );
    }
    return Image.asset(
      path,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stack) => _fallback(),
    );
  }
}
