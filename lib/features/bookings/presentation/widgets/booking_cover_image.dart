import 'package:egypto/core/networking/api_constants.dart';
import 'package:flutter/material.dart';

class BookingCoverImage extends StatelessWidget {
  const BookingCoverImage({
    super.key,
    required this.path,
    required this.width,
    required this.height,
  });

  final String? path;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final url = ApiConstants.resolveMediaUrl(path);
    final placeholder = ColoredBox(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: const Center(child: Icon(Icons.apartment_rounded)),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: SizedBox(
        width: width,
        height: height,
        child: url == null
            ? placeholder
            : Image.network(
                url,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => placeholder,
              ),
      ),
    );
  }
}
