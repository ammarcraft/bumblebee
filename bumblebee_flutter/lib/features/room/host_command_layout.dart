// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme.dart';
import '../../providers/room_provider.dart';
import '../../widgets/glass_panel.dart';
import 'room_widgets.dart';

/// Desktop/Web Host Command workspace showing room controls, QR sharing,
/// live participant roster, real-time sync stream, and the spatial centerpiece.
class HostCommandLayout extends ConsumerWidget {
  const HostCommandLayout({super.key, required this.workspace});

  final RoomWorkspaceState workspace;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final room = workspace.room!;
    final notifier = ref.read(roomWorkspaceProvider.notifier);

    return Scaffold(
      body: StarfieldBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _buildTopCommandBar(context, notifier, room),
                if (workspace.inlineError != null) ...[
                  const SizedBox(height: 10),
                  GlassPanel(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    borderColor: BumbleBeeTheme.rose.withValues(alpha: 0.5),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.warning_amber_rounded,
                          color: BumbleBeeTheme.rose,
                          size: 18,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            workspace.inlineError!,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                        TextButton(
                          onPressed: notifier.clearError,
                          child: const Text('Dismiss'),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        flex: 7,
                        child: _buildSpatialPreviewStage(context, room),
                      ),
                      const SizedBox(width: 14),
                      SizedBox(
                        width: 340,
                        child: _buildRightRosterPanel(context, notifier),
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

  Widget _buildTopCommandBar(
    BuildContext context,
    RoomWorkspaceNotifier notifier,
    dynamic room,
  ) {
    final isWaiting = room.status == 'waiting';
    final isLive = room.status == 'live';
    final isEnded = room.status == 'ended';

    return GlassPanel(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      borderRadius: 18,
      child: Wrap(
        spacing: 12,
        runSpacing: 10,
        crossAxisAlignment: WrapCrossAlignment.center,
        alignment: WrapAlignment.spaceBetween,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: BumbleBeeTheme.amber.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.hub_rounded,
                  color: BumbleBeeTheme.amberBright,
                  size: 18,
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    room.title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Text(
                    'Host: ${workspace.self?.nickname ?? ''}  •  ${workspace.activeParticipants.length} active',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
              const SizedBox(width: 14),
              RoomStatusBadge(status: room.status),
              const SizedBox(width: 8),
              SyncPulseChip(connected: workspace.isStreamConnected),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              InkWell(
                onTap: () {
                  Clipboard.setData(ClipboardData(text: room.joinCode));
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Copied code ${room.joinCode}')),
                  );
                },
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: BumbleBeeTheme.amber.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: BumbleBeeTheme.amber.withValues(alpha: 0.45),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        room.joinCode,
                        style: GoogleFonts.jetBrainsMono(
                          fontWeight: FontWeight.w700,
                          color: BumbleBeeTheme.amberBright,
                          letterSpacing: 1.8,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Icon(
                        Icons.copy_rounded,
                        size: 14,
                        color: BumbleBeeTheme.amberBright,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: () => showQrInviteDialog(context, room),
                icon: const Icon(Icons.qr_code_2_rounded, size: 17),
                label: const Text('QR Invite'),
              ),
              if (workspace.isHost && !isEnded) ...[
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  onPressed: workspace.isMutating
                      ? null
                      : () => notifier.updateRoomStatus(
                          isWaiting ? 'live' : 'waiting',
                        ),
                  icon: Icon(
                    isLive ? Icons.pause_rounded : Icons.play_arrow_rounded,
                    size: 18,
                  ),
                  label: Text(isWaiting ? 'Go Live' : 'Pause to Waiting'),
                ),
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  onPressed: workspace.isMutating
                      ? null
                      : () async {
                          final confirmed = await showDialog<bool>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: const Text('End Room?'),
                              content: const Text(
                                'This marks the room as ended and disconnects live participants.',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.of(ctx).pop(false),
                                  child: const Text('Cancel'),
                                ),
                                FilledButton(
                                  onPressed: () => Navigator.of(ctx).pop(true),
                                  child: const Text('End Room'),
                                ),
                              ],
                            ),
                          );
                          if (confirmed == true) {
                            await notifier.endAndCleanupRoom();
                          }
                        },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: BumbleBeeTheme.rose,
                    side: BorderSide(
                      color: BumbleBeeTheme.rose.withValues(alpha: 0.45),
                    ),
                  ),
                  icon: const Icon(Icons.stop_circle_outlined, size: 17),
                  label: const Text('End Room'),
                ),
              ] else ...[
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  onPressed: notifier.leaveRoom,
                  icon: const Icon(Icons.logout_rounded, size: 16),
                  label: const Text('Leave'),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSpatialPreviewStage(BuildContext context, dynamic room) {
    final categoryEntries = BumbleBeeTheme.categoryColors.entries.toList();

    return GlassPanel(
      glowColor: BumbleBeeTheme.amber,
      child: Stack(
        children: [
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 150,
                  height: 150,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        BumbleBeeTheme.amber.withValues(alpha: 0.35),
                        BumbleBeeTheme.amber.withValues(alpha: 0.08),
                        Colors.transparent,
                      ],
                    ),
                    border: Border.all(
                      color: BumbleBeeTheme.amber.withValues(alpha: 0.45),
                      width: 1.5,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.auto_awesome_rounded,
                        size: 36,
                        color: BumbleBeeTheme.amberBright,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'SECOND BRAIN',
                        style: GoogleFonts.jetBrainsMono(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: BumbleBeeTheme.amberBright,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                Text(
                  room.status == 'ended'
                      ? 'Room Ended — Snapshot Preserved'
                      : 'Room Ready for Live Thoughts',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: Text(
                    'Share code ${room.joinCode} with phones to connect in real time. Orbital knowledge nodes, the n8n workflow engine, and BumbleBee Copilot unlock next.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      height: 1.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 22),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  alignment: WrapAlignment.center,
                  children: categoryEntries.map((entry) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: entry.value.withValues(alpha: 0.11),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: entry.value.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: entry.value,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 7),
                          Text(
                            entry.key,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: BumbleBeeTheme.textPrimary),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            child: Text(
              'HOST COMMAND VIEWPORT',
              style: GoogleFonts.jetBrainsMono(
                fontSize: 11,
                color: BumbleBeeTheme.textSecondary,
                letterSpacing: 1.1,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRightRosterPanel(
    BuildContext context,
    RoomWorkspaceNotifier notifier,
  ) {
    return GlassPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Connected Peers (${workspace.activeParticipants.length})',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              IconButton(
                onPressed: workspace.isMutating
                    ? null
                    : notifier.refreshSnapshot,
                tooltip: 'Refresh snapshot',
                icon: const Icon(Icons.refresh_rounded, size: 18),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (workspace.participants.isEmpty)
            Text(
              'No participants yet.',
              style: Theme.of(context).textTheme.bodySmall,
            )
          else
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
          const SizedBox(height: 20),
          Divider(color: Colors.white.withValues(alpha: 0.08)),
          const SizedBox(height: 12),
          Text(
            'Real-Time Room Stream',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 10),
          Expanded(
            child: SingleChildScrollView(
              child: RoomActivityFeed(
                events: workspace.recentEvents,
                maxItems: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
