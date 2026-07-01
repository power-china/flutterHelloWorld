import 'dart:async';
import 'package:flutter/material.dart';
import 'constants.dart';
import 'piece.dart';

class GameController with ChangeNotifier {
  List<List<String?>> board = [];
  Piece currentPiece = Piece.random();
  Piece? nextPiece;
  int score = 0;
  bool gameOver = false;
  Timer? _timer;

  GameController() {
    _initBoard();
    nextPiece = Piece.random();
    _startGame();
  }

  void _initBoard() {
    board = List.generate(
      boardHeight,
      (_) => List.filled(boardWidth, null),
    );
  }

  void _startGame() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(milliseconds: 500), (_) {
      if (!gameOver) {
        _moveDown();
      }
    });
  }

  void _moveDown() {
    if (_canMove(currentPiece, 0, 1)) {
      currentPiece.y++;
      notifyListeners();
    } else {
      _lockPiece();
    }
  }

  void _lockPiece() {
    for (var row = 0; row < currentPiece.shape.length; row++) {
      for (var col = 0; col < currentPiece.shape[row].length; col++) {
        if (currentPiece.shape[row][col] == 1) {
          final boardY = currentPiece.y + row;
          final boardX = currentPiece.x + col;
          if (boardY >= 0 && boardY < boardHeight && boardX >= 0 && boardX < boardWidth) {
            board[boardY][boardX] = currentPiece.type;
          }
        }
      }
    }
    _clearLines();
    _spawnNext();
  }

  void _clearLines() {
    int linesCleared = 0;
    for (int y = boardHeight - 1; y >= 0; y--) {
      if (board[y].every((cell) => cell != null)) {
        board.removeAt(y);
        board.insert(0, List.filled(boardWidth, null));
        linesCleared++;
        y++;
      }
    }
    if (linesCleared > 0) {
      score += [0, 100, 300, 500, 800][linesCleared];
      notifyListeners();
    }
  }

  void _spawnNext() {
    currentPiece = nextPiece!;
    nextPiece = Piece.random();
    if (!_canMove(currentPiece, 0, 0)) {
      gameOver = true;
      _timer?.cancel();
      notifyListeners();
    }
  }

  bool _canMove(Piece piece, int dx, int dy) {
    for (var row = 0; row < piece.shape.length; row++) {
      for (var col = 0; col < piece.shape[row].length; col++) {
        if (piece.shape[row][col] == 1) {
          final newY = piece.y + dy + row;
          final newX = piece.x + dx + col;
          if (newX < 0 || newX >= boardWidth || newY >= boardHeight) {
            return false;
          }
          if (newY >= 0 && board[newY][newX] != null) {
            return false;
          }
        }
      }
    }
    return true;
  }

  void moveLeft() {
    if (_canMove(currentPiece, -1, 0)) {
      currentPiece.x--;
      notifyListeners();
    }
  }

  void moveRight() {
    if (_canMove(currentPiece, 1, 0)) {
      currentPiece.x++;
      notifyListeners();
    }
  }

  void rotate() {
    final rotated = currentPiece.rotated();
    if (_canMove(rotated, 0, 0)) {
      currentPiece = rotated;
      notifyListeners();
    }
  }

  void hardDrop() {
    while (_canMove(currentPiece, 0, 1)) {
      currentPiece.y++;
    }
    _lockPiece();
    notifyListeners();
  }

  void restart() {
    _initBoard();
    currentPiece = Piece.random();
    nextPiece = Piece.random();
    score = 0;
    gameOver = false;
    _startGame();
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
