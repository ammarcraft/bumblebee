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
import 'package:serverpod_client/serverpod_client.dart' as _isc;

/// A collaborative BumbleBee room for real-time study and brainstorming.
abstract class Room
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  Room._({
    this.id,
    required this.joinCode,
    required this.title,
    String? status,
    String? workflowConfigJson,
    DateTime? createdAt,
    this.endedAt,
  }) : status = status ?? 'waiting',
       workflowConfigJson = workflowConfigJson ?? '{}',
       createdAt = createdAt ?? DateTime.now();

  factory Room({
    int? id,
    required String joinCode,
    required String title,
    String? status,
    String? workflowConfigJson,
    DateTime? createdAt,
    DateTime? endedAt,
  }) = _RoomImpl;

  factory Room.fromJson(Map<String, dynamic> jsonSerialization) {
    return Room(
      id: jsonSerialization['id'] as int?,
      joinCode: jsonSerialization['joinCode'] as String,
      title: jsonSerialization['title'] as String,
      status: jsonSerialization['status'] as String?,
      workflowConfigJson: jsonSerialization['workflowConfigJson'] as String?,
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
      endedAt: jsonSerialization['endedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['endedAt']),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  /// Short 6-character uppercase join code (e.g. BEE42X).
  String joinCode;

  /// Display title of the study/brainstorm room.
  String title;

  /// Room lifecycle status: waiting, live, or ended.
  String status;

  /// JSON configuration for workflow pipeline toggles.
  String workflowConfigJson;

  /// Timestamp when the room was created.
  DateTime createdAt;

  /// Timestamp when the room was ended, if applicable.
  DateTime? endedAt;

  /// Returns a shallow copy of this [Room]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Room copyWith({
    int? id,
    String? joinCode,
    String? title,
    String? status,
    String? workflowConfigJson,
    DateTime? createdAt,
    DateTime? endedAt = const _isc.$UndefinedDateTime(),
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Room',
      if (id != null) 'id': id,
      'joinCode': joinCode,
      'title': title,
      'status': status,
      'workflowConfigJson': workflowConfigJson,
      'createdAt': createdAt.toJson(),
      if (endedAt != null) 'endedAt': endedAt?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Room',
      if (id != null) 'id': id,
      'joinCode': joinCode,
      'title': title,
      'status': status,
      'workflowConfigJson': workflowConfigJson,
      'createdAt': createdAt.toJson(),
      if (endedAt != null) 'endedAt': endedAt?.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _RoomImpl extends Room {
  _RoomImpl({
    int? id,
    required String joinCode,
    required String title,
    String? status,
    String? workflowConfigJson,
    DateTime? createdAt,
    DateTime? endedAt,
  }) : super._(
         id: id,
         joinCode: joinCode,
         title: title,
         status: status,
         workflowConfigJson: workflowConfigJson,
         createdAt: createdAt,
         endedAt: endedAt,
       );

  /// Returns a shallow copy of this [Room]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  Room copyWith({
    Object? id = _Undefined,
    String? joinCode,
    String? title,
    String? status,
    String? workflowConfigJson,
    DateTime? createdAt,
    DateTime? endedAt = const _isc.$UndefinedDateTime(),
  }) {
    return Room(
      id: id is int? ? id : this.id,
      joinCode: joinCode ?? this.joinCode,
      title: title ?? this.title,
      status: status ?? this.status,
      workflowConfigJson: workflowConfigJson ?? this.workflowConfigJson,
      createdAt: createdAt ?? this.createdAt,
      endedAt: endedAt is _isc.UndefinedSentinel ? this.endedAt : endedAt,
    );
  }
}
