import 'package:flutter/material.dart';

const int boardWidth = 10;
const int boardHeight = 20;
const double blockSize = 30.0;

const Map<String, List<List<int>>> tetrominos = {
  'I': [
    [0, 0, 0, 0],
    [1, 1, 1, 1],
    [0, 0, 0, 0],
    [0, 0, 0, 0],
  ],
  'O': [
    [1, 1],
    [1, 1],
  ],
  'S': [
    [0, 1, 1],
    [1, 1, 0],
    [0, 0, 0],
  ],
  'Z': [
    [1, 1, 0],
    [0, 1, 1],
    [0, 0, 0],
  ],
  'L': [
    [0, 0, 1],
    [1, 1, 1],
    [0, 0, 0],
  ],
  'J': [
    [1, 0, 0],
    [1, 1, 1],
    [0, 0, 0],
  ],
  'T': [
    [0, 1, 0],
    [1, 1, 1],
    [0, 0, 0],
  ],
};

const Map<String, Color> tetrominoColors = {
  'I': Colors.cyan,
  'O': Colors.yellow,
  'S': Colors.green,
  'Z': Colors.red,
  'L': Colors.orange,
  'J': Colors.blue,
  'T': Colors.purple,
};
