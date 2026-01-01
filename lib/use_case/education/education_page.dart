import 'package:buah_hati/data/models/content_list_model.dart';
import 'package:buah_hati/utils/app_colors.dart';
import 'package:buah_hati/widgets/image_widget.dart';
import 'package:buah_hati/widgets/video_player_widget.dart';
import 'package:flutter/material.dart';

class EducationScreen extends StatefulWidget {
  final List<ContentItem> contentList;

  const EducationScreen(this.contentList, {super.key});

  @override
  State<EducationScreen> createState() => _EducationScreenState();
}

class _EducationScreenState extends State<EducationScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.secondaryColor,
      body: widget.contentList.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: CustomScrollView(
                slivers: [
                  SliverAppBar(
                    backgroundColor: AppColors.secondaryColor,
                    expandedHeight: 180,
                    pinned: true,
                    flexibleSpace: FlexibleSpaceBar(
                      background: ClipRRect(
                        borderRadius: const BorderRadius.only(
                          bottomLeft: Radius.circular(24),
                          bottomRight: Radius.circular(24),
                        ),
                        child: Image.asset(
                          'assets/images/banner.jpeg',
                          fit: BoxFit.fill,
                        ),
                      ),
                      title: const Text(
                        'Edukasi',
                        style: TextStyle(
                          color: AppColors.onSecondaryColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      centerTitle: true,
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final content = widget.contentList[index];
                          return _ContentCard(
                            content: content,
                            onTap: () {
                              if (content.type == 'image') {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => FullscreenImageScreen(
                                      imageUrl: convertGoogleDriveUrl(content.url),
                                    ),
                                  ),
                                );
                              } else if (content.type == 'video') {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => VideoPlayerScreen(
                                      videoUrl: content.url,
                                    ),
                                  ),
                                );
                              }
                            },
                          );
                        },
                        childCount: widget.contentList.length,
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  String convertGoogleDriveUrl(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null) return '';
    if (uri.host == "drive.google.com" && uri.pathSegments.contains("file")) {
      final fileId = uri.pathSegments.length > 2 ? uri.pathSegments[2] : '';
      return "https://drive.google.com/uc?id=$fileId";
    }
    return '';
  }
}

class _ContentCard extends StatelessWidget {
  final ContentItem content;
  final VoidCallback onTap;

  const _ContentCard({required this.content, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isImage = content.type == 'image';
    return Card(
      color: AppColors.primaryColor.withOpacity(0.95),
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            isImage
                ? Image.network(
                    _getImageUrl(content.url),
                    height: 180,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return SizedBox(
                        height: 180,
                        child: Center(
                          child: CircularProgressIndicator(
                            value: loadingProgress.expectedTotalBytes != null
                                ? loadingProgress.cumulativeBytesLoaded / (loadingProgress.expectedTotalBytes ?? 1)
                                : null,
                          ),
                        ),
                      );
                    },
                    errorBuilder: (context, error, stackTrace) => const SizedBox(
                      height: 180,
                      child: Center(
                        child: Icon(Icons.broken_image, color: Colors.red, size: 48),
                      ),
                    ),
                  )
                : Container(
                    height: 180,
                    width: double.infinity,
                    color: AppColors.secondaryColor.withOpacity(0.2),
                    child: const Center(
                      child: Icon(Icons.play_circle_fill, size: 64, color: Colors.white70),
                    ),
                  ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    content.title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.onSecondaryColor,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Chip(
                    label: Text(
                      isImage ? 'Gambar' : 'Video',
                      style: const TextStyle(
                        color: AppColors.onSecondaryColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    backgroundColor: isImage ? Colors.redAccent.withOpacity(0.8) : Colors.purple.withOpacity(0.8),
                    visualDensity: VisualDensity.compact,
                    shape: const StadiumBorder(
                      side: BorderSide(
                        color: Colors.white,
                        width: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getImageUrl(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null) return '';
    if (uri.host == "drive.google.com" && uri.pathSegments.contains("file")) {
      final fileId = uri.pathSegments.length > 2 ? uri.pathSegments[2] : '';
      return "https://drive.google.com/uc?id=$fileId";
    }
    return url;
  }
}
