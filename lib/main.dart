import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'game.dart';
import 'piece.dart';
import 'constants.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (context) => GameController(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '俄罗斯方块',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const GameScreen(),
    );
  }
}

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  final FocusNode _focusNode = FocusNode();

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('俄罗斯方块'),
      ),
      body: KeyboardListener(
        focusNode: _focusNode,
        autofocus: true,
        onKeyEvent: _handleKeyEvent,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Consumer<GameController>(
                builder: (context, game, child) {
                  return _buildGameInfo(game);
                },
              ),
              const SizedBox(height: 16),
              Consumer<GameController>(
                builder: (context, game, child) {
                  return _buildBoard(game);
                },
              ),
              const SizedBox(height: 16),
              _buildControls(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGameInfo(GameController game) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('分数: ${game.score}', style: const TextStyle(fontSize: 20)),
            const SizedBox(height: 8),
            Text('下一个:', style: const TextStyle(fontSize: 16)),
            if (game.nextPiece != null)
              _buildMiniPreview(game.nextPiece!),
          ],
        ),
        if (game.gameOver)
          ElevatedButton(
            onPressed: () => game.restart(),
            child: const Text('重新开始'),
          ),
      ],
    );
  }

  Widget _buildMiniPreview(Piece piece) {
    return SizedBox(
      width: 80,
      height: 80,
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: piece.shape[0].length,
        ),
        itemCount: piece.shape.length * piece.shape[0].length,
        itemBuilder: (context, index) {
          final row = index ~/ piece.shape[0].length;
          final col = index % piece.shape[0].length;
          final filled = piece.shape[row][col] == 1;
          return Container(
            margin: const EdgeInsets.all(1),
            decoration: BoxDecoration(
              color: filled ? tetrominoColors[piece.type] : Colors.grey[300],
              border: Border.all(color: Colors.black26),
            ),
          );
        },
      ),
    );
  }

  Widget _buildBoard(GameController game) {
    return Container(
      width: boardWidth * blockSize,
      height: boardHeight * blockSize,
      decoration: BoxDecoration(
        border: Border.all(color: Colors.black, width: 2),
        color: Colors.grey[100],
      ),
      child: Stack(
        children: [
          _buildGrid(),
          _buildLockedBlocks(game),
          _buildCurrentPiece(game),
          if (game.gameOver) _buildGameOverOverlay(),
        ],
      ),
    );
  }

  Widget _buildGrid() {
    return CustomPaint(
      size: Size(boardWidth * blockSize, boardHeight * blockSize),
      painter: GridPainter(),
    );
  }

  Widget _buildLockedBlocks(GameController game) {
    return Stack(
      children: [
        for (int y = 0; y < boardHeight; y++)
          for (int x = 0; x < boardWidth; x++)
            if (game.board[y][x] != null)
              Positioned(
                left: x * blockSize,
                top: y * blockSize,
                child: Container(
                  width: blockSize,
                  height: blockSize,
                  decoration: BoxDecoration(
                    color: tetrominoColors[game.board[y][x]],
                    border: Border.all(color: Colors.black54),
                  ),
                ),
              ),
      ],
    );
  }

  Widget _buildCurrentPiece(GameController game) {
    return Stack(
      children: [
        for (int row = 0; row < game.currentPiece.shape.length; row++)
          for (int col = 0; col < game.currentPiece.shape[row].length; col++)
            if (game.currentPiece.shape[row][col] == 1)
              Positioned(
                left: (game.currentPiece.x + col) * blockSize,
                top: (game.currentPiece.y + row) * blockSize,
                child: Container(
                  width: blockSize,
                  height: blockSize,
                  decoration: BoxDecoration(
                    color: tetrominoColors[game.currentPiece.type],
                    border: Border.all(color: Colors.black54),
                  ),
                ),
              ),
      ],
    );
  }

  Widget _buildGameOverOverlay() {
    return Container(
      color: Colors.black54,
      child: const Center(
        child: Text(
          '游戏结束',
          style: TextStyle(
            color: Colors.white,
            fontSize: 32,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildControls() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildControlButton(Icons.rotate_left, '旋转', () {
              context.read<GameController>().rotate();
            }),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildControlButton(Icons.arrow_left, '左', () {
              context.read<GameController>().moveLeft();
            }),
            const SizedBox(width: 16),
            _buildControlButton(Icons.arrow_downward, '下', () {
              context.read<GameController>().hardDrop();
            }),
            const SizedBox(width: 16),
            _buildControlButton(Icons.arrow_right, '右', () {
              context.read<GameController>().moveRight();
            }),
          ],
        ),
      ],
    );
  }

  Widget _buildControlButton(IconData icon, String label, VoidCallback onPressed) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      ),
    );
  }

  void _handleKeyEvent(KeyEvent event) {
    final game = context.read<GameController>();
    if (game.gameOver) return;

    if (event is KeyDownEvent) {
      switch (event.logicalKey) {
        case LogicalKeyboardKey.arrowLeft:
          game.moveLeft();
        case LogicalKeyboardKey.arrowRight:
          game.moveRight();
        case LogicalKeyboardKey.arrowDown:
          game.hardDrop();
        case LogicalKeyboardKey.arrowUp:
          game.rotate();
      }
    }
  }
}

class GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black12
      ..strokeWidth = 1;

    for (int x = 0; x <= boardWidth; x++) {
      canvas.drawLine(
        Offset(x * blockSize, 0),
        Offset(x * blockSize, size.height),
        paint,
      );
    }

    for (int y = 0; y <= boardHeight; y++) {
      canvas.drawLine(
        Offset(0, y * blockSize),
        Offset(size.width, y * blockSize),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
