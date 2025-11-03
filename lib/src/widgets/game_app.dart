import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../brick_breaker.dart';
import '../config.dart';
import '../supabase/supabase_service.dart';
import 'overlay_screen.dart';
import 'score_card.dart';

class GameApp extends StatefulWidget {
  const GameApp({super.key});

  @override
  State<GameApp> createState() => _GameAppState();
}

class _GameAppState extends State<GameApp> {
  late final BrickBreaker game;
  final SupabaseService _supabaseService = SupabaseService();
  late Future<List<Map<String, dynamic>>> _topScores;
  final _navigatorKey = GlobalKey<NavigatorState>();

  @override
  void initState() {
    super.initState();
    game = BrickBreaker(onNewHighScore: _onNewHighScore);
    _topScores = _supabaseService.getTopScores().catchError((error) {
      print('Error getting top scores in initState: $error');
      return <Map<String, dynamic>>[];
    });
  }

  void _onNewHighScore(int score) {
    _showNameDialog(score);
  }

  Future<void> _showNameDialog(int score) async {
    final nameController = TextEditingController();
    final formKey = GlobalKey<FormState>();
    final topScores = await _topScores;
    print('Current score: $score, Top scores: $topScores');

    if (topScores.length < 5 ||
        (topScores.isNotEmpty && score > topScores.last['score'])) {
      return showDialog<void>(
        context: _navigatorKey.currentContext!,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text('New High Score!'),
            content: Form(
              key: formKey,
              child: TextFormField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Enter your name'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your name';
                  }
                  return null;
                },
              ),
            ),
            actions: <Widget>[
              TextButton(
                child: const Text('Submit'),
                onPressed: () async {
                  if (formKey.currentState!.validate()) {
                    final name = nameController.text;
                    if (topScores.length == 5) {
                      await _supabaseService.updateScore(
                          topScores.last['id'], name, score);
                    } else {
                      await _supabaseService.addScore(name, score);
                    }
                    Navigator.of(context).pop();
                    setState(() {
                      _topScores = _supabaseService.getTopScores();
                    });
                  }
                },
              ),
            ],
          );
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: _navigatorKey,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        textTheme: GoogleFonts.pressStart2pTextTheme().apply(
          bodyColor: const Color(0xff184e77),
          displayColor: const Color(0xff184e77),
        ),
      ),
      home: Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xffa9d6e5), Color(0xfff2e8cf)],
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Center(
                child: Column(
                  children: [
                    ScoreCard(score: game.score),
                    Expanded(
                      child: FittedBox(
                        child: SizedBox(
                          width: gameWidth,
                          height: gameHeight,
                          child: GameWidget(
                            game: game,
                            overlayBuilderMap: {
                              PlayState.welcome.name: (context, game) =>
                                  OverlayScreen(
                                    title: 'BRICK BREAKER',
                                    subtitle: 'A classic arcade game',
                                    child: Column(
                                      children: [
                                        ElevatedButton(
                                          onPressed: () {
                                            (game as BrickBreaker).startGame();
                                          },
                                          child: const Text('Play'),
                                        ),
                                        const SizedBox(height: 16),
                                        ElevatedButton(
                                          onPressed: () {
                                            _navigatorKey.currentState!.push(
                                              MaterialPageRoute(
                                                builder: (context) =>
                                                    LeaderboardScreen(
                                                        topScores: _topScores),
                                              ),
                                            );
                                          },
                                          child: const Text('Leaderboard'),
                                        ),
                                      ],
                                    ),
                                  ),
                              PlayState.gameOver.name: (context, game) =>
                                  OverlayScreen(
                                    title: 'G A M E   O V E R',
                                    subtitle: 'Tap to Play Again',
                                    child: ElevatedButton(
                                      onPressed: () {
                                        (game as BrickBreaker).resetGame();
                                      },
                                      child: const Text('Back to Menu'),
                                    ),
                                  ),
                              PlayState.won.name: (context, game) =>
                                  OverlayScreen(
                                    title: 'Y O U   W O N ! ! !',
                                    subtitle: 'Tap to Play Again',
                                    child: ElevatedButton(
                                      onPressed: () {
                                        (game as BrickBreaker).resetGame();
                                      },
                                      child: const Text('Back to Menu'),
                                    ),
                                  ),
                            },
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class LeaderboardScreen extends StatelessWidget {
  const LeaderboardScreen({super.key, required this.topScores});

  final Future<List<Map<String, dynamic>>> topScores;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Leaderboard'),
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: topScores,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return const Center(child: Text('Error loading scores'));
          }
          final scores = snapshot.data;
          if (scores == null || scores.isEmpty) {
            return const Center(child: Text('No high scores yet!'));
          }
          return ListView.builder(
            itemCount: scores.length,
            itemBuilder: (context, index) {
              final score = scores[index];
              return ListTile(
                title: Text(score['name']),
                trailing: Text(score['score'].toString()),
              );
            },
          );
        },
      ),
    );
  }
}