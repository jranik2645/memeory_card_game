import 'dart:core';
import 'dart:math';

import 'package:card_game/model/model.dart';
import 'package:flutter/material.dart';

class GameScreen extends StatefulWidget {
  final Difficulity difficulity;
  final GameConfig config;

  const GameScreen({
    super.key,
    required this.config,
    required this.difficulity,
  });

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with TickerProviderStateMixin {
  List<GameCard> cards = [];
  List<int> flippedCards = [];
  int moves = 0;
  int matches = 0;
  bool canFlip = true;
  bool gameStarted = false;
  DateTime? gameStartTime;
  late AnimationController _flipController;
  late AnimationController _matchController;
  late AnimationController _wrongController;

  final List<String> symbol = [
    "🧑‍🚀",
    "🎯",
    "🚀",
    "⚡",
    "🔥",
    "💎",
    "🪐",
    "⭐",
    "🌞",
    "🌙",
    "🎸",
    "🎹",
    "🥁",
    "🎤",
    "⚽",
    "🎾",
    "🏀",
    "🏈",
    "⚾",
    "🏐",
    "🏓",
    "🏸",
    "🎮",
    "🎲",
    "♟️",
    "🧩",
    "🎳",
  ];

  @override
  void initState() {
    super.initState();
    _initController();
    _initGame();
  }

  void _initController() {
    _flipController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 200),
    );

