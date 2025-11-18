import 'package:buah_hati/data/models/content_list_model.dart';
import 'package:buah_hati/utils/app_colors.dart';
import 'package:buah_hati/widgets/image_widget.dart';
import 'package:buah_hati/widgets/video_player_widget.dart';
import 'package:flutter/material.dart';

class EducationScreen extends StatefulWidget {
  final List<ContentItem> contentList;

  const EducationScreen(this.contentList, {super.key});

  @override
  EducationScreenState createState() => EducationScreenState();
}

class EducationScreenState extends State<EducationScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: widget.contentList.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Image.asset('assets/images/banner.jpg',
                      fit: BoxFit.fitWidth, height: 180),
                  const SizedBox(
                    height: 16,
                  ),
                  Expanded(
                    child: ListView.builder(
                      itemCount: widget.contentList.length,
                      itemBuilder: (context, index) {
                        final content = widget.contentList[index];
                        return InkWell(
                          onTap: () {
                            if (content.type == 'image') {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => FullscreenImageScreen(
                                    imageUrl:
                                        convertGoogleDriveUrl(content.url),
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
                          child: Card(
                            color: AppColors.secondaryColor,
                            margin: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 8),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ClipRRect(
                                  borderRadius: const BorderRadius.vertical(
                                      top: Radius.circular(12)),
                                  child: content.type == 'image'
                                      ? Image.network(
                                          convertGoogleDriveUrl(content.url),
                                          height: 180,
                                          width: double.infinity,
                                          fit: BoxFit.cover,
                                          loadingBuilder: (context, child,
                                              loadingProgress) {
                                            if (loadingProgress == null) {
                                              return child;
                                            }
                                            return Center(
                                              child: CircularProgressIndicator(
                                                value: loadingProgress
                                                            .expectedTotalBytes !=
                                                        null
                                                    ? loadingProgress
                                                            .cumulativeBytesLoaded /
                                                        (loadingProgress
                                                                .expectedTotalBytes ??
                                                            1)
                                                    : null,
                                              ),
                                            );
                                          },
                                          errorBuilder:
                                              (context, error, stackTrace) {
                                            return const Center(
                                              child: Icon(Icons.error,
                                                  color: Colors.red),
                                            );
                                          },
                                        )
                                      : const Icon(
                                          Icons.video_library,
                                          size: 180,
                                          color: Colors.grey,
                                        ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(12.0),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        content.title,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.onSecondaryColor,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        content.type == 'image'
                                            ? 'Gambar'
                                            : 'Video',
                                        style: const TextStyle(
                                          fontSize: 14,
                                          color: AppColors.onSecondaryColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
      // floatingActionButton: FloatingActionButton(
      //   onPressed: () {
      //     // Example: Adding a sample content item
      //     addContentItem(ContentItem(
      //       id: '',
      //       type: 'image',
      //       title: 'Sample Image Content',
      //       url: 'https://drive.google.com/uc?id=sample_image_id',
      //     ));
      //   },
      //   child: Icon(Icons.add),
      // ),
    );
  }

  String convertGoogleDriveUrl(String url) {
    final uri = Uri.parse(url);

    // Check if the URL is a valid Google Drive file link
    if (uri.host == "drive.google.com" && uri.pathSegments.contains("file")) {
      // Extract the file ID from the URL
      final fileId = uri.pathSegments[2];
      // Return the direct link format
      return "https://drive.google.com/uc?id=$fileId";
    } else {
      return '';
      // throw Exception("Invalid Google Drive file URL");
    }
  }
}
