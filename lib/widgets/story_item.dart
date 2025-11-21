import 'package:flutter/material.dart';

import '../controller/story_controller.dart';
import '../utils/contrast_helper.dart';
import '../utils/enum.dart';
import 'image/story_image.dart';
import 'video/story_video.dart';

class StoryItem {
  final Duration storyDuration;
  bool isSeenBefore;
  final Widget view;
  final StoryItemType type;
  final String url;

  StoryItem(
    this.view, {
    required this.storyDuration,
    this.isSeenBefore = false,
    required this.type,
    required this.url,
  });

  /// Short hand to create text-only page.
  ///
  /// [title] is the text to be displayed on [backgroundColor]. The text color
  /// alternates between [Colors.black] and [Colors.white] depending on the
  /// calculated contrast. This is to ensure readability of text.
  ///
  /// Works for inline and full-page stories. See [StoryView.inline] for more on
  /// what inline/full-page means.
  static StoryItem text({
    required String title,
    required Color backgroundColor,
    Key? key,
    TextStyle? textStyle,
    bool isSeenBefore = false,
    bool roundedTop = false,
    bool roundedBottom = false,
    EdgeInsetsGeometry? textOuterPadding,
    Duration? storyDuration,
  }) {
    double contrast = ContrastHelper.contrast(
      [backgroundColor.r, backgroundColor.g, backgroundColor.b],
      [255.0, 255.0, 255.0],
      /** white text */
    );

    return StoryItem(
      Container(
        key: key,
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(roundedTop ? 8 : 0),
            bottom: Radius.circular(roundedBottom ? 8 : 0),
          ),
        ),
        padding:
            textOuterPadding ??
            EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Center(
          child: Text(
            title,
            style:
                textStyle?.copyWith(
                  color: contrast > 1.8 ? Colors.white : Colors.black,
                ) ??
                TextStyle(
                  color: contrast > 1.8 ? Colors.white : Colors.black,
                  fontSize: 18,
                ),
            textAlign: TextAlign.center,
          ),
        ),
      ),
      isSeenBefore: isSeenBefore,
      storyDuration: storyDuration ?? Duration(seconds: 3),
      type: StoryItemType.text,
      url: title,
    );
  }

  /// Factory constructor for page images. [controller] should be same instance as
  /// one passed to the `StoryView`
  factory StoryItem.pageImage({
    required String url,
    required StoryController controller,
    Key? key,
    BoxFit imageFit = BoxFit.fitWidth,
    Widget? caption,
    Widget? header,
    bool isSeenBefore = false,
    Map<String, String>? requestHeaders,
    Widget? loadingWidget,
    Widget? errorWidget,
    Duration? storyDuration,
  }) {
    return StoryItem(
      Container(
        key: key,
        color: Colors.black,
        child: Stack(
          children: <Widget>[
            StoryImage.url(
              url,
              controller: controller,
              fit: imageFit,
              requestHeaders: requestHeaders,
              loadingWidget: loadingWidget,
              errorWidget: errorWidget,
            ),
            if (caption != null)
              SafeArea(
                child: Align(alignment: Alignment.bottomCenter, child: caption),
              ),
            if (header != null)
              SafeArea(
                child: Align(alignment: Alignment.topCenter, child: header),
              ),
          ],
        ),
      ),
      isSeenBefore: isSeenBefore,
      storyDuration: storyDuration ?? Duration(seconds: 3),
      type: StoryItemType.image,
      url: url,
    );
  }

  /// Shorthand for creating page video. [controller] should be same instance as
  /// one passed to the `StoryView`
  factory StoryItem.pageVideo(
    String url, {
    required StoryController controller,
    required Duration storyDuration,
    Key? key,
    Widget? caption,
    Widget? header,
    bool isSeenBefore = false,
    Map<String, String>? requestHeaders,
    Widget? loadingWidget,
    Widget? errorWidget,
  }) {
    return StoryItem(
      Container(
        key: key,
        color: Colors.black,
        child: Stack(
          children: <Widget>[
            StoryVideo.url(
              url,
              controller: controller,
              requestHeaders: requestHeaders,
              loadingWidget: loadingWidget,
              errorWidget: errorWidget,
            ),
            if (caption != null)
              SafeArea(
                child: Align(alignment: Alignment.bottomCenter, child: caption),
              ),
            if (header != null)
              SafeArea(
                child: Align(alignment: Alignment.topCenter, child: header),
              ),
          ],
        ),
      ),
      isSeenBefore: isSeenBefore,
      storyDuration: storyDuration,
      type: StoryItemType.video,
      url: url,
    );
  }
}
