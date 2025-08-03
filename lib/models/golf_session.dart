// Modèles de données simplifiés pour les tests
class GolfSession {
  final String id;
  final String userId;
  final DateTime date;
  final String clubUsed;
  final double targetDistance;
  final int numberOfBalls;
  final String weather;
  final DateTime? sessionStartTime;
  final DateTime? sessionEndTime;
  final String? golfCourseName;
  final double? golfCourseLatitude;
  final double? golfCourseLongitude;
  final List<Shot> shots;
  final SessionStats stats;

  const GolfSession({
    required this.id,
    required this.userId,
    required this.date,
    required this.clubUsed,
    required this.targetDistance,
    required this.numberOfBalls,
    required this.weather,
    this.sessionStartTime,
    this.sessionEndTime,
    this.golfCourseName,
    this.golfCourseLatitude,
    this.golfCourseLongitude,
    this.shots = const [],
    this.stats = const SessionStats(),
  });
  
  GolfSession copyWith({
    String? id,
    String? userId,
    DateTime? date,
    String? clubUsed,
    double? targetDistance,
    int? numberOfBalls,
    String? weather,
    DateTime? sessionStartTime,
    DateTime? sessionEndTime,
    String? golfCourseName,
    double? golfCourseLatitude,
    double? golfCourseLongitude,
    List<Shot>? shots,
    SessionStats? stats,
  }) {
    return GolfSession(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      date: date ?? this.date,
      clubUsed: clubUsed ?? this.clubUsed,
      targetDistance: targetDistance ?? this.targetDistance,
      numberOfBalls: numberOfBalls ?? this.numberOfBalls,
      weather: weather ?? this.weather,
      sessionStartTime: sessionStartTime ?? this.sessionStartTime,
      sessionEndTime: sessionEndTime ?? this.sessionEndTime,
      golfCourseName: golfCourseName ?? this.golfCourseName,
      golfCourseLatitude: golfCourseLatitude ?? this.golfCourseLatitude,
      golfCourseLongitude: golfCourseLongitude ?? this.golfCourseLongitude,
      shots: shots ?? this.shots,
      stats: stats ?? this.stats,
    );
  }
  
  // Factory pour tests
  factory GolfSession.test() => GolfSession(
    id: 'test-session-1',
    userId: 'test-user',
    date: DateTime.now(),
    clubUsed: 'Wedge 56°',
    targetDistance: 30.0,
    numberOfBalls: 10,
    weather: 'Ensoleillé',
    sessionStartTime: DateTime.now().subtract(const Duration(minutes: 45)),
    sessionEndTime: DateTime.now(),
    golfCourseName: 'Golf Club de Test',
    golfCourseLatitude: 48.8566,
    golfCourseLongitude: 2.3522,
    shots: Shot.testList(),
    stats: SessionStats.test(),
  );
  
  // Méthodes JSON pour Firebase
  Map<String, dynamic> toJson() => {
    'id': id,
    'userId': userId,
    'date': date.toIso8601String(),
    'clubUsed': clubUsed,
    'targetDistance': targetDistance,
    'numberOfBalls': numberOfBalls,
    'weather': weather,
    'sessionStartTime': sessionStartTime?.toIso8601String(),
    'sessionEndTime': sessionEndTime?.toIso8601String(),
    'golfCourseName': golfCourseName,
    'golfCourseLatitude': golfCourseLatitude,
    'golfCourseLongitude': golfCourseLongitude,
    'shots': shots.map((shot) => shot.toJson()).toList(),
    'stats': stats.toJson(),
  };
  
