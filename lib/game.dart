import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'kinyarwanda_words.dart';
import 'audio_player_service.dart';
import 'package:google_fonts/google_fonts.dart';

// Web-compatible Firebase import
import 'package:cloud_firestore/cloud_firestore.dart'
    show FirebaseFirestore, FieldValue;

// Platform check for web

// Web-compatible haptic feedback
void webSafeHapticFeedback([HapticType type = HapticType.light]) {
  if (!kIsWeb) {
    switch (type) {
      case HapticType.light:
        HapticFeedback.lightImpact();
        break;
      case HapticType.medium:
        HapticFeedback.mediumImpact();
        break;
      case HapticType.heavy:
        HapticFeedback.heavyImpact();
        break;
    }
  }
}

enum HapticType { light, medium, heavy }

// Custom neuron/brain cell painter for the visual effect
class NeuronPainter extends CustomPainter {
  final double progress;
  final Color color;

  NeuronPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: 0.7)
      ..style = PaintingStyle.fill;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.35;

    // Draw main neuron cell body with gradient effect
    paint.shader = RadialGradient(
      colors: [
        color.withValues(alpha: 0.9),
        color.withValues(alpha: 0.4),
      ],
    ).createShader(Rect.fromCircle(center: center, radius: radius));

    canvas.drawCircle(center, radius * progress, paint);

    // Draw glowing effect
    paint
      ..color = color.withValues(alpha: 0.3)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    canvas.drawCircle(center, radius * progress * 1.2, paint);

    // Draw connecting dendrites
    final dendritePaint = Paint()
      ..color = color.withValues(alpha: 0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;

    for (int i = 0; i < 6; i++) {
      final angle = (i * pi / 3) * progress;
      final startRadius = radius * 0.4;
      final endRadius = radius * 1.3 * progress;

      final start = Offset(
        center.dx + cos(angle) * startRadius,
        center.dy + sin(angle) * startRadius,
      );
      final end = Offset(
        center.dx + cos(angle) * endRadius,
        center.dy + sin(angle) * endRadius,
      );

      canvas.drawLine(start, end, dendritePaint);
    }
  }

  @override
  bool shouldRepaint(NeuronPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

// Professional letter button with modern styling
class LetterButton extends StatefulWidget {
  final String letter;
  final bool isUsed;
  final VoidCallback onTap;

  const LetterButton({
    required this.letter,
    required this.isUsed,
    required this.onTap,
    super.key,
  });

  @override
  State<LetterButton> createState() => _LetterButtonState();
}

class _LetterButtonState extends State<LetterButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  final bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.92).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTap() {
    if (widget.isUsed) return;
    webSafeHapticFeedback(HapticType.light);
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: widget.isUsed ? null : _handleTap,
              splashColor: const Color(0xFF6366F1).withValues(alpha: 0.3),
              highlightColor: const Color(0xFF8B5CF6).withValues(alpha: 0.2),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                decoration: BoxDecoration(
                  gradient: widget.isUsed
                      ? LinearGradient(
                          colors: [
                            Colors.grey.shade600,
                            Colors.grey.shade700,
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        )
                      : LinearGradient(
                          colors: _isPressed
                              ? [
                                  const Color(0xFF4F46E5),
                                  const Color(0xFF7C3AED),
                                ]
                              : [
                                  const Color(0xFF6366F1),
                                  const Color(0xFF8B5CF6),
                                ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: widget.isUsed
                          ? Colors.black.withValues(alpha: 0.2)
                          : _isPressed
                              ? const Color(0xFF6366F1).withValues(alpha: 0.3)
                              : const Color(0xFF6366F1).withValues(alpha: 0.4),
                      blurRadius: _isPressed ? 4 : 12,
                      offset: Offset(0, _isPressed ? 2 : 4),
                      spreadRadius: _isPressed ? 0 : 1,
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    widget.letter,
                    style: GoogleFonts.poppins(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: widget.isUsed
                          ? Colors.grey.shade400
                          : Colors.white,
                      letterSpacing: 2,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

// Professional brain visualization widget
class BrainWordVisualization extends StatefulWidget {
  final String word;
  final String currentInput;
  final bool isCompleted;

  const BrainWordVisualization({
    required this.word,
    required this.currentInput,
    required this.isCompleted,
    super.key,
  });

  @override
  State<BrainWordVisualization> createState() =>
      _BrainWordVisualizationState();
}

class _BrainWordVisualizationState extends State<BrainWordVisualization>
    with TickerProviderStateMixin {
  late List<AnimationController> _neuronControllers;
  late List<Animation<double>> _neuronAnimations;

  final List<Color> _colors = const [
    Color(0xFF6366F1),
    Color(0xFF8B5CF6),
    Color(0xFFEC4899),
    Color(0xFF10B981),
    Color(0xFFFBBF24),
    Color(0xFFF97316),
    Color(0xFF06B6D4),
    Color(0xFFEF4444),
  ];

  @override
  void initState() {
    super.initState();
    _initNeurons();
  }

  void _initNeurons() {
    _neuronControllers = List.generate(
      widget.word.length,
      (index) => AnimationController(
        duration: Duration(milliseconds: 400 + index * 80),
        vsync: this,
      ),
    );

    _neuronAnimations = _neuronControllers.map((controller) {
      return Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(parent: controller, curve: Curves.elasticOut),
      );
    }).toList();

    _updateNeuronAnimations();
  }

  void _updateNeuronAnimations() {
    for (int i = 0; i < _neuronControllers.length; i++) {
      if (i < widget.currentInput.length) {
        Future.delayed(Duration(milliseconds: i * 100), () {
          if (mounted) {
            _neuronControllers[i].forward();
          }
        });
      } else {
        _neuronControllers[i].reverse();
      }
    }
  }

  @override
  void didUpdateWidget(BrainWordVisualization oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentInput != widget.currentInput) {
      _updateNeuronAnimations();
    }
    if (oldWidget.word != widget.word) {
      _disposeNeurons();
      _initNeurons();
    }
  }

  void _disposeNeurons() {
    for (var controller in _neuronControllers) {
      controller.dispose();
    }
  }

  @override
  void dispose() {
    _disposeNeurons();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.white.withValues(alpha: 0.1),
            Colors.white.withValues(alpha: 0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.15),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6366F1).withValues(alpha: 0.2),
            blurRadius: 30,
            spreadRadius: 5,
          ),
        ],
      ),
      child: Column(
        children: [
          // Header with brain icon
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildGlowIcon(Icons.psychology, const Color(0xFF6366F1)),
              const SizedBox(width: 8),
              ShaderMask(
                shaderCallback: (bounds) => const LinearGradient(
                  colors: [
                    Color(0xFF6366F1),
                    Color(0xFFA855F7),
                  ],
                ).createShader(bounds),
                child: Text(
                  'Neuron Connection',
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              _buildGlowIcon(Icons.psychology, const Color(0xFF8B5CF6)),
            ],
          ),
          const SizedBox(height: 12),
          // Neuron visualization row
          SizedBox(
            height: 60,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List.generate(widget.word.length, (index) {
                final color = _colors[index % _colors.length];
                return AnimatedBuilder(
                  animation: _neuronAnimations[index],
                  builder: (context, child) {
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CustomPaint(
                          size: Size(32, 32),
                          painter: NeuronPainter(
                            progress: _neuronAnimations[index].value,
                            color: color,
                          ),
                        ),
                        const SizedBox(height: 4),
                        if (index < widget.currentInput.length)
                          Text(
                            widget.currentInput[index].toUpperCase(),
                            style: GoogleFonts.poppins(
                              color: color,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                      ],
                    );
                  },
                );
              }),
            ),
          ),
          const SizedBox(height: 12),
          // Progress indicator
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.black26,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.1),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: Icon(
                    widget.isCompleted ? Icons.check_circle : Icons.edit,
                    color: widget.isCompleted
                        ? const Color(0xFF10B981)
                        : const Color(0xFF6366F1),
                    size: 18,
                    key: ValueKey(widget.isCompleted),
                  ),
                ),
                const SizedBox(width: 8),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: Text(
                    widget.isCompleted
                        ? 'Complete!'
                        : '${widget.currentInput.length}/${widget.word.length} letters',
                    key: ValueKey(widget.isCompleted),
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGlowIcon(IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(icon, color: color, size: 16),
    );
  }
}

