import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:qe_edu/features/media/presentation/question_media.dart';
import 'package:qe_edu/features/media/presentation/video_view.dart';
import 'package:video_player/video_player.dart';

/// Shows [file] on the whole screen, to zoom in on. Completes when closed.
Future<void> showPicture(BuildContext context, File file) => _show(
  context,
  // The learner opened it, so an animation may play, whatever the setting.
  Builder(
    builder: (context) => MediaQuery(
      data: MediaQuery.of(context).copyWith(disableAnimations: false),
      child: InteractiveViewer(
        maxScale: 8,
        child: Center(
          child: ColoredBox(
            color: Colors.white,
            child: Image(
              // A phone photo in full takes 50 MB of memory or more.
              image: ResizeImage(
                FileImage(file),
                width: _maxSide,
                height: _maxSide,
                policy: ResizeImagePolicy.fit,
              ),
              errorBuilder: (_, _, _) => const MediaUnavailable(),
            ),
          ),
        ),
      ),
    ),
  ),
);

const _maxSide = 2400;

/// Shows the video of [controller] on the whole screen, where it goes on from
/// the same moment.
Future<void> showVideo(
  BuildContext context,
  VideoPlayerController controller,
) => _show(context, VideoSurface(controller: controller));

Future<void> _show(BuildContext context, Widget child) =>
    Navigator.of(context, rootNavigator: true).push<void>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (context) => Scaffold(
          backgroundColor: Colors.black,
          body: SafeArea(
            child: Stack(
              children: [
                Positioned.fill(child: child),
                PositionedDirectional(
                  top: 8,
                  end: 8,
                  child: IconButton.filled(
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.black54,
                      foregroundColor: Colors.white,
                    ),
                    icon: const Icon(Icons.close),
                    tooltip: MaterialLocalizations.of(
                      context,
                    ).closeButtonTooltip,
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
