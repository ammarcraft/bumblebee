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
import 'package:bumblebee_server/src/generated/protocol.dart' as _ii9sxdo3;
import 'package:serverpod/serverpod.dart' as _is;
import 'participant.dart' as _ih83ei55;
import 'room.dart' as _ieflxecy;
import 'room_snapshot.dart' as _idho5v64;

/// Real-time room event broadcast over Serverpod streams.
abstract class RoomEvent
    implements _is.SerializableModel, _is.ProtocolSerialization {
  RoomEvent._({
    required this.eventType,
    required this.roomId,
    this.room,
    this.participant,
    this.snapshot,
    this.message,
    required this.timestamp,
  });

  factory RoomEvent({
    required String eventType,
    required int roomId,
    _ieflxecy.Room? room,
    _ih83ei55.Participant? participant,
    _idho5v64.RoomSnapshot? snapshot,
    String? message,
    required DateTime timestamp,
  }) = _RoomEventImpl;

  factory RoomEvent.fromJson(Map<String, dynamic> jsonSerialization) {
    return RoomEvent(
      eventType: jsonSerialization['eventType'] as String,
      roomId: jsonSerialization['roomId'] as int,
      room: jsonSerialization['room'] == null
          ? null
          : _ii9sxdo3.Protocol().deserialize<_ieflxecy.Room>(
              jsonSerialization['room'],
            ),
      participant: jsonSerialization['participant'] == null
          ? null
          : _ii9sxdo3.Protocol().deserialize<_ih83ei55.Participant>(
              jsonSerialization['participant'],
            ),
      snapshot: jsonSerialization['snapshot'] == null
          ? null
          : _ii9sxdo3.Protocol().deserialize<_idho5v64.RoomSnapshot>(
              jsonSerialization['snapshot'],
            ),
      message: jsonSerialization['message'] as String?,
      timestamp: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['timestamp'],
      ),
    );
  }

  String eventType;

  int roomId;

  _ieflxecy.Room? room;

  _ih83ei55.Participant? participant;

  _idho5v64.RoomSnapshot? snapshot;

  String? message;

  DateTime timestamp;

  /// Returns a shallow copy of this [RoomEvent]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  RoomEvent copyWith({
    String? eventType,
    int? roomId,
    _ieflxecy.Room? room = const _UndefinedRoomEvent$room(),
    _ih83ei55.Participant? participant =
        const _UndefinedRoomEvent$participant(),
    _idho5v64.RoomSnapshot? snapshot = const _UndefinedRoomEvent$snapshot(),
    String? message,
    DateTime? timestamp,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'RoomEvent',
      'eventType': eventType,
      'roomId': roomId,
      if (room != null) 'room': room?.toJson(),
      if (participant != null) 'participant': participant?.toJson(),
      if (snapshot != null) 'snapshot': snapshot?.toJson(),
      if (message != null) 'message': message,
      'timestamp': timestamp.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'RoomEvent',
      'eventType': eventType,
      'roomId': roomId,
      if (room != null) 'room': room?.toJsonForProtocol(),
      if (participant != null) 'participant': participant?.toJsonForProtocol(),
      if (snapshot != null) 'snapshot': snapshot?.toJsonForProtocol(),
      if (message != null) 'message': message,
      'timestamp': timestamp.toJson(),
    };
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UndefinedRoomEvent$room extends _is.UndefinedSentinel
    implements _ieflxecy.Room {
  const _UndefinedRoomEvent$room();
}

class _UndefinedRoomEvent$participant extends _is.UndefinedSentinel
    implements _ih83ei55.Participant {
  const _UndefinedRoomEvent$participant();
}

class _UndefinedRoomEvent$snapshot extends _is.UndefinedSentinel
    implements _idho5v64.RoomSnapshot {
  const _UndefinedRoomEvent$snapshot();
}

class _RoomEventImpl extends RoomEvent {
  _RoomEventImpl({
    required String eventType,
    required int roomId,
    _ieflxecy.Room? room,
    _ih83ei55.Participant? participant,
    _idho5v64.RoomSnapshot? snapshot,
    String? message,
    required DateTime timestamp,
  }) : super._(
         eventType: eventType,
         roomId: roomId,
         room: room,
         participant: participant,
         snapshot: snapshot,
         message: message,
         timestamp: timestamp,
       );

  /// Returns a shallow copy of this [RoomEvent]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  RoomEvent copyWith({
    String? eventType,
    int? roomId,
    _ieflxecy.Room? room = const _UndefinedRoomEvent$room(),
    _ih83ei55.Participant? participant =
        const _UndefinedRoomEvent$participant(),
    _idho5v64.RoomSnapshot? snapshot = const _UndefinedRoomEvent$snapshot(),
    Object? message = _Undefined,
    DateTime? timestamp,
  }) {
    return RoomEvent(
      eventType: eventType ?? this.eventType,
      roomId: roomId ?? this.roomId,
      room: room is _is.UndefinedSentinel ? this.room?.copyWith() : room,
      participant: participant is _is.UndefinedSentinel
          ? this.participant?.copyWith()
          : participant,
      snapshot: snapshot is _is.UndefinedSentinel
          ? this.snapshot?.copyWith()
          : snapshot,
      message: message is String? ? message : this.message,
      timestamp: timestamp ?? this.timestamp,
    );
  }
}
