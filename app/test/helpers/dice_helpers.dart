import 'dart:math';

class SequenceRandom implements Random {
  SequenceRandom(this.faces);

  SequenceRandom.always(int face) : faces = [face];

  final List<int> faces;
  int _next = 0;

  @override
  int nextInt(int max) {
    final face = faces[_next < faces.length ? _next++ : faces.length - 1];
    return (face - 1).clamp(0, max - 1);
  }

  @override
  double nextDouble() => 0;

  @override
  bool nextBool() => false;
}
