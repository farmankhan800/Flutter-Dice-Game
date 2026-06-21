import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:confetti/confetti.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:audioplayers/audioplayers.dart';
import '../models/game_model.dart';
import '../services/storage_service.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with TickerProviderStateMixin {
  // Dice values
  int _dice1 = 1;
  int _dice2 = 1;

  bool _player1Turn = true;
  int _player1Roll = 0;
  int _player2Roll = 0;

  // Scores (current match)
  int _score1 = 0;
  int _score2 = 0;

  // Round tracking
  int _currentRound = 1;
  int _maxRounds = 5;
  int _rollsThisRound = 0;

  // Player names
  String _player1Name = 'Player 1';
  String _player2Name = 'Player 2';

  // State flags
  bool _isRolling = false;
  bool _gameOver = false;
  String _roundResult = '';
  String _matchResult = '';

  // Animation controllers
  late AnimationController _dice1Controller;
  late AnimationController _dice2Controller;
  late AnimationController _shakeController;
  late Animation<double> _shakeAnimation;

  // Confetti
  late ConfettiController _confettiController;

  // History
  List<Map<String, dynamic>> _roundHistory = [];

  final Random _random = Random();
  final AudioPlayer _audioPlayer = AudioPlayer();

  // Dice emoji faces
  final List<String> _diceFaces = ['', '⚀', '⚁', '⚂', '⚃', '⚄', '⚅'];

  @override
  void initState() {
    super.initState();
    _loadSettings();

    _dice1Controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _dice2Controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _shakeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _shakeController, curve: Curves.elasticOut),
    );
    _confettiController =
        ConfettiController(duration: const Duration(seconds: 3));
  }

  Future<void> _loadSettings() async {
    final settings = await StorageService.getSettings();
    setState(() {
      _player1Name = settings['player1Name'] ?? 'Player 1';
      _player2Name = settings['player2Name'] ?? 'Player 2';
      _maxRounds = settings['maxRounds'] ?? 5;
    });
  }
  Future<void> _playDiceSound() async {
    final settings = await StorageService.getSettings();
    final soundEnabled = settings['soundEnabled'] ?? true;

    if (soundEnabled) {
      await _audioPlayer.play(
        AssetSource('sounds/dice_roll.mp3'),
      );
    }
  }
  @override
  void dispose() {
    _dice1Controller.dispose();
    _dice2Controller.dispose();
    _shakeController.dispose();
    _confettiController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _rollDice() async {
    if (_isRolling || _gameOver) return;

    final settings = await StorageService.getSettings();
    final vibrationEnabled = settings['vibrationEnabled'] ?? true;

    if (vibrationEnabled) {
      HapticFeedback.mediumImpact();
    }

    _playDiceSound();

    setState(() {
      _isRolling = true;
      _roundResult = '';
    });

    await Future.delayed(const Duration(milliseconds: 600));

    final roll = _random.nextInt(6) + 1;

    if (_player1Turn) {
      setState(() {
        _dice1 = roll;
        _player1Roll = roll;
        _player1Turn = false;
        _isRolling = false;
        _roundResult = '$_player2Name Turn';
      });
    } else {
      setState(() {
        _dice2 = roll;
        _player2Roll = roll;
        _isRolling = false;
      });

      String result;

      if (_player1Roll > _player2Roll) {
        _score1++;
        result = '$_player1Name wins this round! 🎉';
      } else if (_player2Roll > _player1Roll) {
        _score2++;
        result = '$_player2Name wins this round! 🎉';
      } else {
        result = "It's a Draw! 🤝";
      }

      _roundHistory.insert(0, {
        'round': _currentRound,
        'd1': _player1Roll,
        'd2': _player2Roll,
        'result': result,
      });

      setState(() {
        _roundResult = result;
      });

      if (_currentRound >= _maxRounds) {
        await Future.delayed(const Duration(milliseconds: 700));
        _endGame();
      } else {
        setState(() {
          _currentRound++;
          _player1Turn = true;
          _player1Roll = 0;
          _player2Roll = 0;
          _dice1 = 1;
          _dice2 = 1;
        });
      }
    }
  }

  void _endGame() async {
    String match;
    if (_score1 > _score2) {
      match = '🏆 $_player1Name WINS THE MATCH!';
      _confettiController.play();
    } else if (_score2 > _score1) {
      match = '🏆 $_player2Name WINS THE MATCH!';
      _confettiController.play();
    } else {
      match = '🤝 MATCH DRAW!';
    }

    setState(() {
      _gameOver = true;
      _matchResult = match;
    });

    // Save to storage
    final result = GameResult(
      player1Name: _player1Name,
      player2Name: _player2Name,
      player1Score: _score1,
      player2Score: _score2,
      winner: _score1 > _score2
          ? _player1Name
          : _score2 > _score1
              ? _player2Name
              : 'Draw',
      playedAt: DateTime.now(),
    );
    await StorageService.saveGameResult(result);

    // Update stats
    final statsMap = await StorageService.getPlayerStats();
    _updateStats(statsMap, _player1Name, _score1 > _score2, _score1 == _score2);
    _updateStats(statsMap, _player2Name, _score2 > _score1, _score1 == _score2);
    await StorageService.savePlayerStats(statsMap);
  }

  void _updateStats(Map<String, PlayerStats> map, String name, bool won, bool draw) {
    map[name] ??= PlayerStats(name: name);
    if (won) {
      map[name]!.wins++;
    } else if (draw) {
      map[name]!.draws++;
    } else {
      map[name]!.losses++;
    }
  }

  void _resetGame() {
    setState(() {
      _dice1 = 1;
      _dice2 = 1;
      _score1 = 0;
      _score2 = 0;
      _currentRound = 1;
      _rollsThisRound = 0;
      _isRolling = false;
      _gameOver = false;
      _roundResult = '';
      _matchResult = '';
      _roundHistory = [];
      _player1Turn = true;
      _player1Roll = 0;
      _player2Roll = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background gradient
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF1A0533), Color(0xFF2D0B4E), Color(0xFF0D001A)],
              ),
            ),
          ),

          // Confetti
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              numberOfParticles: 50,
              gravity: 0.1,
              colors: const [
                Colors.purple, Colors.yellow, Colors.pink, Colors.cyan, Colors.orange,
              ],
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                _buildTopBar(),
                _buildScoreBoard(),
                const SizedBox(height: 8),
                _buildDiceArea(),
                const SizedBox(height: 8),
                _buildResultArea(),
                _buildRollButton(),
                const SizedBox(height: 8),
                _buildRoundHistory(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white10,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            'Round $_currentRound / $_maxRounds',
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          const Spacer(),
          GestureDetector(
            onTap: _resetGame,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white10,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.refresh_rounded, color: Colors.white, size: 22),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScoreBoard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.07),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildPlayerScore(_player1Name, _score1, const Color(0xFF9B59B6)),
          Column(
            children: [
              Text('VS', style: GoogleFonts.poppins(
                fontSize: 24, fontWeight: FontWeight.w900, color: Colors.white30,
              )),
            ],
          ),
          _buildPlayerScore(_player2Name, _score2, const Color(0xFF1ABC9C)),
        ],
      ),
    );
  }

  Widget _buildPlayerScore(String name, int score, Color color) {
    return Column(
      children: [
        CircleAvatar(
          backgroundColor: color.withOpacity(0.2),
          radius: 24,
          child: Text(
            name.isNotEmpty ? name[0].toUpperCase() : '?',
            style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 20),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          name.length > 10 ? '${name.substring(0, 10)}...' : name,
          style: GoogleFonts.poppins(fontSize: 13, color: Colors.white70),
        ),
        Text(
          '$score',
          style: GoogleFonts.poppins(
            fontSize: 36,
            fontWeight: FontWeight.w900,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildDiceArea() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildDice(_dice1, const Color(0xFF9B59B6), _player1Name),
          const Icon(Icons.flash_on_rounded, color: Colors.yellow, size: 36),
          _buildDice(_dice2, const Color(0xFF1ABC9C), _player2Name),
        ],
      ),
    );
  }

  Widget _buildDice(int value, Color color, String playerName) {
    return AnimatedBuilder(
      animation: _shakeAnimation,
      builder: (context, child) {
        return Transform.translate(
          offset: _isRolling
              ? Offset(
                  _random.nextDouble() * 6 - 3,
                  _random.nextDouble() * 6 - 3,
                )
              : Offset.zero,
          child: child,
        );
      },
      child: Container(
        width: 120,
        height: 120,
        decoration: BoxDecoration(
          color: color.withOpacity(0.15),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: color.withOpacity(0.6), width: 2),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.3),
              blurRadius: 20,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Center(
          child: Text(
            _diceFaces[value],
            style: const TextStyle(fontSize: 64),
          ),
        ),
      ),
    );
  }

  Widget _buildResultArea() {
    if (_gameOver) {
      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
        decoration: BoxDecoration(
          color: Colors.amber.withOpacity(0.15),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.amber.withOpacity(0.5)),
        ),
        child: Text(
          _matchResult,
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: Colors.amber,
          ),
        ),
      ).animate().scale(curve: Curves.elasticOut);
    }

    if (_roundResult.isEmpty) {
      return Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        child: Text(
          _player1Turn
              ? "🎲 $_player1Name Turn"
              : "🎲 $_player2Name Turn",
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
    }
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white12),
      ),
      child: Text(
        _roundResult,
        textAlign: TextAlign.center,
        style: GoogleFonts.poppins(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
    ).animate().fadeIn().slideY(begin: 0.2, end: 0);
  }

  Widget _buildRollButton() {
    if (_gameOver) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _resetGame,
                icon: const Icon(Icons.refresh_rounded),
                label: Text('Play Again', style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 16)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF9B59B6),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () => Navigator.pushNamed(context, '/leaderboard'),
                icon: const Icon(Icons.leaderboard_rounded),
                label: Text('Scores', style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 16)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1ABC9C),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: GestureDetector(
        onTap: _isRolling ? null : _rollDice,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 18),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: _isRolling
                  ? [Colors.grey.shade800, Colors.grey.shade700]
                  : [const Color(0xFF9B59B6), const Color(0xFF6C3483)],
            ),
            borderRadius: BorderRadius.circular(18),
            boxShadow: _isRolling
                ? []
                : [
                    BoxShadow(
                      color: const Color(0xFF9B59B6).withOpacity(0.4),
                      blurRadius: 20,
                      offset: const Offset(0, 6),
                    ),
                  ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                _isRolling
                    ? '🎲  Rolling...'
                    : _player1Turn
                    ? '🎲  ${_player1Name.toUpperCase()} ROLL'
                    : '🎲  ${_player2Name.toUpperCase()} ROLL',                style: GoogleFonts.poppins(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRoundHistory() {
    if (_roundHistory.isEmpty) return const Expanded(child: SizedBox());

    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Round History',
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: Colors.white38,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Expanded(
              child: ListView.builder(
                itemCount: _roundHistory.length,
                itemBuilder: (context, index) {
                  final item = _roundHistory[index];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 4),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        Text(
                          'R${item['round']}',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: Colors.purple[200],
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          '${_diceFaces[item['d1']]}  ${_diceFaces[item['d2']]}',
                          style: const TextStyle(fontSize: 18),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            item['result'],
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              color: Colors.white60,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
