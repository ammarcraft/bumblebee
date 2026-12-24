import 'dart:async';

import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Given RoomEndpoint', (sessionBuilder, endpoints) {
    test(
      'createRoom creates waiting room with 6-char joinCode and host',
      () async {
        final session = await endpoints.room.createRoom(
          sessionBuilder,
          'Hackathon Brainstorm',
          'Alex',
        );

        expect(session.room.id, isNotNull);
        expect(session.room.joinCode.length, 6);
        expect(session.room.joinCode, session.room.joinCode.toUpperCase());
        expect(session.room.title, 'Hackathon Brainstorm');
        expect(session.room.status, 'waiting');
        expect(session.participant.nickname, 'Alex');
        expect(session.participant.role, 'host');
        expect(session.participant.isActive, isTrue);
        expect(session.participant.sessionToken, isNull);
        expect(session.callerToken, isNotEmpty);
        expect(session.snapshot.participants.length, 1);
      },
    );

    test(
      'joinRoom allows anonymous player join and rejects duplicate nickname',
      () async {
        final hostSession = await endpoints.room.createRoom(
          sessionBuilder,
          'Algorithms Prep',
          'Sam',
        );

        final playerSession = await endpoints.room.joinRoom(
          sessionBuilder,
          hostSession.room.joinCode.toLowerCase(),
          'Maya',
        );

        expect(playerSession.participant.role, 'player');
        expect(playerSession.snapshot.participants.length, 2);

        await expectLater(
          endpoints.room.joinRoom(
            sessionBuilder,
            hostSession.room.joinCode,
            'maya',
          ),
          throwsA(anything),
        );
      },
    );

    test(
      'updateRoomStatus enforces host authorization and transitions state',
      () async {
        final hostSession = await endpoints.room.createRoom(
          sessionBuilder,
          'Systems Design',
          'Jordan',
        );
        final playerSession = await endpoints.room.joinRoom(
          sessionBuilder,
          hostSession.room.joinCode,
          'Taylor',
        );

        await expectLater(
          endpoints.room.updateRoomStatus(
            sessionBuilder,
            hostSession.room.id!,
            'live',
            playerSession.callerToken,
          ),
          throwsA(anything),
        );

        final liveRoom = await endpoints.room.updateRoomStatus(
          sessionBuilder,
          hostSession.room.id!,
          'live',
          hostSession.callerToken,
        );
        expect(liveRoom.status, 'live');
      },
    );

    test(
      'endAndCleanupRoom marks room ended and deactivates participants',
      () async {
        final hostSession = await endpoints.room.createRoom(
          sessionBuilder,
          'Demo Prep',
          'Lee',
        );
        await endpoints.room.joinRoom(
          sessionBuilder,
          hostSession.room.joinCode,
          'Priya',
        );

        final ended = await endpoints.room.endAndCleanupRoom(
          sessionBuilder,
          hostSession.room.id!,
          hostSession.callerToken,
        );

        expect(ended.status, 'ended');
        expect(ended.endedAt, isNotNull);

        final snapshot = await endpoints.room.getRoomSnapshot(
          sessionBuilder,
          hostSession.room.id!,
          hostSession.callerToken,
        );
        expect(snapshot.participants.every((p) => !p.isActive), isTrue);

        await expectLater(
          endpoints.room.joinRoom(
            sessionBuilder,
            hostSession.room.joinCode,
            'LateUser',
          ),
          throwsA(anything),
        );
      },
    );

    test(
      'watchRoomEvents emits initial snapshot and live join events',
      () async {
        final hostSession = await endpoints.room.createRoom(
          sessionBuilder,
          'Live Sync Room',
          'HostOne',
        );

        final stream = endpoints.room.watchRoomEvents(
          sessionBuilder,
          hostSession.room.id!,
          hostSession.callerToken,
        );

        final events = <String>[];
        final gotInitialSync = Completer<void>();
        final gotJoinEvent = Completer<void>();
        final sub = stream.listen((event) {
          events.add(event.eventType);
          if (event.eventType == 'sync_snapshot' &&
              !gotInitialSync.isCompleted) {
            gotInitialSync.complete();
          }
          if (event.eventType == 'participant_joined' &&
              !gotJoinEvent.isCompleted) {
            gotJoinEvent.complete();
          }
        });

        await gotInitialSync.future.timeout(const Duration(seconds: 5));

        await endpoints.room.joinRoom(
          sessionBuilder,
          hostSession.room.joinCode,
          'PeerTwo',
        );

        await gotJoinEvent.future.timeout(const Duration(seconds: 5));
        await sub.cancel();

        expect(events.first, 'sync_snapshot');
        expect(events, contains('participant_joined'));
      },
    );
  });
}
