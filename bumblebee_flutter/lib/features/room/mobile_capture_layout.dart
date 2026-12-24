// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme.dart';
import '../../providers/room_provider.dart';
import '../../widgets/glass_panel.dart';
import 'room_widgets.dart';

/// Mobile-first layout for peers joining from phones.
class MobileCaptureLayout extends ConsumerWidget {
  const MobileCaptureLayout({super.key, required this.workspace});

  final RoomWorkspaceState workspace;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final room = workspace.room!;
    final notifier = ref.read(roomWorkspaceProvider.notifier);

    return Scaffold(
      body: StarfieldBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                GlassPanel(
                  padding: const EdgeInsets.all(14),
                  borderRadius: 16,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              room.title,
                              style: Theme.of(context).textTheme.titleMedium,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          RoomStatusBadge(status: room.status),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Text(
                            'Code: ${room.joinCode}',
                            style: GoogleFonts.jetBrainsMono(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: BumbleBeeTheme.amberBright,
                            ),
                          ),
                          const SizedBox(width: 10),
                          SyncPulseChip(connected: workspace.isStreamConnected),
                          const Spacer(),
                          IconButton(
                            onPressed: notifier.refreshSnapshot,
                            icon: const Icon(Icons.refresh_rounded, size: 18),
                            tooltip: 'Sync room snapshot',
                          ),
                          TextButton(
                            onPressed: notifier.leaveRoom,
                            child: const Text('Leave'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                GlassPanel(
                  padding: const EdgeInsets.all(14),
                  borderRadius: 16,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'In Room (${workspace.activeParticipants.length})',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: workspace.participants.map((p) {
                          return ParticipantPill(
                            participant: p,
                            isSelf: p.id == workspace.self?.id,
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: GlassPanel(
                    padding: const EdgeInsets.all(14),
                    borderRadius: 16,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Live Room Pulse',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 10),
                        Expanded(
                          child: SingleChildScrollView(
                            child: RoomActivityFeed(
                              events: workspace.recentEvents,
                              maxItems: 15,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                GlassPanel(
                  padding: const EdgeInsets.all(14),
                  borderRadius: 16,
                  borderColor: BumbleBeeTheme.amber.withValues(alpha: 0.35),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: BumbleBeeTheme.amber.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.mic_rounded,
                          color: BumbleBeeTheme.amberBright,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              room.status == 'ended'
                                  ? 'Session Ended'
                                  : 'Quick-Capture Ready',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            Text(
                              room.status == 'ended'
                                  ? 'Host ended this room.'
                                  : 'Connected as ${workspace.self?.nickname}. Voice & note capture activates in Feature 2.',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
