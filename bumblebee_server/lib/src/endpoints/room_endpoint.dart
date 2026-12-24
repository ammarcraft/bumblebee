import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../services/room_service.dart';

/// Endpoint managing instant study/brainstorm rooms, anonymous nickname joins,
/// host-authorized lifecycle transitions, and real-time room event streams.
class RoomEndpoint extends Endpoint {
  /// Creates a new room with a unique 6-character join code and registers the
  /// creator as the host participant.
  Future<RoomSession> createRoom(
    Session session,
    String title,
    String hostNickname,
  ) async {
    final cleanTitle = RoomService.validateTitle(title);
    final cleanHostName = RoomService.validateNickname(hostNickname);
    final callerToken = RoomService.generateCallerToken();

    return session.db.transaction((tx) async {
      late Room createdRoom;
      for (var attempt = 0; attempt < 8; attempt++) {
        final candidateCode = RoomService.generateJoinCode();
        final existing = await Room.db.findFirstRow(
          session,
          where: (t) => t.joinCode.equals(candidateCode),
          transaction: tx,
        );
        if (existing == null) {
          createdRoom = await Room.db.insertRow(
            session,
            Room(
              joinCode: candidateCode,
              title: cleanTitle,
              status: 'waiting',
              workflowConfigJson: RoomService.defaultWorkflowConfigJson,
              createdAt: DateTime.now().toUtc(),
            ),
            transaction: tx,
          );
          break;
        }
        if (attempt == 7) {
          throw RoomException(
            message: 'Could not allocate a unique room code. Please try again.',
            code: 'CODE_GENERATION_FAILED',
          );
        }
      }

      final host = await Participant.db.insertRow(
        session,
        Participant(
          roomId: createdRoom.id!,
          nickname: cleanHostName,
          role: 'host',
          isActive: true,
          sessionToken: callerToken,
          joinedAt: DateTime.now().toUtc(),
        ),
        transaction: tx,
      );

      final snapshot = await RoomService.buildSnapshot(
        session,
        createdRoom.id!,
        transaction: tx,
      );

      return RoomSession(
        room: createdRoom,
        participant: host.copyWith(sessionToken: null),
        callerToken: callerToken,
        snapshot: snapshot,
      );
    });
  }

  /// Joins an active room anonymously using its 6-character [joinCode] and a
  /// chosen [nickname], returning the full persisted snapshot for recovery.
  Future<RoomSession> joinRoom(
    Session session,
    String joinCode,
    String nickname,
  ) async {
    final normalizedCode = joinCode.trim().toUpperCase();
    if (normalizedCode.length != 6) {
      throw RoomException(
        message: 'Join code must be 6 characters.',
        code: 'INVALID_JOIN_CODE',
      );
    }
    final cleanNickname = RoomService.validateNickname(nickname);
    final callerToken = RoomService.generateCallerToken();

    final roomSession = await session.db.transaction((tx) async {
      final room = await Room.db.findFirstRow(
        session,
        where: (t) => t.joinCode.equals(normalizedCode),
        transaction: tx,
      );
      if (room == null) {
        throw RoomException(
          message: 'No room found with code $normalizedCode.',
          code: 'ROOM_NOT_FOUND',
        );
      }
      if (room.status == 'ended') {
        throw RoomException(
          message: 'Room $normalizedCode has already ended.',
          code: 'ROOM_ENDED',
        );
      }

      final activeParticipants = await Participant.db.find(
        session,
        where: (t) => t.roomId.equals(room.id!) & t.isActive.equals(true),
        transaction: tx,
      );
      final normalizedTarget = cleanNickname.toLowerCase();
      final duplicate = activeParticipants.any(
        (p) => p.nickname.trim().toLowerCase() == normalizedTarget,
      );
      if (duplicate) {
        throw RoomException(
          message: 'Nickname "$cleanNickname" is already active in this room.',
          code: 'NICKNAME_TAKEN',
        );
      }

      final participant = await Participant.db.insertRow(
        session,
        Participant(
          roomId: room.id!,
          nickname: cleanNickname,
          role: 'player',
          isActive: true,
          sessionToken: callerToken,
          joinedAt: DateTime.now().toUtc(),
        ),
        transaction: tx,
      );

      final snapshot = await RoomService.buildSnapshot(
        session,
        room.id!,
        transaction: tx,
      );

      return RoomSession(
        room: room,
        participant: participant.copyWith(sessionToken: null),
        callerToken: callerToken,
        snapshot: snapshot,
      );
    });

    await RoomService.broadcastEvent(
      session,
      RoomEvent(
        eventType: 'participant_joined',
        roomId: roomSession.room.id!,
        room: roomSession.room,
        participant: roomSession.participant,
        snapshot: roomSession.snapshot,
        message: '${roomSession.participant.nickname} joined the room',
        timestamp: DateTime.now().toUtc(),
      ),
    );

    return roomSession;
  }

  /// Fetches the latest persisted [RoomSnapshot] for late-joiner or reconnect
  /// recovery.
  Future<RoomSnapshot> getRoomSnapshot(
    Session session,
    int roomId,
    String callerToken,
  ) async {
    await RoomService.requireParticipant(
      session,
      roomId: roomId,
      callerToken: callerToken,
      requireActive: false,
    );
    return RoomService.buildSnapshot(session, roomId);
  }

