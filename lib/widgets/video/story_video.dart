import 'dart:async';

import 'package:better_player_plus/better_player_plus.dart';
import 'package:flutter/material.dart';

import '../../controller/story_controller.dart';
import '../../utils/enum.dart';
import '../../utils/video_loader.dart';
import 'video_content_view.dart';

class StoryVideo extends StatefulWidget {
  final StoryController? storyController;
  final VideoLoader videoLoader;
  final Widget? loadingWidget;
  final Widget? errorWidget;

  const StoryVideo(
    this.videoLoader, {
    super.key,
    this.storyController,
    this.loadingWidget,
    this.errorWidget,
  });

  factory StoryVideo.url(
    String url, {
    StoryController? controller,
    Map<String, String>? requestHeaders,
    Key? key,
    Widget? loadingWidget,
    Widget? errorWidget,
  }) {
    return StoryVideo(
      VideoLoader(url, requestHeaders: requestHeaders),
      storyController: controller,
      key: key,
      loadingWidget: loadingWidget,
      errorWidget: errorWidget,
    );
  }

  @override
  State<StoryVideo> createState() => _StoryVideoState();
}

class _StoryVideoState extends State<StoryVideo> {
  StreamSubscription<PlaybackState>? _streamSubscription;
  BetterPlayerController? _playerController;

  @override
  void initState() {
    super.initState();
    // Pause the story immediately while video loads
    widget.storyController?.pause();
    _loadVideo();
  }

  @override
  void dispose() {
    widget.videoLoader.dispose();
    _streamSubscription?.cancel();
    _playerController?.pause();
    _playerController?.dispose();
    super.dispose();
  }

  void _loadVideo() {
    widget.videoLoader.loadVideo(_onLoadSuccess, onLoading: _onLoading);
  }

  void _onLoading() {
    if (mounted) {
      setState(() {
        widget.videoLoader.showLoading();
      });
    }
  }

  void _onLoadSuccess() {
    if (!mounted) return;

    if (widget.videoLoader.state == LoadState.success) {
      final file = widget.videoLoader.videoFile;

      if (file == null) {
        setState(
          () {},
        ); // Refresh to show error if file is null despite success
        return;
      }

      // Initialize Controller
      _playerController = BetterPlayerController(
        const BetterPlayerConfiguration(
          autoPlay: false,
          autoDispose: false,
          fit: BoxFit.contain,
          aspectRatio: 0.1,
          controlsConfiguration: BetterPlayerControlsConfiguration(
            showControls: false,
          ),
        ),
        betterPlayerDataSource: BetterPlayerDataSource.file(file.path),
      );

      // Listen for Video Initialization
      _playerController!.addEventsListener((event) {
        if (event.betterPlayerEventType == BetterPlayerEventType.initialized) {
          if (mounted) {
            setState(() {}); // Rebuild to show the player
            widget.storyController?.play();
          }
        }
      });

      // Setup Story Controller Listener
      _setupStoryListener();
    } else {
      setState(() {});
    }
  }

  void _setupStoryListener() {
    if (widget.storyController == null) return;

    _streamSubscription = widget.storyController!.playbackNotifier.listen((
      playbackState,
    ) {
      if (_playerController == null) return;

      if (playbackState == PlaybackState.pause) {
        _playerController!.pause();
      } else {
        _playerController!.play();
      }
    });

    // Sync initial state immediately after loading
    if (widget.storyController!.playbackNotifier.value == PlaybackState.pause) {
      _playerController?.pause();
    } else {
      _playerController?.play();
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: ColoredBox(
        color: Colors.black,
        child: VideoContentView(
          videoLoadState: widget.videoLoader.state,
          playerController: _playerController,
          loadingWidget: widget.loadingWidget,
          errorWidget: widget.errorWidget,
        ),
      ),
    );
  }
}
