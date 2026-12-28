import 'dart:async';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:qe_edu/core/utils/l10n_extension.dart';
import 'package:qe_edu/features/media/presentation/media_viewer.dart';
import 'package:qe_edu/features/media/presentation/question_media.dart';
import 'package:video_player/video_player.dart';

/// A video with its controls. It shows the first picture and waits to be
/// started: the learner may be somewhere quiet.
class VideoView extends StatefulWidget {
  const VideoView({super.key, required this.file, this.onWatching});

  final File file;

  /// Called when the video starts and when it stops.
  final ValueChanged<bool>? onWatching;

  @override
  State<VideoView> createState() => _VideoViewState();
}

class _VideoViewState extends State<VideoView> {
  late final VideoPlayerController _controller;
  bool _failed = false;
  bool _playing = false;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.file(widget.file)..addListener(_check);
    unawaited(_open());
  }

  Future<void> _open() async {
    try {
      await _controller.initialize();
    } catch (e) {
      debugPrint('[Media] The video cannot be played: $e');
      if (mounted) setState(() => _failed = true);
    }
  }

  void _check() {
    final value = _controller.value;
    if (value.hasError && !_failed) setState(() => _failed = true);
    if (value.isPlaying != _playing) {
      _playing = value.isPlaying;
      widget.onWatching?.call(_playing);
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_check);
    unawaited(_controller.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _failed
      ? const MediaUnavailable()
      : ColoredBox(
          color: Colors.black,
          child: VideoSurface(
            controller: _controller,
            onFullScreen: () => showVideo(context, _controller),
          ),
        );
}

/// The picture of [controller], as large as it fits, with the controls below.
class VideoSurface extends StatelessWidget {
  const VideoSurface({super.key, required this.controller, this.onFullScreen});

  final VideoPlayerController controller;

  static const controlsHeight = 48.0;

  /// Null when it is on the full screen already.
  final VoidCallback? onFullScreen;

  void _toggle() => unawaited(
    controller.value.isPlaying ? controller.pause() : controller.play(),
  );

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: controller,
    builder: (context, value, _) {
      if (!value.isInitialized) {
        return const Center(
          child: CircularProgressIndicator(color: Colors.white),
        );
      }
      final l10n = context.l10n;
      final label = value.isPlaying ? l10n.pauseVideo : l10n.playVideo;
      final length = value.duration.inMilliseconds;
      final position = value.position > value.duration
          ? value.duration
          : value.position;
      return Column(
        children: [
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              onTap: _toggle,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Center(
                    child: AspectRatio(
                      aspectRatio: value.aspectRatio,
                      child: VideoPlayer(controller),
                    ),
                  ),
                  if (!value.isPlaying)
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        shape: BoxShape.circle,
                      ),
                      child: Padding(
                        padding: EdgeInsets.all(8),
                        child: Icon(
                          Icons.play_arrow,
                          size: 40,
                          color: Colors.white,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          // Time runs from left to right in a player, in Arabic too.
          Directionality(
            textDirection: TextDirection.ltr,
            child: IconButtonTheme(
              data: IconButtonThemeData(
                style: IconButton.styleFrom(foregroundColor: Colors.white),
              ),
              child: Row(
                children: [
                  IconButton(
                    icon: Icon(
                      value.isPlaying ? Icons.pause : Icons.play_arrow,
                    ),
                    tooltip: label,
                    onPressed: _toggle,
                  ),
                  Expanded(
                    child: Slider(
                      activeColor: Colors.white,
                      inactiveColor: Colors.white38,
                      max: length <= 0 ? 1 : length.toDouble(),
                      value: length <= 0
                          ? 0
                          : position.inMilliseconds.toDouble(),
                      semanticFormatterCallback: (_) => _time(position),
                      onChanged: length <= 0
                          ? null
                          : (ms) => unawaited(
                              controller.seekTo(
                                Duration(milliseconds: ms.round()),
                              ),
                            ),
                    ),
                  ),
                  ExcludeSemantics(
                    child: Text(
                      _time(value.duration - position),
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                  if (onFullScreen != null)
                    IconButton(
                      icon: const Icon(Icons.fullscreen),
                      tooltip: l10n.fullScreen,
                      onPressed: onFullScreen,
                    )
                  else
                    const SizedBox(width: 16),
                ],
              ),
            ),
          ),
        ],
      );
    },
  );

  static String _time(Duration d) =>
      '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';
}
