import 'dart:async';

import 'package:bumblebee_client/bumblebee_client.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../client.dart';

/// Provides the shared generated Serverpod [Client].
final serverpodClientProvider = Provider<Client>((ref) => client);

/// Immutable activity log entry displayed in Host and Mobile live feeds.
class RoomActivityItem {
  const RoomActivityItem({
    required this.eventType,
    required this.message,
    required this.timestamp,
  });

  final String eventType;
  final String message;
  final DateTime timestamp;
}

/// Complete client state for the active BumbleBee room workspace.
class RoomWorkspaceState {
  const RoomWorkspaceState({
    this.room,
    this.self,
    this.callerToken,
    this.participants = const [],
    this.recentEvents = const [],
    this.isStreamConnected = false,
    this.isMutating = false,
    this.inlineError,
    this.lastSyncedAt,
  });

  const RoomWorkspaceState.empty()
    : room = null,
      self = null,
      callerToken = null,
      participants = const [],
      recentEvents = const [],
      isStreamConnected = false,
      isMutating = false,
      inlineError = null,
      lastSyncedAt = null;

  final Room? room;
  final Participant? self;
  final String? callerToken;
  final List<Participant> participants;
  final List<RoomActivityItem> recentEvents;
  final bool isStreamConnected;
  final bool isMutating;
  final String? inlineError;
  final DateTime? lastSyncedAt;

  bool get hasRoom => room != null && self != null && callerToken != null;
  bool get isHost => self?.role == 'host';
  bool get isEnded => room?.status == 'ended';

  List<Participant> get activeParticipants =>
      participants.where((p) => p.isActive).toList();

  RoomWorkspaceState copyWith({
    Room? room,
    Participant? self,
    String? callerToken,
    List<Participant>? participants,
    List<RoomActivityItem>? recentEvents,
    bool? isStreamConnected,
    bool? isMutating,
    String? inlineError,
    bool clearInlineError = false,
    DateTime? lastSyncedAt,
  }) {
    return RoomWorkspaceState(
      room: room ?? this.room,
      self: self ?? this.self,
      callerToken: callerToken ?? this.callerToken,
      participants: participants ?? this.participants,
      recentEvents: recentEvents ?? this.recentEvents,
      isStreamConnected: isStreamConnected ?? this.isStreamConnected,
      isMutating: isMutating ?? this.isMutating,
      inlineError: clearInlineError ? null : (inlineError ?? this.inlineError),
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
    );
  }
}

/// Manages room creation, anonymous join, real-time Serverpod stream sync,
/// host-authorized status transitions, and late-joiner/reconnect recovery.
class RoomWorkspaceNotifier extends AsyncNotifier<RoomWorkspaceState> {
  StreamSubscription<RoomEvent>? _eventSub;
  Timer? _reconnectTimer;

  @override
  Future<RoomWorkspaceState> build() async {
    ref.onDispose(() {
      _reconnectTimer?.cancel();
      unawaited(_eventSub?.cancel());
    });
    return const RoomWorkspaceState.empty();
  }

  String _describeError(Object error) {
    if (error is RoomException) {
      return error.message;
    }
    return error.toString().replaceFirst('Exception: ', '');
  }

  Future<void> createRoom({
    required String title,
    required String hostNickname,
  }) async {
    state = const AsyncValue.loading();
    final api = ref.read(serverpodClientProvider);

    try {
      final session = await api.room.createRoom(title, hostNickname);
      final initialState = _stateFromSession(
        session,
        initialMessage: 'Room ${session.room.joinCode} created',
      );
      state = AsyncValue.data(initialState);
      _subscribeToRoom(session.room.id!, session.callerToken);
    } catch (error) {
      state = AsyncValue.data(
        const RoomWorkspaceState.empty().copyWith(
          inlineError: _describeError(error),
        ),
      );
    }
  }

  Future<void> joinRoom({
    required String joinCode,
    required String nickname,
  }) async {
    state = const AsyncValue.loading();
    final api = ref.read(serverpodClientProvider);

    try {
      final session = await api.room.joinRoom(joinCode, nickname);
      final initialState = _stateFromSession(
        session,
        initialMessage:
            'Joined ${session.room.title} as ${session.participant.nickname}',
      );
      state = AsyncValue.data(initialState);
      _subscribeToRoom(session.room.id!, session.callerToken);
    } catch (error) {
      state = AsyncValue.data(
        const RoomWorkspaceState.empty().copyWith(
          inlineError: _describeError(error),
        ),
      );
    }
  }

