import 'package:flutter/material.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';
import 'package:zsquadfitness/core/constants/app_strings.dart';
import 'package:zsquadfitness/core/constants/gaps_styles.dart';
import 'package:zsquadfitness/core/services/video_service.dart';
import 'package:zsquadfitness/shared/ui/components/border_card.dart';
import 'package:zsquadfitness/shared/ui/components/custom_appbar.dart';
import 'package:zsquadfitness/shared/ui/components/responsive_layout.dart';
import 'package:zsquadfitness/shared/ui/extensions/context_extensions.dart';
import 'package:zsquadfitness/shared/ui/theme/app_colors.dart';
import 'package:zsquadfitness/shared/ui/theme/app_textstyles.dart';

class PracticePage extends StatelessWidget {
  const PracticePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: context.isWide ? null : const CustomAppbar.compact(),
      body: StreamBuilder<List<YoutubeVideo>>(
        stream: VideoService().streamVideos(),
        builder: (context, snapshot) {
          final videos = snapshot.data;
          return SingleChildScrollView(
            padding: paddingH16.copyWith(bottom: 110),
            child: Column(
              children: [
                gapH15,
                Text(AppStrings.practiceTitle, style: AppTextStyles.cinzel24LG),
                divider300,
                gapH10,
                Text(
                  AppStrings.practiceIntro,
                  style: AppTextStyles.geist16LG,
                  textAlign: TextAlign.center,
                ),
                gapH20,
                if (videos == null)
                  cpi
                else if (videos.isEmpty)
                  Padding(
                    padding: paddingAll24,
                    child: Text(
                      AppStrings.noVideos,
                      style: AppTextStyles.vidaLoka24T,
                      textAlign: TextAlign.center,
                    ),
                  )
                else
                  ResponsiveGrid(
                    minItemWidth: 320,
                    children: [
                      for (final video in videos) _VideoCard(video: video),
                    ],
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _VideoCard extends StatelessWidget {
  final YoutubeVideo video;

  const _VideoCard({required this.video});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => showDialog<void>(
        context: context,
        builder: (_) => _VideoPlayerDialog(video: video),
      ),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: BorderCard(
          margin: marginZero,
          padding: paddingZero,
          alpha: 0.3,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
                child: AspectRatio(
                  aspectRatio: 16 / 9,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.network(
                        video.thumbnailUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) =>
                            const ColoredBox(color: AppColors.lightBg),
                      ),
                      const Center(
                        child: Icon(
                          Icons.play_circle_fill_rounded,
                          size: 64,
                          color: AppColors.neonGreen,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: paddingAll12,
                child: Text(
                  video.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.geist16LG.copyWith(color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _VideoPlayerDialog extends StatefulWidget {
  final YoutubeVideo video;

  const _VideoPlayerDialog({required this.video});

  @override
  State<_VideoPlayerDialog> createState() => _VideoPlayerDialogState();
}

class _VideoPlayerDialogState extends State<_VideoPlayerDialog> {
  late final YoutubePlayerController _controller =
      YoutubePlayerController.fromVideoId(
        videoId: widget.video.id,
        autoPlay: true,
        params: const YoutubePlayerParams(
          showFullscreenButton: true,
          strictRelatedVideos: true,
        ),
      );

  @override
  void dispose() {
    _controller.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.background,
      insetPadding: paddingAll15,
      constraints: const BoxConstraints(maxWidth: 960),
      shape: RoundedRectangleBorder(borderRadius: borderRadius24),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Padding(
                  padding: paddingAll12,
                  child: Text(
                    widget.video.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.geist16LG.copyWith(
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close, color: AppColors.neonPink),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          YoutubePlayer(controller: _controller),
        ],
      ),
    );
  }
}
