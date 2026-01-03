import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

void main() {
  runApp(const TapGameApp());
}

class TapGameApp extends StatelessWidget {
  const TapGameApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Tap Game',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const IntroScreen(),
    );
  }
}

/* ---------------- INTRO SCREEN ---------------- */

class IntroScreen extends StatefulWidget {
  const IntroScreen({super.key});

  @override
  State<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends State<IntroScreen> {
  String difficulty = 'Easy';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'TAP GAME',
                style: TextStyle(fontSize: 36, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              const Text(
                'Tap the moving circles to score points!',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 30),

              DropdownButton<String>(
                value: difficulty,
                items: ['Easy', 'Medium', 'Hard']
                    .map((e) =>
                        DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (v) => setState(() => difficulty = v!),
              ),

              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => GameScreen(difficulty: difficulty),
                    ),
                  );
                },
                child: const Text('Start Game'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/* ---------------- GAME SCREEN ---------------- */

class GameScreen extends StatefulWidget {
  final String difficulty;
  const GameScreen({super.key, required this.difficulty});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  final Random random = Random();
  late Timer timer;

  int score = 0;
  int timeLeft = 30;
  bool isPaused = false;

  double x = 0.5;
  double y = 0.5;
  double speed = 1;

  @override
  void initState() {
    super.initState();
    _setDifficulty();
    _startTimer();
    _moveTarget();
  }

  void _setDifficulty() {
    if (widget.difficulty == 'Easy') speed = 1;
    if (widget.difficulty == 'Medium') speed = 1.5;
    if (widget.difficulty == 'Hard') speed = 2.2;
  }

  void _startTimer() {
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!isPaused) {
        setState(() => timeLeft--);
        if (timeLeft <= 0) _gameOver();
      }
    });
  }

  void _moveTarget() {
    Timer.periodic(
      Duration(milliseconds: (1000 ~/ speed)),
      (_) {
        if (!isPaused && mounted) {
          setState(() {
            x = random.nextDouble();
            y = random.nextDouble();
          });
        }
      },
    );
  }

  void _gameOver() {
    timer.cancel();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => GameOverScreen(score: score),
      ),
    );
  }

  void _hit() {
    setState(() => score += 10);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Score: $score  |  Time: $timeLeft'),
        actions: [
          IconButton(
            icon: Icon(isPaused ? Icons.play_arrow : Icons.pause),
            onPressed: () => setState(() => isPaused = !isPaused),
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      GameScreen(difficulty: widget.difficulty),
                ),
              );
            },
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          return Stack(
            children: [
              AnimatedPositioned(
                duration: const Duration(milliseconds: 300),
                left: x * (constraints.maxWidth - 60),
                top: y * (constraints.maxHeight - 60),
                child: GestureDetector(
                  onTap: _hit,
                  child: Container(
                    width: 60,
                    height: 60,
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/* ---------------- GAME OVER ---------------- */

class GameOverScreen extends StatelessWidget {
  final int score;
  const GameOverScreen({super.key, required this.score});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Game Over',
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            Text('Final Score: $score', style: const TextStyle(fontSize: 20)),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const IntroScreen()),
                );
              },
              child: const Text('Restart'),
            ),
          ],
        ),
      ),
    );
  }
}
