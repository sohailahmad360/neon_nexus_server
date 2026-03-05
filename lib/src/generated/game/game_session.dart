/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:serverpod/serverpod.dart' as _i1;

abstract class GameSession
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  GameSession._({
    required this.sessionId,
    required this.userId,
    required this.levelId,
    required this.score,
    required this.currencyEarned,
    required this.startTime,
    required this.endTime,
    this.replayHash,
  });

  factory GameSession({
    required String sessionId,
    required String userId,
    required int levelId,
    required int score,
    required int currencyEarned,
    required DateTime startTime,
    required DateTime endTime,
    String? replayHash,
  }) = _GameSessionImpl;

  factory GameSession.fromJson(Map<String, dynamic> jsonSerialization) {
    return GameSession(
      sessionId: jsonSerialization['sessionId'] as String,
      userId: jsonSerialization['userId'] as String,
      levelId: jsonSerialization['levelId'] as int,
      score: jsonSerialization['score'] as int,
      currencyEarned: jsonSerialization['currencyEarned'] as int,
      startTime: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['startTime'],
      ),
      endTime: _i1.DateTimeJsonExtension.fromJson(jsonSerialization['endTime']),
      replayHash: jsonSerialization['replayHash'] as String?,
    );
  }

  String sessionId;

  String userId;

  int levelId;

  int score;

  int currencyEarned;

  DateTime startTime;

  DateTime endTime;

  String? replayHash;

  /// Returns a shallow copy of this [GameSession]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  GameSession copyWith({
    String? sessionId,
    String? userId,
    int? levelId,
    int? score,
    int? currencyEarned,
    DateTime? startTime,
    DateTime? endTime,
    String? replayHash,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'GameSession',
      'sessionId': sessionId,
      'userId': userId,
      'levelId': levelId,
      'score': score,
      'currencyEarned': currencyEarned,
      'startTime': startTime.toJson(),
      'endTime': endTime.toJson(),
      if (replayHash != null) 'replayHash': replayHash,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'GameSession',
      'sessionId': sessionId,
      'userId': userId,
      'levelId': levelId,
      'score': score,
      'currencyEarned': currencyEarned,
      'startTime': startTime.toJson(),
      'endTime': endTime.toJson(),
      if (replayHash != null) 'replayHash': replayHash,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _GameSessionImpl extends GameSession {
  _GameSessionImpl({
    required String sessionId,
    required String userId,
    required int levelId,
    required int score,
    required int currencyEarned,
    required DateTime startTime,
    required DateTime endTime,
    String? replayHash,
  }) : super._(
         sessionId: sessionId,
         userId: userId,
         levelId: levelId,
         score: score,
         currencyEarned: currencyEarned,
         startTime: startTime,
         endTime: endTime,
         replayHash: replayHash,
       );

  /// Returns a shallow copy of this [GameSession]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  GameSession copyWith({
    String? sessionId,
    String? userId,
    int? levelId,
    int? score,
    int? currencyEarned,
    DateTime? startTime,
    DateTime? endTime,
    Object? replayHash = _Undefined,
  }) {
    return GameSession(
      sessionId: sessionId ?? this.sessionId,
      userId: userId ?? this.userId,
      levelId: levelId ?? this.levelId,
      score: score ?? this.score,
      currencyEarned: currencyEarned ?? this.currencyEarned,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      replayHash: replayHash is String? ? replayHash : this.replayHash,
    );
  }
}
