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
import 'package:neon_nexus_server/src/generated/protocol.dart' as _i2;

abstract class UserProfile
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  UserProfile._({
    required this.userId,
    required this.userName,
    required this.totalCurrency,
    required this.unlockedLevels,
    required this.inventoryItems,
  });

  factory UserProfile({
    required String userId,
    required String userName,
    required int totalCurrency,
    required List<int> unlockedLevels,
    required List<String> inventoryItems,
  }) = _UserProfileImpl;

  factory UserProfile.fromJson(Map<String, dynamic> jsonSerialization) {
    return UserProfile(
      userId: jsonSerialization['userId'] as String,
      userName: jsonSerialization['userName'] as String,
      totalCurrency: jsonSerialization['totalCurrency'] as int,
      unlockedLevels: _i2.Protocol().deserialize<List<int>>(
        jsonSerialization['unlockedLevels'],
      ),
      inventoryItems: _i2.Protocol().deserialize<List<String>>(
        jsonSerialization['inventoryItems'],
      ),
    );
  }

  String userId;

  String userName;

  int totalCurrency;

  List<int> unlockedLevels;

  List<String> inventoryItems;

  /// Returns a shallow copy of this [UserProfile]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  UserProfile copyWith({
    String? userId,
    String? userName,
    int? totalCurrency,
    List<int>? unlockedLevels,
    List<String>? inventoryItems,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'UserProfile',
      'userId': userId,
      'userName': userName,
      'totalCurrency': totalCurrency,
      'unlockedLevels': unlockedLevels.toJson(),
      'inventoryItems': inventoryItems.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'UserProfile',
      'userId': userId,
      'userName': userName,
      'totalCurrency': totalCurrency,
      'unlockedLevels': unlockedLevels.toJson(),
      'inventoryItems': inventoryItems.toJson(),
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _UserProfileImpl extends UserProfile {
  _UserProfileImpl({
    required String userId,
    required String userName,
    required int totalCurrency,
    required List<int> unlockedLevels,
    required List<String> inventoryItems,
  }) : super._(
         userId: userId,
         userName: userName,
         totalCurrency: totalCurrency,
         unlockedLevels: unlockedLevels,
         inventoryItems: inventoryItems,
       );

  /// Returns a shallow copy of this [UserProfile]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  UserProfile copyWith({
    String? userId,
    String? userName,
    int? totalCurrency,
    List<int>? unlockedLevels,
    List<String>? inventoryItems,
  }) {
    return UserProfile(
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      totalCurrency: totalCurrency ?? this.totalCurrency,
      unlockedLevels:
          unlockedLevels ?? this.unlockedLevels.map((e0) => e0).toList(),
      inventoryItems:
          inventoryItems ?? this.inventoryItems.map((e0) => e0).toList(),
    );
  }
}