class PuzzleBoard extends StatefulWidget {
  final int level;
  final VoidCallback onAdvance;
  final Function(int) onAwardCoins;

  const PuzzleBoard({
    required this.level,
    required this.onAdvance,
    required this.onAwardCoins,
    super.key,
  });

  @override
  State<PuzzleBoard> createState() => _PuzzleBoardState();
}

class _PuzzleBoardState extends State<PuzzleBoard>
    with TickerProviderStateMixin {
  static const String _alphabet = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
  static const List<Offset> _directions = [
    Offset(1, 0),
    Offset(-1, 0),
    Offset(0, 1),
    Offset(0, -1),
    Offset(1, 1),
    Offset(1, -1),
    Offset(-1, 1),
    Offset(-1, -1),
  ];

  final AudioPlayerService audio = AudioPlayerService();

  // Brain animation
  late AnimationController _brainPulseController;
  late Animation<double> _brainPulseAnimation;

  // Level entrance animation
  late AnimationController _levelEntranceController;
  late Animation<double> _levelEntranceAnimation;

  late int _gridSize;
  late List<List<String>> _grid;
  late List<String> _words;
  final Map<String, Color> _foundWordColors = {};
  final Map<String, List<Offset>> _foundWordPaths = {};
  final Map<String, Color> _foundCellColors = {};

  bool _isDragging = false;
  Offset? _dragStart;
  Offset? _dragDirection;
  List<Offset> _currentPath = [];
  int _levelCoins = 0;

  final List<Color> _palette = const [
    Color(0xFF22C55E),
    Color(0xFF38BDF8),
    Color(0xFFF97316),
    Color(0xFFE879F9),
    Color(0xFFFACC15),
    Color(0xFF34D399),
    Color(0xFF60A5FA),
    Color(0xFFFB7185),
  ];

  @override
  void initState() {
    super.initState();

    // ----------------------------
    // Brain pulse animation
    // ----------------------------
    _brainPulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);

    _brainPulseAnimation = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(
        parent: _brainPulseController,
        curve: Curves.easeInOut,
      ),
    );

    // ----------------------------
    // Level entrance animation
    // ----------------------------
    _levelEntranceController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _levelEntranceAnimation = CurvedAnimation(
      parent: _levelEntranceController,
      curve: Curves.elasticOut,
    );

    _startLevel();
  }

  int _gridSizeForLevel(int level) {
    if (level <= 2) return 6;
    if (level <= 4) return 7;
    if (level <= 6) return 8;
    return 9;
  }

  int _wordCountForGrid(int size) {
    if (size <= 8) return 6;
    if (size == 9) return 7;
    if (size == 10) return 8;
    return 9;
  }

  List<String> _pickWords(List<String> pool, int count, int gridSize) {
    final picked = <String>[];
    for (final w in pool) {
      final word = w.toUpperCase();
      if (word.length <= gridSize && !picked.contains(word)) {
        picked.add(word);
        if (picked.length == count) break;
      }
    }
    if (picked.isEmpty) {
      picked.add('IZUBA');
    }
    return picked;
  }

  void _startLevel() {
    _gridSize = _gridSizeForLevel(widget.level);
    final base = levelWords[widget.level] ?? ['izuba'];
    final pool = [...base, ...extraWords]..shuffle();
    _words = _pickWords(pool, _wordCountForGrid(_gridSize), _gridSize);
    _buildGridWithWords();

    _foundWordColors.clear();
    _foundWordPaths.clear();
    _foundCellColors.clear();
    _currentPath = [];
    _dragStart = null;
    _dragDirection = null;
    _isDragging = false;
    _levelCoins = 0;

    _levelEntranceController.reset();
    _levelEntranceController.forward();

    setState(() {});
  }

  void _buildGridWithWords() {
    bool built = false;
    for (int attempt = 0; attempt < 25; attempt++) {
      _grid = List.generate(
        _gridSize,
        (_) => List.generate(_gridSize, (_) => ''),
      );

      final order = List<String>.from(_words)..shuffle();
      bool allPlaced = true;
      for (final word in order) {
        if (!_placeWord(word)) {
          allPlaced = false;
          break;
        }
      }

      if (allPlaced) {
        _fillEmptyCells();
        built = true;
        break;
      }
    }

    if (!built) {
      _grid = List.generate(
        _gridSize,
        (_) => List.generate(_gridSize, (_) => ''),
      );
      for (final word in _words) {
        _placeWord(word);
      }
      _fillEmptyCells();
    }
  }

  bool _placeWord(String word) {
    final random = Random();
    for (int attempt = 0; attempt < 200; attempt++) {
      final dir = _directions[random.nextInt(_directions.length)];
      final rowStart = random.nextInt(_gridSize);
      final colStart = random.nextInt(_gridSize);
      final endRow = rowStart + (dir.dy * (word.length - 1)).toInt();
      final endCol = colStart + (dir.dx * (word.length - 1)).toInt();

      if (endRow < 0 ||
          endRow >= _gridSize ||
          endCol < 0 ||
          endCol >= _gridSize) {
        continue;
      }

      bool fits = true;
      for (int i = 0; i < word.length; i++) {
        final r = rowStart + (dir.dy * i).toInt();
        final c = colStart + (dir.dx * i).toInt();
        final existing = _grid[r][c];
        if (existing.isNotEmpty && existing != word[i]) {
          fits = false;
          break;
        }
      }

      if (!fits) continue;

      for (int i = 0; i < word.length; i++) {
        final r = rowStart + (dir.dy * i).toInt();
        final c = colStart + (dir.dx * i).toInt();
        _grid[r][c] = word[i];
      }
      return true;
    }
    return false;
  }

  void _fillEmptyCells() {
    final random = Random();
    for (int r = 0; r < _gridSize; r++) {
      for (int c = 0; c < _gridSize; c++) {
        if (_grid[r][c].isEmpty) {
          _grid[r][c] = _alphabet[random.nextInt(_alphabet.length)];
        }
      }
    }
  }

  Offset? _cellFromPosition(Offset localPosition, double cellSize) {
    final col = (localPosition.dx / cellSize).floor();
    final row = (localPosition.dy / cellSize).floor();
    if (row < 0 || row >= _gridSize || col < 0 || col >= _gridSize) {
      return null;
    }
    return Offset(col.toDouble(), row.toDouble());
  }

  Offset? _normalizeDirection(Offset start, Offset current) {
    final dx = (current.dx - start.dx).toInt();
    final dy = (current.dy - start.dy).toInt();
    if (dx == 0 && dy == 0) return null;
    final adx = dx.abs();
    final ady = dy.abs();
    final isStraight = dx == 0 || dy == 0 || adx == ady;
    if (!isStraight) return null;
    return Offset(dx.sign.toDouble(), dy.sign.toDouble());
  }

  List<Offset> _buildPath(Offset start, Offset end, Offset direction) {
    final dx = (end.dx - start.dx).abs().toInt();
    final dy = (end.dy - start.dy).abs().toInt();
    final steps = max(dx, dy);
    final path = <Offset>[];
    for (int i = 0; i <= steps; i++) {
      final col = start.dx + direction.dx * i;
      final row = start.dy + direction.dy * i;
      path.add(Offset(col, row));
    }
    return path;
  }

  void _onDragStart(Offset localPosition, double cellSize) {
    final cell = _cellFromPosition(localPosition, cellSize);
    if (cell == null) return;
    setState(() {
      _isDragging = true;
      _dragStart = cell;
      _dragDirection = null;
      _currentPath = [cell];
    });
  }

  void _onDragUpdate(Offset localPosition, double cellSize) {
    if (!_isDragging || _dragStart == null) return;
    final cell = _cellFromPosition(localPosition, cellSize);
    if (cell == null) return;
    if (cell == _dragStart) {
      setState(() {
        _currentPath = [_dragStart!];
      });
      return;
    }

    if (_dragDirection == null) {
      final direction = _normalizeDirection(_dragStart!, cell);
      if (direction == null) return;
      _dragDirection = direction;
    }

    final direction = _dragDirection!;
    final dx = (cell.dx - _dragStart!.dx).toInt();
    final dy = (cell.dy - _dragStart!.dy).toInt();
    if (!(dx == 0 || dy == 0 || dx.abs() == dy.abs())) return;
    if (dx.sign != direction.dx.toInt() && dx != 0) return;
    if (dy.sign != direction.dy.toInt() && dy != 0) return;

    final path = _buildPath(_dragStart!, cell, direction);
    setState(() {
      _currentPath = path;
    });
  }

  Future<void> _onDragEnd() async {
    if (_currentPath.isEmpty) {
      _resetDrag();
      return;
    }

    final letters = _currentPath
        .map((p) => _grid[p.dy.toInt()][p.dx.toInt()])
        .join();
    final reversed = letters.split('').reversed.join();

    String? matched;
    if (_words.contains(letters)) {
      matched = letters;
    } else if (_words.contains(reversed)) {
      matched = reversed;
    }

    if (matched != null && !_foundWordPaths.containsKey(matched)) {
      final color = _palette[_foundWordPaths.length % _palette.length];
      _foundWordColors[matched] = color;
      _foundWordPaths[matched] = List.of(_currentPath);
      for (final pos in _currentPath) {
        final key = '${pos.dy.toInt()},${pos.dx.toInt()}';
        _foundCellColors[key] = color;
      }
      _levelCoins += 2;
      widget.onAwardCoins(2);
      await audio.playAttachedAudio();
      webSafeHapticFeedback(HapticType.medium);
    } else {
      webSafeHapticFeedback(HapticType.light);
    }

    if (_foundWordPaths.length == _words.length) {
      await _onLevelComplete();
    }

    _resetDrag();
  }

  List<Offset>? _findWordPath(String word) {
    for (int row = 0; row < _gridSize; row++) {
      for (int col = 0; col < _gridSize; col++) {
        if (_grid[row][col] != word[0]) continue;
        for (final dir in _directions) {
          final endRow = row + (dir.dy * (word.length - 1)).toInt();
          final endCol = col + (dir.dx * (word.length - 1)).toInt();
          if (endRow < 0 ||
              endRow >= _gridSize ||
              endCol < 0 ||
              endCol >= _gridSize) {
            continue;
          }

          bool matches = true;
          for (int i = 0; i < word.length; i++) {
            final r = row + (dir.dy * i).toInt();
            final c = col + (dir.dx * i).toInt();
            if (_grid[r][c] != word[i]) {
              matches = false;
              break;
            }
          }

          if (matches) {
            return List<Offset>.generate(
              word.length,
              (i) => Offset(
                col + dir.dx * i,
                row + dir.dy * i,
              ),
            );
          }
        }
      }
    }
    return null;
  }

  Future<void> _revealNextWord() async {
    final remaining =
        _words.where((w) => !_foundWordPaths.containsKey(w)).toList();
    if (remaining.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('All words are already found.')),
      );
      return;
    }

    final target = remaining.first;
    final path = _findWordPath(target);
    if (path == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('That word is not in the grid. Try restarting.'),
        ),
      );
      return;
    }

    final color = _palette[_foundWordPaths.length % _palette.length];
    setState(() {
      _foundWordColors[target] = color;
      _foundWordPaths[target] = path;
      for (final pos in path) {
        final key = '${pos.dy.toInt()},${pos.dx.toInt()}';
        _foundCellColors[key] = color;
      }
    });

    // Deduct 5 coins for using hint
    widget.onAwardCoins(-5);
    
    await audio.playAttachedAudio();
    webSafeHapticFeedback(HapticType.medium);

    if (_foundWordPaths.length == _words.length) {
      await _onLevelComplete();
    }
  }

  void _resetDrag() {
    setState(() {
      _isDragging = false;
      _dragStart = null;
      _dragDirection = null;
      _currentPath = [];
    });
  }

  Future<void> _onLevelComplete() async {
    final int coins = _levelCoins;

    if (!kIsWeb) {
      try {
        await FirebaseFirestore.instance.collection('leaderboard').add({
          'level': widget.level,
          'word': 'LEVEL_COMPLETE',
          'coins': coins,
          'timestamp': FieldValue.serverTimestamp(),
        });
      } catch (_) {}
    }

    await audio.playClap();

    if (mounted) {
      _showSuccessDialog(coins);
    }
  }

  void _showSuccessDialog(int coins) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => _SuccessDialog(
        coins: coins,
        word: 'Level Complete',
        onContinue: () {
          audio.stop();
          Navigator.pop(context);
          widget.onAdvance();
          _startLevel();
        },
      ),
    );
  }

  @override
  void dispose() {
    audio.dispose();
    _brainPulseController.dispose();
    _levelEntranceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Show hints for ALL levels (improved UX)
    final bool showHints = true;
    return ScaleTransition(
      scale: _levelEntranceAnimation,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Left side - Sidebar with level, instructions, hint button, and words
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(height: 16),

                  // Level indicator
                  ScaleTransition(
                    scale: _brainPulseAnimation,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFEC4899), Color(0xFFF43F5E)],
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                        ),
                        borderRadius: BorderRadius.circular(30),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFEC4899).withValues(alpha: 0.4),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.star, color: Colors.white, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            'Level ${widget.level}',
                            style: GoogleFonts.poppins(
                              fontSize: 18,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      'Drag across letters to find words',
                      style: GoogleFonts.poppins(
                        color: Colors.white70,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Hint button
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        Expanded(
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(14),
                              onTap: _revealNextWord,
                              splashColor: const Color(0xFF0EA5E9).withValues(alpha: 0.3),
                              highlightColor: const Color(0xFF10B981).withValues(alpha: 0.2),
                              child: Ink(
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [Color(0xFF0EA5E9), Color(0xFF10B981)],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  borderRadius: BorderRadius.circular(14),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFF0EA5E9).withValues(alpha: 0.4),
                                      blurRadius: 12,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(Icons.visibility, color: Colors.white, size: 20),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Need a hint?',
                                      style: GoogleFonts.poppins(
                                        fontWeight: FontWeight.w600,
                                        letterSpacing: 0.5,
                                        color: Colors.white,
                                        fontSize: 15,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withValues(alpha: 0.2),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(Icons.monetization_on, color: Color(0xFFFBBF24), size: 14),
                                          const SizedBox(width: 2),
                                          Text(
                                            '-5',
                                            style: GoogleFonts.poppins(
                                              fontWeight: FontWeight.bold,
                                              color: Colors.white,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  if (showHints) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Row(
                          children: [
                            Icon(
                              Icons.list_alt,
                              color: Colors.white70,
                              size: 16,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Find these ${_words.length} words',
                              style: GoogleFonts.poppins(
                                color: Colors.white70,
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 16),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.08),
                        ),
                      ),
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: _words.map((word) {
                          final isFound = _foundWordPaths.containsKey(word);
                          final color = _foundWordColors[word] ??
                              Colors.white.withValues(alpha: 0.8);
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color:
                                  isFound ? color.withValues(alpha: 0.2) : Colors.black26,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: isFound
                                    ? color.withValues(alpha: 0.6)
                                    : Colors.white24,
                                width: isFound ? 1.5 : 1,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (isFound)
                                  Icon(
                                    Icons.check_circle,
                                    color: color,
                                    size: 14,
                                  )
                                else
                                  Icon(
                                    Icons.search,
                                    color: Colors.white38,
                                    size: 14,
                                  ),
                                const SizedBox(width: 4),
                                Text(
                                  word.toLowerCase(),
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: isFound ? color : Colors.white70,
                                    decoration:
                                        isFound ? TextDecoration.lineThrough : null,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),

          // Right side - Letter grid (boxes)
          Expanded(
            child: Center(
              child: Container(
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.white.withValues(alpha: 0.12),
                      Colors.white.withValues(alpha: 0.06),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.15),
                    width: 1.2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.2),
                      blurRadius: 16,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    // Responsive grid sizing based on screen width
                    final screenWidth = MediaQuery.of(context).size.width;
                    final screenHeight = MediaQuery.of(context).size.height;
                    
                    // Calculate optimal grid size - responsive for mobile and web
                    double maxGridWidth;
                    if (screenWidth < 400) {
                      maxGridWidth = screenWidth - 48; // Smaller padding for mobile
                    } else if (screenWidth < 600) {
                      maxGridWidth = screenWidth - 64;
                    } else {
                      maxGridWidth = min(screenWidth * 0.85, 450); // Cap at 450 for tablets/desktop
                    }
                    
                    // Also consider height for very short screens
                    final maxAllowedHeight = screenHeight * 0.5;
                    final gridExtent = min(maxGridWidth, maxAllowedHeight);
                    final cellSize = gridExtent / _gridSize;
                    
                    return SizedBox(
                      height: gridExtent,
                      width: gridExtent,
                      child: GestureDetector(
                        onPanStart: (d) => _onDragStart(d.localPosition, cellSize),
                        onPanUpdate: (d) => _onDragUpdate(d.localPosition, cellSize),
                        onPanEnd: (_) => _onDragEnd(),
                        child: GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: _gridSize,
                            childAspectRatio: 1.0,
                            crossAxisSpacing: 3,
                            mainAxisSpacing: 3,
                          ),
                          itemCount: _gridSize * _gridSize,
                          itemBuilder: (context, index) {
                            final row = index ~/ _gridSize;
                            final col = index % _gridSize;
                            final letter = _grid[row][col];
                            final key = '$row,$col';
                            final foundColor = _foundCellColors[key];
                            final isSelected = _currentPath.any(
                              (p) => p.dx.toInt() == col && p.dy.toInt() == row,
                            );
                            
                            // Enhanced visual feedback
                            final bool isStartCell = _currentPath.isNotEmpty && 
                              _currentPath.first.dx.toInt() == col && 
                              _currentPath.first.dy.toInt() == row;
                            final bool isEndCell = _currentPath.length > 1 &&
                              _currentPath.last.dx.toInt() == col && 
                              _currentPath.last.dy.toInt() == row;
                            
                            final bgColor = foundColor ??
                                (isSelected
                                    ? const Color(0xFF60A5FA).withValues(alpha: 0.5)
                                    : Colors.white.withValues(alpha: 0.08));
                            final borderColor = foundColor ??
                                (isSelected
                                    ? const Color(0xFF60A5FA)
                                    : Colors.white.withValues(alpha: 0.12));

                            return AnimatedContainer(
                              duration: const Duration(milliseconds: 100),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: bgColor,
                                borderRadius: BorderRadius.circular(
                                  isStartCell || isEndCell ? 12 : 6,
                                ),
                                border: Border.all(
                                  color: (isStartCell || isEndCell) && isSelected
                                      ? const Color(0xFF93C5FD)
                                      : borderColor,
                                  width: (isStartCell || isEndCell) && isSelected ? 2 : 1,
                                ),
                                boxShadow: isSelected
                                    ? [
                                        BoxShadow(
                                          color: const Color(0xFF60A5FA).withValues(alpha: 0.3),
                                          blurRadius: 8,
                                          spreadRadius: 1,
                                        ),
                                      ]
                                    : null,
                              ),
                              child: Text(
                                letter,
                                style: GoogleFonts.poppins(
                                  color: foundColor != null
                                      ? Colors.white
                                      : (isSelected
                                          ? Colors.white
                                          : Colors.white.withValues(alpha: 0.9)),
                                  fontWeight: FontWeight.bold,
                                  fontSize: cellSize * 0.4, // Responsive font size
                                  letterSpacing: 1.2,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
class _SuccessDialog extends StatefulWidget {
  final int coins;
  final String word;
  final VoidCallback onContinue;

  const _SuccessDialog({
    required this.coins,
    required this.word,
    required this.onContinue,
  });

  @override
  State<_SuccessDialog> createState() => _SuccessDialogState();
}

class _SuccessDialogState extends State<_SuccessDialog>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _scaleAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.elasticOut,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.5, curve: Curves.easeOut),
      ),
    );

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: Opacity(
            opacity: _fadeAnimation.value,
            child: Dialog(
              backgroundColor: Colors.transparent,
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      const Color(0xFF1E293B),
                      const Color(0xFF0F172A),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: const Color(0xFF10B981).withValues(alpha: 0.5),
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF10B981).withValues(alpha: 0.3),
                      blurRadius: 30,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Success icon with glow
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF10B981), Color(0xFF059669)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF10B981).withValues(alpha: 0.5),
                            blurRadius: 20,
                            spreadRadius: 5,
                          ),
                        ],
                      ),
                      child:
                          const Icon(Icons.celebration, color: Colors.white, size: 40),
                    ),
                    const SizedBox(height: 20),

                    // Title
                    ShaderMask(
                      shaderCallback: (bounds) => const LinearGradient(
                        colors: [Color(0xFF10B981), Color(0xFF34D399)],
                      ).createShader(bounds),
                      child: Text(
                        'Congratulations!',
                        style: GoogleFonts.poppins(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),

                    Text(
                      'You found the word!',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: Colors.white60,
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Word display
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 12),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.2),
                        ),
                      ),
                      child: Column(
                        children: [
                          Text(
                            'Kinyarwanda:',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: Colors.white54,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            widget.word.toLowerCase(),
                            style: GoogleFonts.poppins(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              letterSpacing: 2,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Coins earned
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 10),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            const Color(0xFFFBBF24).withValues(alpha: 0.2),
                            const Color(0xFFF59E0B).withValues(alpha: 0.2),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: const Color(0xFFFBBF24).withValues(alpha: 0.5),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.monetization_on,
                              color: Color(0xFFFBBF24), size: 24),
                          const SizedBox(width: 8),
                          Text(
                            '+${widget.coins} coins',
                            style: GoogleFonts.poppins(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFFFBBF24),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Continue button
                    SizedBox(
                      width: double.infinity,
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: widget.onContinue,
                          splashColor: const Color(0xFF6366F1).withValues(alpha: 0.3),
                          highlightColor: const Color(0xFF8B5CF6).withValues(alpha: 0.2),
                          child: Ink(
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF6366F1).withValues(alpha: 0.5),
                                  blurRadius: 16,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  'Continue',
                                  style: GoogleFonts.poppins(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                const Icon(
                                    Icons.arrow_forward,
                                    color: Colors.white,
                                    size: 20),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}





