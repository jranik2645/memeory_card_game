import 'package:card_game/model/model.dart';
import 'package:card_game/screen/game_screen.dart';
import 'package:flutter/material.dart';

class MenuScreen extends StatelessWidget {
  // Rename to `configs` so usage in build() matches
  final Map<Difficulity, GameConfig> configs = {
    Difficulity.easy: GameConfig(
      gridSize: 3,
      pairs: 4,
      name: 'Easy',
      color: Colors.green,
      icon: Icons.sentiment_very_satisfied,
    ),
    Difficulity.medium: GameConfig(
      gridSize: 4,
      pairs: 8,
      name: 'Medium',
      color: Colors.orange,
      icon: Icons.sentiment_satisfied,
    ),
    Difficulity.hard: GameConfig(
      gridSize: 5,
      pairs: 12,
      name: 'Hard',
      color: Colors.redAccent,
      icon: Icons.sentiment_very_dissatisfied,
    ),
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(

        child: Container(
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
                  margin: EdgeInsets.only(bottom: 60),
                  child: Column(
                    children: [
                      Text("🧠", style: TextStyle(fontSize: 80)),
                      SizedBox(height: 20),
                      Text(
                        "Memory Master",
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        "Test your memory skills!",
                        style: TextStyle(fontSize: 18, color: Colors.white70),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 40),
                  child: Column(
                    children: Difficulity.values.map((difficulty) {
                      final config = configs[difficulty]!;
                      return Container(
                        margin: EdgeInsets.only(bottom: 20),
                        width: double.infinity,
                        child: _buildDifficultyButton(
                          context,
                          difficulty,
                          config,
                        ),
                      );
                    }).toList(),
                  ),
                ),
                SizedBox(height: 40),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 40),
                  child: Text(
                    "Choose your difficulty level",
                    style: TextStyle(fontSize: 20, color: Colors.white70),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDifficultyButton(
    BuildContext context,
    Difficulity difficulty,
    GameConfig config,
  ) {
    String description = "";
    switch (difficulty) {
      case Difficulity.easy:
        description = '3x3 Grid - 4 Pairs - Perfect for beginners';
        break;
      case Difficulity.medium:
        description = '4x4 Grid - 8 Pairs - Balanced Challenge';
        break;
      case Difficulity.hard:
        description = '5x5 Grid - 12 Pairs - Expert Level';
        break;
    }
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: config.color.withOpacity(0.2),
        foregroundColor: Colors.white,
        padding: EdgeInsets.all(20),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
          side: BorderSide(color: config.color, width: 2),
        ),
        elevation: 0,
      ),
      onPressed: () {
        Navigator.push(context,
            MaterialPageRoute(builder: (context)=>GameScreen(
               config:config, difficulity: difficulty,
            ))
        );
      },
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: config.color.withOpacity(0.3),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(config.icon, size: 30, color: config.color),
          ),
          SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  config.name,
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 5),
                Text(
                  description,
                  style: TextStyle(fontSize: 16, color: Colors.white70),
                ),
              ],
            ),
          ),
          Icon(Icons.arrow_back_ios, color: config.color, size: 20),
        ],
      ),
    );
  }
}
