import 'package:flutter/material.dart';

class ImageWithThumbnail extends StatelessWidget {
  final String url;
  final String thumbnailType;
  final double width;
  final double height;

  const ImageWithThumbnail({
    super.key,
    required this.url,
    required this.thumbnailType,
    this.width = 50.0,
    this.height = 50.0,
  });

  @override
  Widget build(BuildContext context) {
    return Image.network(
      url,
      width: width,
      height: height,
      fit: BoxFit.cover,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return Center(
          child: SizedBox(
            width: width,
            height: height,
            child: CircularProgressIndicator(
              value: loadingProgress.expectedTotalBytes != null
                  ? loadingProgress.cumulativeBytesLoaded /
                      (loadingProgress.expectedTotalBytes ?? 1)
                  : null,
            ),
          ),
        );
      },
      errorBuilder: (context, error, stackTrace) {
        return Icon(Icons.error, color: Colors.red, size: width);
      },
    );
  }}