  Future<void> refreshSnapshot() async {
    final current = state.valueOrNull;
    if (current == null || !current.hasRoom) return;

    final api = ref.read(serverpodClientProvider);
    state = AsyncValue.data(
      current.copyWith(isMutating: true, clearInlineError: true),
    );
    try {
      final snapshot = await api.room.getRoomSnapshot(
        current.room!.id!,
        current.callerToken!,
      );
      final refreshed = _applySnapshot(current, snapshot).copyWith(
        isMutating: false,
        lastSyncedAt: snapshot.serverTime,
      );
      state = AsyncValue.data(refreshed);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> updateRoomStatus(String status) async {
    final current = state.valueOrNull;
    if (current == null || !current.hasRoom) return;

    final api = ref.read(serverpodClientProvider);
    state = AsyncValue.data(
      current.copyWith(isMutating: true, clearInlineError: true),
    );
    try {
      final updatedRoom = await api.room.updateRoomStatus(
        current.room!.id!,
        status,
        current.callerToken!,
      );
      final latest = state.valueOrNull ?? current;
      state = AsyncValue.data(
        latest.copyWith(room: updatedRoom, isMutating: false),
      );
    } catch (error) {
      final latest = state.valueOrNull ?? current;
      state = AsyncValue.data(
        latest.copyWith(
          isMutating: false,
          inlineError: _describeError(error),
        ),
      );
    }
  }

  Future<void> endAndCleanupRoom() async {
    final current = state.valueOrNull;
    if (current == null || !current.hasRoom) return;

    final api = ref.read(serverpodClientProvider);
    state = AsyncValue.data(
      current.copyWith(isMutating: true, clearInlineError: true),
    );
    try {
      final ended = await api.room.endAndCleanupRoom(
        current.room!.id!,
        current.callerToken!,
      );
      final latest = state.valueOrNull ?? current;
      state = AsyncValue.data(
        latest.copyWith(room: ended, isMutating: false),
      );
    } catch (error) {
      final latest = state.valueOrNull ?? current;
      state = AsyncValue.data(
        latest.copyWith(
          isMutating: false,
          inlineError: _describeError(error),
        ),
      );
    }
  }

  Future<void> leaveRoom() async {
    final current = state.valueOrNull;
    _reconnectTimer?.cancel();
    await _eventSub?.cancel();
    _eventSub = null;

    if (current != null && current.hasRoom && !current.isEnded) {
      final api = ref.read(serverpodClientProvider);
      try {
        await api.room.leaveRoom(current.room!.id!, current.callerToken!);
      } catch (_) {
        // Best-effort leave notification on disconnect.
      }
    }

    state = const AsyncValue.data(RoomWorkspaceState.empty());
  }

  void clearError() {
    final current = state.valueOrNull;
    if (current != null) {
      state = AsyncValue.data(current.copyWith(clearInlineError: true));
    } else {
      state = const AsyncValue.data(RoomWorkspaceState.empty());
    }
  }

  RoomWorkspaceState _stateFromSession(
    RoomSession session, {
    required String initialMessage,
  }) {
    return RoomWorkspaceState(
      room: session.room,
      self: session.participant,
      callerToken: session.callerToken,
      participants: session.snapshot.participants,
      recentEvents: [
        RoomActivityItem(
          eventType: 'session_started',
          message: initialMessage,
          timestamp: session.snapshot.serverTime,
        ),
      ],
      isStreamConnected: false,
      lastSyncedAt: session.snapshot.serverTime,
    );
  }

  void _subscribeToRoom(int roomId, String callerToken) {
    _reconnectTimer?.cancel();
    unawaited(_eventSub?.cancel());

    final api = ref.read(serverpodClientProvider);
    final stream = api.room.watchRoomEvents(roomId, callerToken);

    _eventSub = stream.listen(
      (event) {
        final current = state.valueOrNull;
        if (current == null || current.room?.id != roomId) return;

        var next = current.copyWith(
          isStreamConnected: true,
          lastSyncedAt: event.timestamp,
        );

        if (event.snapshot != null) {
          next = _applySnapshot(next, event.snapshot!);
        } else if (event.room != null) {
          next = next.copyWith(room: event.room);
        }

        if (event.message != null && event.message!.isNotEmpty) {
          final updatedFeed = [
            RoomActivityItem(
              eventType: event.eventType,
              message: event.message!,
              timestamp: event.timestamp,
            ),
            ...next.recentEvents,
          ].take(30).toList();
          next = next.copyWith(recentEvents: updatedFeed);
        }

        state = AsyncValue.data(next);
      },
      onError: (Object error) {
        final current = state.valueOrNull;
        if (current == null || current.room?.id != roomId) return;
        state = AsyncValue.data(
          current.copyWith(
            isStreamConnected: false,
            inlineError: 'Live sync interrupted — reconnecting...',
          ),
        );
        _scheduleReconnect(roomId, callerToken);
      },
      onDone: () {
        final current = state.valueOrNull;
        if (current == null || current.room?.id != roomId) return;
        state = AsyncValue.data(current.copyWith(isStreamConnected: false));
        if (!current.isEnded) {
          _scheduleReconnect(roomId, callerToken);
        }
      },
    );
  }

  void _scheduleReconnect(int roomId, String callerToken) {
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(const Duration(seconds: 2), () {
      final current = state.valueOrNull;
      if (current != null &&
          current.hasRoom &&
          current.room!.id == roomId &&
          !current.isEnded) {
        _subscribeToRoom(roomId, callerToken);
      }
    });
  }

  RoomWorkspaceState _applySnapshot(
    RoomWorkspaceState current,
    RoomSnapshot snapshot,
  ) {
    Participant? updatedSelf = current.self;
    if (updatedSelf != null) {
      for (final p in snapshot.participants) {
        if (p.id == updatedSelf!.id) {
          updatedSelf = p;
          break;
        }
      }
    }
    return current.copyWith(
      room: snapshot.room,
      self: updatedSelf,
      participants: snapshot.participants,
      lastSyncedAt: snapshot.serverTime,
    );
  }
}

final roomWorkspaceProvider =
    AsyncNotifierProvider<RoomWorkspaceNotifier, RoomWorkspaceState>(
      RoomWorkspaceNotifier.new,
    );
