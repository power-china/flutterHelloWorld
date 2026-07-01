import 'dart:math';
import 'constants.dart';

class Piece {
  String type;
  List<List<int>> shape;
  int x;
  int y;

  Piece({
    required this.type,
    required this.shape,
    required this.x,
    required this.y,
  });

  factory Piece.random() {
    final types = tetrominos.keys.toList();
    final type = types[Random().nextInt(types.length)];
    final shape = tetrominos[type]!.map((row) => List<int>.from(row)).toList();
    return Piece(
      type: type,
      shape: shape,
      x: boardWidth ~/ 2 - shape[0].length ~/ 2,
      y: 0,
    );
  }

  Piece rotated() {
    final n = shape.length;
    final m = shape[0].length;
    final rotated = List.generate(
      m,
      (i) => List.generate(n, (j) => shape[n - 1 - j][i]),
    );
    return Piece(type: type, shape: rotated, x: x, y: y);
  }
}