    _matchController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 500),
    );

    _wrongController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 100),
    );
  }

  @override
  void dispose() {
    _flipController.dispose();
    _matchController.dispose();
    _wrongController.dispose();
    super.dispose();
  }

  void _initGame() {
    cards.clear();
    flippedCards.clear();
    moves = 0;
    matches = 0;
    canFlip = true;
    gameStarted = false;
    gameStartTime = null;

    // ensure we don't take more pairs than available symbols
    final int pairCount = min(widget.config.pairs, symbol.length);

    List<String> gameSymbols = symbol.take(pairCount).toList();
    List<String> cardPairs = [...gameSymbols, ...gameSymbols];

    int totalCards = widget.config.gridSize * widget.config.gridSize;

    while (cardPairs.length < totalCards) {
      cardPairs.add('⭐');
    }

    cardPairs.shuffle(Random());

    for (int i = 0; i < totalCards; i++) {
      cards.add(GameCard(id: i, symbol: cardPairs[i]));
    }
    setState(() {});
  }

  void _flipCard(int index) {
    // NOTE: if canFlip==false we should not flip, so check !canFlip
    if (!canFlip ||
        cards[index].isFlipped ||
        cards[index].isMatched ||
        cards[index].isAnimating ||
        flippedCards.length >= 2) {
      return;
    }
    if (!gameStarted) {
      gameStarted = true;
      gameStartTime = DateTime.now();
    }

    setState(() {
      cards[index].isFlipped = true;
      cards[index].isAnimating = true;
      flippedCards.add(index);
    });

    _flipController.forward().then((_) {
      // animation finished
      _flipController.reset();
      setState(() {
        cards[index].isAnimating = false;
      });
    });

    if (flippedCards.length == 2) {
      moves++;
      _checkForMatch();
    }
  }

  void _checkForMatch() {
    canFlip = false;
    Future.delayed(Duration(milliseconds: 600), () {
      if (!mounted) return;

      int firstIndex = flippedCards[0];
      int secondIndex = flippedCards[1];

      if (cards[firstIndex].symbol == cards[secondIndex].symbol) {
        setState(() {
          cards[firstIndex].isMatched = true;
          cards[secondIndex].isMatched = true;
          matches++;
        });
        _matchController.forward().then((_) {
          if (mounted) {
            _matchController.reset();
          }
        });

        if (matches == min(widget.config.pairs, symbol.length)) {
          _showWinDialog();
        }
      } else {
        // wrong pair -> play wrong animation then flip back
        _wrongController.forward().then((_) {
          if (mounted) {
            _wrongController.reset();
            setState(() {
              cards[firstIndex].isFlipped = false;
              cards[secondIndex].isFlipped = false;
            });
          }
        });
      }

      if (mounted) {
        flippedCards.clear();
        canFlip = true;
      }
    });
  }

  String _getGameTime() {
    // safety: if game not started or gameStartTime is null -> 00:00
    if (!gameStarted || gameStartTime == null) return '00:00';

    final duration = DateTime.now().difference(gameStartTime!);
    final minutes = duration.inMinutes.toString().padLeft(2, '0');
    final seconds = (duration.inSeconds % 60).toString().padLeft(2, '0');

    return "$minutes:$seconds";
  }

  void _showWinDialog() {
    final gameTime = _getGameTime();
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Color(0xFF1A1A2E),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Column(
            children: [
              Text("🚀", style: TextStyle(fontSize: 50)),
              Text(
                "Congratulations!",
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          content: Container(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildStatRow(
                  'Difficulty',
                  widget.config.name,
                  widget.config.color,
                ),
                _buildStatRow('Timer', gameTime, widget.config.color),
                _buildStatRow('Moves', moves.toString(), Colors.orange),
                _buildStatRow(
                  'Matches',
                  '$matches/${widget.config.pairs}',
                  Colors.green,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _initGame();
              },
              child: Text("Play Again"),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.of(context).pop();
              },
              child: Text("Menu", style: TextStyle(color: Colors.white70)),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                _initGame();
              },
              child: Text("Play Again"),
              style: ElevatedButton.styleFrom(
                backgroundColor: widget.config.color,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildStatRow(String label, String value, Color color) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Text(label, style: TextStyle(color: Colors.white70)),
          SizedBox(width: 8),
          Text(
            value,
            style: TextStyle(color: color, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF16213E), Color(0xFF0F3460), Color(0xFF533483)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Container(
                padding: EdgeInsets.all(20),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      icon: Icon(Icons.arrow_back, color: Colors.white70),
                    ),
                    Expanded(
                      child: Text(
                        "${widget.config.name} Mode",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        _initGame();
                      },
                      icon: Icon(Icons.refresh, color: Colors.white),
                    ),
                  ],
                ),
              ),
              Container(
                margin: EdgeInsets.symmetric(vertical: 18, horizontal: 20),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.1),
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStaCard(
                      'Time',
                      _getGameTime(),
                      Colors.blue,
                      Icons.timer,
                    ),
                    _buildStaCard(
                      'Moves',
                      moves.toString(),
                      Colors.blue,
                      Icons.timer,
                    ),
                    _buildStaCard(
                      'Matches',
                      "$matches/${widget.config.pairs}",
                      Colors.green,
                      Icons.check_circle,
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: GridView.builder(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: widget.config.gridSize,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 8,
                    ),
                    itemCount: cards.length,
                    itemBuilder: (context, index) {
                      return _buildCard(index);
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStaCard(String title, String value, Color color, IconData icon) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.2),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 30, color: color),
        ),
        SizedBox(height: 5),
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildCard(int index) {
    GameCard card = cards[index];
    bool showFront = card.isFlipped || card.isMatched;

    return GestureDetector(
      onTap: () => _flipCard(index),
      child: AnimatedBuilder(
        animation: Listenable.merge([_matchController, _wrongController]),
        builder: (context, child) {
          double scale = 1.0;
          double shake = 0.0;

          if (card.isMatched) {
            scale = 1.0 + (_matchController.value * 0.15);
          }

          if (flippedCards.contains(index) && !card.isMatched) {
            shake = _wrongController.value * 5;
          }

          return Transform.translate(
            offset: Offset(shake, 0),
            child: Transform.scale(
              scale: scale,
              child: AnimatedContainer(
                duration: Duration(milliseconds: 300),
                decoration: BoxDecoration(
                  gradient: showFront
                      ? (card.isMatched
                      ? LinearGradient(
                    colors: [
                      Colors.green.shade400,
                      Colors.green.shade600,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                      : LinearGradient(
                    colors: [
                      Colors.blue.shade400,
                      Colors.blue.shade600,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ))
                      : LinearGradient(
                    colors: [
                      widget.config.color.withOpacity(0.8),
                      widget.config.color.withOpacity(0.6),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 10,
                      offset: Offset(0, 5),
                    ),
                  ],
                ),
                child: Center(
                  child: showFront
                      ? Text(
                    card.symbol,
                    style: TextStyle(
                      fontSize: widget.config.gridSize == 3
                          ? 70
                          : widget.config.gridSize == 4
                          ? 50
                          : 40,
                    ),
                  )
                      : Icon(
                    Icons.question_mark,
                    color: Colors.white.withOpacity(0.8),
                    size: widget.config.gridSize == 3
                        ? 70
                        : widget.config.gridSize == 4
                        ? 50
                        : 40,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
