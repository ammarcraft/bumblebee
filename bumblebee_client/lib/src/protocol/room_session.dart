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
import 'package:bumblebee_client/src/protocol/protocol.dart' as _i6bt3o4m;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'participant.dart' as _ih83ei55;
import 'room.dart' as _ieflxecy;
import 'room_snapshot.dart' as _idho5v64;

/// Authenticated room session payload returned on room creation or join.
abstract class RoomSession
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  RoomSession._({
    required this.room,
    required this.participant,
    required this.callerToken,
    required this.snapshot,
  });

  factory RoomSession({
    required _ieflxecy.Room room,
    required _ih83ei55.Participant participant,
    required String callerToken,
    required _idho5v64.RoomSnapshot snapshot,
  }) = _RoomSessionImpl;

  factory RoomSession.fromJson(Map<String, dynamic> jsonSerialization) {
    return RoomSession(
      room: _i6bt3o4m.Protocol().deserialize<_ieflxecy.Room>(
        jsonSerialization['room'],
      ),
      participant: _i6bt3o4m.Protocol().deserialize<_ih83ei55.Participant>(
        jsonSerialization['participant'],
      ),
      callerToken: jsonSerialization['callerToken'] as String,
      snapshot: _i6bt3o4m.Protocol().deserialize<_idho5v64.RoomSnapshot>(
        jsonSerialization['snapshot'],
      ),
    );
  }

  _ieflxecy.Room room;

  _ih83ei55.Participant participant;

  String callerToken;

  _idho5v64.RoomSnapshot snapshot;

  /// Returns a shallow copy of this [RoomSession]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  RoomSession copyWith({
    _ieflxecy.Room? room,
    _ih83ei55.Participant? participant,
    String? callerToken,
    _idho5v64.RoomSnapshot? snapshot,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'RoomSession',
      'room': room.toJson(),
      'participant': participant.toJson(),
      'callerToken': callerToken,
      'snapshot': snapshot.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'RoomSession',
      'room': room.toJsonForProtocol(),
      'participant': participant.toJsonForProtocol(),
      'callerToken': callerToken,
      'snapshot': snapshot.toJsonForProtocol(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _RoomSessionImpl extends RoomSession {
  _RoomSessionImpl({
    required _ieflxecy.Room room,
    required _ih83ei55.Participant participant,
    required String callerToken,
    required _idho5v64.RoomSnapshot snapshot,
  }) : super._(
         room: room,
         participant: participant,
         callerToken: callerToken,
         snapshot: snapshot,
       );

  /// Returns a shallow copy of this [RoomSession]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  RoomSession copyWith({
    _ieflxecy.Room? room,
    _ih83ei55.Participant? participant,
    String? callerToken,
    _idho5v64.RoomSnapshot? snapshot,
  }) {
    return RoomSession(
      room: room ?? this.room.copyWith(),
      participant: participant ?? this.participant.copyWith(),
      callerToken: callerToken ?? this.callerToken,
      snapshot: snapshot ?? this.snapshot.copyWith(),
    );
  }
}
