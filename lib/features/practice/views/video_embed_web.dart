import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:flutter/material.dart';

/// Plain YouTube embed, the same one the website uses.
class VideoEmbed extends StatelessWidget {
  final String videoId;

  const VideoEmbed({super.key, required this.videoId});

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: HtmlElementView.fromTagName(
        key: ValueKey(videoId),
        tagName: 'iframe',
        onElementCreated: (element) {
          final iframe = element as JSObject;
          iframe.setProperty(
            'src'.toJS,
            'https://www.youtube-nocookie.com/embed/$videoId?autoplay=1&rel=0'
                .toJS,
          );
          iframe.setProperty('title'.toJS, 'YouTube'.toJS);
          iframe.setProperty(
            'allow'.toJS,
            'autoplay; encrypted-media; fullscreen; picture-in-picture'.toJS,
          );
          iframe.setProperty('allowFullscreen'.toJS, true.toJS);
          final style = iframe.getProperty<JSObject>('style'.toJS);
          style.setProperty('border'.toJS, '0'.toJS);
          style.setProperty('width'.toJS, '100%'.toJS);
          style.setProperty('height'.toJS, '100%'.toJS);
        },
      ),
    );
  }
}
