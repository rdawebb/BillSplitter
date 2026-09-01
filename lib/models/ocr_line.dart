/// Represents a single recognised line of text with its vertical position and height

library;

class OcrLine {
  final String text;
  final double top;
  final double bottom;
  final double left;

  const OcrLine({
    required this.text,
    required this.top,
    required this.bottom,
    required this.left,
  });

  double get centerY => (top + bottom) / 2;
  double get height => bottom - top;
}