  /// Updates the room status (`waiting`, `live`, or `ended`). Host-only.
  Future<Room> updateRoomStatus(
    Session session,
    int roomId,
    String status,
    String callerToken,
  ) async {
    final normalizedStatus = status.trim().toLowerCase();
    if (!RoomService.validStatuses.contains(normalizedStatus)) {
      throw RoomException(
        message: 'Invalid status "$status". Use waiting, live, or ended.',
        code: 'INVALID_STATUS',
      );
    }

    if (normalizedStatus == 'ended') {
      return endAndCleanupRoom(session, roomId, callerToken);
    }

    await RoomService.requireParticipant(
      session,
      roomId: roomId,
      callerToken: callerToken,
      requireHost: true,
    );

    final room = await Room.db.findById(session, roomId);
    if (room == null) {
      throw RoomException(
        message: 'Room not found.',
        code: 'ROOM_NOT_FOUND',
      );
    }
    if (room.status == 'ended') {
      throw RoomException(
        message: 'Ended rooms cannot be reopened.',
        code: 'ROOM_ENDED',
      );
    }

    final updated = await Room.db.updateRow(
      session,
      room.copyWith(status: normalizedStatus),
    );

    await RoomService.broadcastEvent(
      session,
      RoomEvent(
        eventType: 'room_status_changed',
        roomId: roomId,
        room: updated,
        message: 'Room status updated to $normalizedStatus',
        timestamp: DateTime.now().toUtc(),
      ),
    );

    return updated;
  }

  /// Ends the room and cleans temporary live participant session state.
  /// Host-only.
  Future<Room> endAndCleanupRoom(
    Session session,
    int roomId,
    String callerToken,
  ) async {
    await RoomService.requireParticipant(
      session,
      roomId: roomId,
      callerToken: callerToken,
      requireHost: true,
    );

    final endedRoom = await session.db.transaction((tx) async {
      final room = await Room.db.findById(
        session,
        roomId,
        transaction: tx,
      );
      if (room == null) {
        throw RoomException(
          message: 'Room not found.',
          code: 'ROOM_NOT_FOUND',
        );
      }

      final now = DateTime.now().toUtc();
      final updatedRoom = room.status == 'ended'
          ? room
          : await Room.db.updateRow(
              session,
              room.copyWith(status: 'ended', endedAt: now),
              transaction: tx,
            );

      final participants = await Participant.db.find(
        session,
        where: (t) => t.roomId.equals(roomId) & t.isActive.equals(true),
        transaction: tx,
      );
      if (participants.isNotEmpty) {
        await Participant.db.update(
          session,
          participants.map((p) => p.copyWith(isActive: false)).toList(),
          transaction: tx,
        );
      }

      return updatedRoom;
    });

    final snapshot = await RoomService.buildSnapshot(session, roomId);
    await RoomService.broadcastEvent(
      session,
      RoomEvent(
        eventType: 'room_ended',
        roomId: roomId,
        room: endedRoom,
        snapshot: snapshot,
        message: 'Room ended by host',
        timestamp: DateTime.now().toUtc(),
      ),
    );

    return endedRoom;
  }

  /// Marks the calling participant as inactive and notifies the room.
  Future<void> leaveRoom(
    Session session,
    int roomId,
    String callerToken,
  ) async {
    final cleanToken = callerToken.trim();
    if (cleanToken.isEmpty) return;

    final participant = await Participant.db.findFirstRow(
      session,
      where: (t) => t.roomId.equals(roomId) & t.sessionToken.equals(cleanToken),
    );
    if (participant == null || !participant.isActive) return;

    final updated = await Participant.db.updateRow(
      session,
      participant.copyWith(isActive: false),
    );
    final sanitizedParticipant = updated.copyWith(sessionToken: null);

    final snapshot = await RoomService.buildSnapshot(session, roomId);
    await RoomService.broadcastEvent(
      session,
      RoomEvent(
        eventType: 'participant_left',
        roomId: roomId,
        participant: sanitizedParticipant,
        snapshot: snapshot,
        message: '${sanitizedParticipant.nickname} left the room',
        timestamp: DateTime.now().toUtc(),
      ),
    );
  }

  /// Streams real-time room events (`sync_snapshot`, `participant_joined`,
  /// `participant_left`, `room_status_changed`, `room_ended`) to connected
  /// devices.
  Stream<RoomEvent> watchRoomEvents(
    Session session,
    int roomId,
    String callerToken,
  ) async* {
    await RoomService.requireParticipant(
      session,
      roomId: roomId,
      callerToken: callerToken,
      requireActive: false,
    );

    final updateStream = session.messages.createStream<RoomEvent>(
      RoomService.channelForRoom(roomId),
    );

    final snapshot = await RoomService.buildSnapshot(session, roomId);
    yield RoomEvent(
      eventType: 'sync_snapshot',
      roomId: roomId,
      room: snapshot.room,
      snapshot: snapshot,
      timestamp: DateTime.now().toUtc(),
    );

    await for (final event in updateStream) {
      yield event;
    }
  }
}
