import 'dart:convert';
import 'dart:math';

import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';

/// Shared server-side helpers for room authorization, snapshots, and events.
class RoomService {
  RoomService._();

  static const String defaultWorkflowConfigJson =
      '{"autoLink":true,"gapDetector":true,"autoSummarize":true}';

  static const Set<String> validStatuses = {'waiting', 'live', 'ended'};
  static const String _codeAlphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  static final Random _secureRandom = Random.secure();

  /// Returns the Serverpod message channel name for a given room.
  static String channelForRoom(int roomId) => 'room_$roomId';

  /// Generates a 6-character uppercase room join code.
  static String generateJoinCode() {
    return List.generate(
      6,
      (_) => _codeAlphabet[_secureRandom.nextInt(_codeAlphabet.length)],
    ).join();
  }

  /// Generates a high-entropy token for participant/host verification.
  static String generateCallerToken() {
    final bytes = List<int>.generate(32, (_) => _secureRandom.nextInt(256));
    return base64UrlEncode(bytes);
  }

  /// Validates a room title and returns the trimmed value.
  static String validateTitle(String rawTitle) {
    final title = rawTitle.trim();
    if (title.length < 2 || title.length > 80) {
      throw RoomException(
        message: 'Room title must be between 2 and 80 characters.',
        code: 'INVALID_TITLE',
      );
    }
    return title;
  }

  /// Validates a participant nickname and returns the trimmed value.
  static String validateNickname(String rawNickname) {
    final nickname = rawNickname.trim();
    if (nickname.length < 2 || nickname.length > 24) {
      throw RoomException(
        message: 'Nickname must be between 2 and 24 characters.',
        code: 'INVALID_NICKNAME',
      );
    }
    return nickname;
  }

  /// Verifies that [callerToken] belongs to a participant in [roomId].
  ///
  /// When [requireHost] is true, also enforces `role == 'host'`.
  /// When [requireActive] is true, also enforces `isActive == true`.
  static Future<Participant> requireParticipant(
    Session session, {
    required int roomId,
    required String callerToken,
    bool requireHost = false,
    bool requireActive = true,
    Transaction? transaction,
  }) async {
    final cleanToken = callerToken.trim();
    if (cleanToken.isEmpty) {
      throw RoomException(
        message: 'Missing room authorization token.',
        code: 'UNAUTHORIZED',
      );
    }

    final participant = await Participant.db.findFirstRow(
      session,
      where: (t) => t.roomId.equals(roomId) & t.sessionToken.equals(cleanToken),
      transaction: transaction,
    );

    if (participant == null) {
      throw RoomException(
        message: 'You are not authorized for this room.',
        code: 'UNAUTHORIZED',
      );
    }

    if (requireActive && !participant.isActive) {
      throw RoomException(
        message: 'Your room session is no longer active.',
        code: 'SESSION_INACTIVE',
      );
    }

    if (requireHost && participant.role != 'host') {
      throw RoomException(
        message: 'Only the room host can perform this action.',
        code: 'FORBIDDEN',
      );
    }

    return participant;
  }

  /// Builds a full persisted [RoomSnapshot] from PostgreSQL for initial load
  /// or late-joiner recovery.
  static Future<RoomSnapshot> buildSnapshot(
    Session session,
    int roomId, {
    Transaction? transaction,
  }) async {
    final room = await Room.db.findById(
      session,
      roomId,
      transaction: transaction,
    );
    if (room == null) {
      throw RoomException(
        message: 'Room not found.',
        code: 'ROOM_NOT_FOUND',
      );
    }

    final participants = await Participant.db.find(
      session,
      where: (t) => t.roomId.equals(roomId),
      orderBy: (t) => t.joinedAt,
      transaction: transaction,
    );

    return RoomSnapshot(
      room: room,
      participants: participants
          .map((p) => p.copyWith(sessionToken: null))
          .toList(),
      serverTime: DateTime.now().toUtc(),
    );
  }

  /// Publishes a [RoomEvent] to all active stream subscribers for that room.
  static Future<void> broadcastEvent(
    Session session,
    RoomEvent event,
  ) async {
    await session.messages.postMessage(
      channelForRoom(event.roomId),
      event,
    );
  }
}
