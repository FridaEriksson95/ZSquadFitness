import 'package:cloud_firestore/cloud_firestore.dart';

class YoutubeVideo {
  final String id;
  final String title;

  const YoutubeVideo({required this.id, required this.title});

  String get thumbnailUrl => 'https://i.ytimg.com/vi/$id/hqdefault.jpg';
}

/// Latest clips from the YouTube channel, kept up to date by the
/// syncYoutubeVideos Cloud Function
class VideoService {
  Stream<List<YoutubeVideo>> streamVideos() {
    return FirebaseFirestore.instance.doc('settings/youtube').snapshots().map((
      snap,
    ) {
      final list = snap.data()?['videos'] as List<dynamic>? ?? [];
      return [
        for (final v in list.whereType<Map<String, dynamic>>())
          if (v['id'] is String)
            YoutubeVideo(id: v['id'] as String, title: v['title'] ?? ''),
      ];
    });
  }
}
