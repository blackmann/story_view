import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:flutter_cache_manager/flutter_cache_manager.dart';

import '../utils/enum.dart';

class VideoLoader {
  final String url;
  final Map<String, String>? requestHeaders;

  File? videoFile;
  LoadState state = LoadState.loading;

  StreamSubscription<FileResponse>? _subscription;

  VideoLoader(this.url, {this.requestHeaders});

  void loadVideo(VoidCallback onComplete, {VoidCallback? onLoading}) {
    // 1. Notify loading state
    onLoading?.call();
    this.state = LoadState.loading;

    // 2. Check if already loaded
    if (this.videoFile != null) {
      this.state = LoadState.success;
      onComplete();
      return; // Important: Stop execution here if already loaded
    }

    // 3. Start stream
    try {
      _subscription?.cancel();

      final Stream<FileResponse> stream = DefaultCacheManager().getFileStream(
        this.url,
        headers: this.requestHeaders,
      );

      _subscription = stream.listen(
        (fileResponse) {
          if (fileResponse is FileInfo) {
            if (this.videoFile == null) {
              this.videoFile = fileResponse.file;
              this.state = LoadState.success;
              onComplete();
            }
          }
        },
        onError: (error) {
          this.state = LoadState.failure;
          // You might want to add an onError callback parameter to loadVideo
          // to notify the UI of the failure.
        },
      );
    } catch (e) {
      this.state = LoadState.failure;
    }
  }

  void showLoading() {
    this.state = LoadState.loading;
  }

  /// Cancel active downloads/listeners to prevent memory leaks
  void dispose() {
    _subscription?.cancel();
  }
}
