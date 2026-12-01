import 'package:flutter/material.dart';

/// Teks yang menebalkan (atau memberi gaya khusus) setiap bagian yang cocok
/// dengan [query]. Pencocokan tidak membedakan huruf besar/kecil.
class HighlightedText extends StatelessWidget {
  const HighlightedText(
    this.text, {
    super.key,
    required this.query,
    required this.style,
    this.highlightStyle = const TextStyle(fontWeight: FontWeight.w800),
    this.maxLines,
  });

  final String text;
  final String query;
  final TextStyle style;
  final TextStyle highlightStyle;
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    final overflow = maxLines == null ? null : TextOverflow.ellipsis;
    if (query.isEmpty) {
      return Text(text, style: style, maxLines: maxLines, overflow: overflow);
    }
    return Text.rich(
      TextSpan(style: style, children: _spans()),
      maxLines: maxLines,
      overflow: overflow,
    );
  }

  List<TextSpan> _spans() {
    final lower = text.toLowerCase();
    final q = query.toLowerCase();
    final spans = <TextSpan>[];
    var start = 0;
    for (var i = lower.indexOf(q); i >= 0; i = lower.indexOf(q, start)) {
      spans
        ..add(TextSpan(text: text.substring(start, i)))
        ..add(TextSpan(
            text: text.substring(i, i + q.length), style: highlightStyle));
      start = i + q.length;
    }
    spans.add(TextSpan(text: text.substring(start)));
    return spans;
  }
}
