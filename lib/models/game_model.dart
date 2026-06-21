class GameResult {
  final String player1Name;
  final String player2Name;
  final int player1Score;
  final int player2Score;
  final String winner;
  final DateTime playedAt;

  GameResult({
    required this.player1Name,
    required this.player2Name,
    required this.player1Score,
    required this.player2Score,
    required this.winner,
    required this.playedAt,
  });

  Map<String, dynamic> toJson() => {
        'player1Name': player1Name,
        'player2Name': player2Name,
        'player1Score': player1Score,
        'player2Score': player2Score,
        'winner': winner,
        'playedAt': playedAt.toIso8601String(),
      };

  factory GameResult.fromJson(Map<String, dynamic> json) => GameResult(
        player1Name: json['player1Name'],
        player2Name: json['player2Name'],
        player1Score: json['player1Score'],
        player2Score: json['player2Score'],
        winner: json['winner'],
        playedAt: DateTime.parse(json['playedAt']),
      );
}

class PlayerStats {
  final String name;
  int wins;
  int losses;
  int draws;
  int totalRolls;
  int highestRoll;

  PlayerStats({
    required this.name,
    this.wins = 0,
    this.losses = 0,
    this.draws = 0,
    this.totalRolls = 0,
    this.highestRoll = 0,
  });

  int get totalGames => wins + losses + draws;
  double get winRate => totalGames == 0 ? 0 : (wins / totalGames) * 100;

  Map<String, dynamic> toJson() => {
        'name': name,
        'wins': wins,
        'losses': losses,
        'draws': draws,
        'totalRolls': totalRolls,
        'highestRoll': highestRoll,
      };

  factory PlayerStats.fromJson(Map<String, dynamic> json) => PlayerStats(
        name: json['name'],
        wins: json['wins'] ?? 0,
        losses: json['losses'] ?? 0,
        draws: json['draws'] ?? 0,
        totalRolls: json['totalRolls'] ?? 0,
        highestRoll: json['highestRoll'] ?? 0,
      );
}