  factory GolfSession.fromJson(Map<String, dynamic> json) => GolfSession(
    id: json['id'] ?? '',
    userId: json['userId'] ?? '',
    date: DateTime.parse(json['date'] ?? DateTime.now().toIso8601String()),
    clubUsed: json['clubUsed'] ?? '',
    targetDistance: (json['targetDistance'] ?? 30.0).toDouble(),
    numberOfBalls: json['numberOfBalls'] ?? 10,
    weather: json['weather'] ?? 'Ensoleillé',
    sessionStartTime: json['sessionStartTime'] != null ? DateTime.parse(json['sessionStartTime']) : null,
    sessionEndTime: json['sessionEndTime'] != null ? DateTime.parse(json['sessionEndTime']) : null,
    golfCourseName: json['golfCourseName'],
    golfCourseLatitude: json['golfCourseLatitude']?.toDouble(),
    golfCourseLongitude: json['golfCourseLongitude']?.toDouble(),
    shots: (json['shots'] as List<dynamic>? ?? [])
        .map((shotJson) => Shot.fromJson(shotJson as Map<String, dynamic>))
        .toList(),
    stats: SessionStats.fromJson(json['stats'] ?? {}),
  );
}

class Shot {
  final String id;
  final int shotNumber;
  final double targetDistance;
  final double? actualDistance;
  final Position ballPosition;
  final String? notes;
  final String? photoUrl;
  final DateTime timestamp;

  const Shot({
    required this.id,
    required this.shotNumber,
    required this.targetDistance,
    this.actualDistance,
    required this.ballPosition,
    this.notes,
    this.photoUrl,
    required this.timestamp,
  });
  
  // Factory pour tests
  factory Shot.test(int number) => Shot(
    id: 'shot-$number',
    shotNumber: number,
    targetDistance: 30.0,
    actualDistance: 28.5 + (number * 0.5),
    ballPosition: Position(x: 0.1 * number, y: 0.2 * number),
    notes: 'Test shot $number',
    photoUrl: 'assets/test_shot_$number.jpg',
    timestamp: DateTime.now().subtract(Duration(minutes: number)),
  );
  
  static List<Shot> testList() => List.generate(5, (i) => Shot.test(i + 1));
  
  // Méthodes JSON pour Firebase
  Map<String, dynamic> toJson() => {
    'id': id,
    'shotNumber': shotNumber,
    'targetDistance': targetDistance,
    'actualDistance': actualDistance,
    'ballPosition': ballPosition.toJson(),
    'notes': notes,
    'photoUrl': photoUrl,
    'timestamp': timestamp.toIso8601String(),
  };
  
  factory Shot.fromJson(Map<String, dynamic> json) => Shot(
    id: json['id'] ?? '',
    shotNumber: json['shotNumber'] ?? 0,
    targetDistance: (json['targetDistance'] ?? 0.0).toDouble(),
    actualDistance: json['actualDistance'] != null ? (json['actualDistance'] as num).toDouble() : null,
    ballPosition: Position.fromJson(json['ballPosition'] ?? {}),
    notes: json['notes'],
    photoUrl: json['photoUrl'],
    timestamp: DateTime.parse(json['timestamp'] ?? DateTime.now().toIso8601String()),
  );
}

class Position {
  final double x;
  final double y;

  const Position({required this.x, required this.y});
  
  // Méthodes JSON pour Firebase
  Map<String, dynamic> toJson() => {
    'x': x,
    'y': y,
  };
  
  factory Position.fromJson(Map<String, dynamic> json) => Position(
    x: (json['x'] ?? 0.0).toDouble(),
    y: (json['y'] ?? 0.0).toDouble(),
  );
}

class SessionStats {
  final int totalShots;
  final double avgDistance;
  final double accuracy;

  const SessionStats({
    this.totalShots = 0,
    this.avgDistance = 0.0,
    this.accuracy = 0.0,
  });
  
  factory SessionStats.test() => SessionStats(
    totalShots: 5,
    avgDistance: 29.5,
    accuracy: 82.5,
  );
  
  // Méthodes JSON pour Firebase
  Map<String, dynamic> toJson() => {
    'totalShots': totalShots,
    'avgDistance': avgDistance,
    'accuracy': accuracy,
  };
  
  factory SessionStats.fromJson(Map<String, dynamic> json) => SessionStats(
    totalShots: json['totalShots'] ?? 0,
    avgDistance: (json['avgDistance'] ?? 0.0).toDouble(),
    accuracy: (json['accuracy'] ?? 0.0).toDouble(),
  );
} 