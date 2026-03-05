import 'package:serverpod/serverpod.dart';
import 'package:serverpod/protocol.dart' show AccessDeniedException;

import '../generated/protocol.dart';

/// Handles score submission, validation, and leaderboard (meta-game sync).
class GameEndpoint extends Endpoint {
  /// Submit session at end of level. Validates and persists score/currency.
  Future<GameSession> submitSession(
    Session session,
    GameSession clientSession,
  ) async {
    final auth = session.authenticated;
    if (auth == null) {
      throw AccessDeniedException(message: 'Must be logged in to submit score');
    }
    final userId = auth.userIdentifier.toString();

    // Basic validation: time and score sanity
    final duration =
        clientSession.endTime.difference(clientSession.startTime).inSeconds;
    if (duration < 0 || duration > 3600) {
      throw Exception('Invalid session duration');
    }
    if (clientSession.score < 0 || clientSession.currencyEarned < 0) {
      throw Exception('Score and currency must be non-negative');
    }

    return GameSession(
      sessionId: clientSession.sessionId,
      userId: userId,
      levelId: clientSession.levelId,
      score: clientSession.score,
      currencyEarned: clientSession.currencyEarned,
      startTime: clientSession.startTime,
      endTime: clientSession.endTime,
      replayHash: clientSession.replayHash,
    );
  }

  /// Get leaderboard entries for a level.
  Future<List<GameSession>> getLeaderboard(
    Session session, {
    required int levelId,
    int limit = 10,
  }) async {
    if (limit <= 0 || limit > 100) limit = 10;
    return [];
  }

  /// Get current user's profile (currency, unlocked levels, inventory).
  Future<UserProfile?> getUserProfile(Session session) async {
    final auth = session.authenticated;
    if (auth == null) return null;
    final userId = auth.userIdentifier.toString();

    return UserProfile(
      userId: userId,
      userName: 'Player',
      totalCurrency: 0,
      unlockedLevels: [1],
      inventoryItems: [],
    );
  }
}
