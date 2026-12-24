import 'package:bumblebee_client/bumblebee_client.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../core/theme.dart';
import '../../providers/room_provider.dart';
import '../../widgets/glass_panel.dart';

/// Displays the room lifecycle status (`waiting`, `live`, `ended`) with a
/// subtle glowing dot.
class RoomStatusBadge extends StatelessWidget {
  const RoomStatusBadge({super.key, required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final (Color color, String label) = switch (status) {
      'live' => (BumbleBeeTheme.emerald, 'LIVE'),
      'ended' => (BumbleBeeTheme.rose, 'ENDED'),
      _ => (BumbleBeeTheme.amber, 'WAITING'),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(color: color.withValues(alpha: 0.8), blurRadius: 8),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: GoogleFonts.jetBrainsMono(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: color,
              letterSpacing: 0.9,
            ),
          ),
        ],
      ),
    );
  }
}

/// Shows real-time Serverpod stream connection state.
class SyncPulseChip extends StatelessWidget {
  const SyncPulseChip({super.key, required this.connected});

  final bool connected;

  @override
  Widget build(BuildContext context) {
    final color = connected ? BumbleBeeTheme.cyan : BumbleBeeTheme.amber;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            connected ? Icons.bolt_rounded : Icons.sync_rounded,
            size: 13,
            color: color,
          ),
          const SizedBox(width: 5),
          Text(
            connected ? 'SYNC <1S' : 'CONNECTING',
            style: GoogleFonts.jetBrainsMono(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

/// Compact pill representing a participant in the room roster.
class ParticipantPill extends StatelessWidget {
  const ParticipantPill({
    super.key,
    required this.participant,
    required this.isSelf,
  });

  final Participant participant;
  final bool isSelf;

  @override
  Widget build(BuildContext context) {
    final isHost = participant.role == 'host';
    final accent = isHost ? BumbleBeeTheme.amber : BumbleBeeTheme.cyan;

    return Opacity(
      opacity: participant.isActive ? 1.0 : 0.45,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.04),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelf
                ? accent.withValues(alpha: 0.55)
                : BumbleBeeTheme.borderSubtle,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: participant.isActive
                    ? BumbleBeeTheme.emerald
                    : BumbleBeeTheme.textSecondary,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              participant.nickname,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            if (isSelf) ...[
              const SizedBox(width: 6),
              Text(
                '(you)',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
            if (isHost) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: BumbleBeeTheme.amber.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  'HOST',
                  style: GoogleFonts.jetBrainsMono(
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    color: BumbleBeeTheme.amberBright,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Live scrolling feed of room join, leave, and status transition events.
class RoomActivityFeed extends StatelessWidget {
  const RoomActivityFeed({
    super.key,
    required this.events,
    this.maxItems = 8,
  });

  final List<RoomActivityItem> events;
  final int maxItems;

  @override
  Widget build(BuildContext context) {
    if (events.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Text(
          'Waiting for live room activity...',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      );
    }

    final visible = events.take(maxItems).toList();
    return Column(
      children: visible.map((item) {
        final localTime = item.timestamp.toLocal();
        final hh = localTime.hour.toString().padLeft(2, '0');
        final mm = localTime.minute.toString().padLeft(2, '0');
        final ss = localTime.second.toString().padLeft(2, '0');
        final accent = switch (item.eventType) {
          'participant_joined' => BumbleBeeTheme.emerald,
          'participant_left' => BumbleBeeTheme.textSecondary,
          'room_ended' => BumbleBeeTheme.rose,
          _ => BumbleBeeTheme.amber,
        };

        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                margin: const EdgeInsets.only(top: 5),
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: accent,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  item.message,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: BumbleBeeTheme.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '$hh:$mm:$ss',
                style: GoogleFonts.jetBrainsMono(
                  fontSize: 10,
                  color: BumbleBeeTheme.textSecondary,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

/// Modal dialog showing the scannable QR code and copyable 6-character code.
Future<void> showQrInviteDialog(BuildContext context, Room room) {
  final baseUri = Uri.base;
  final inviteData = baseUri.hasScheme && baseUri.host.isNotEmpty
      ? baseUri.replace(queryParameters: {'code': room.joinCode}).toString()
      : room.joinCode;

  return showDialog<void>(
    context: context,
    builder: (dialogContext) {
      return Dialog(
        backgroundColor: Colors.transparent,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: GlassPanel(
            glowColor: BumbleBeeTheme.amber,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Join ${room.title}',
                  style: Theme.of(dialogContext).textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 6),
                Text(
                  'Scan from your phone or enter the 6-character room code.',
                  style: Theme.of(dialogContext).textTheme.bodySmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: QrImageView(
                    data: inviteData,
                    size: 180,
                    backgroundColor: Colors.white,
                  ),
                ),
                const SizedBox(height: 16),
                SelectableText(
                  room.joinCode,
                  style: GoogleFonts.jetBrainsMono(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: BumbleBeeTheme.amberBright,
                    letterSpacing: 4,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: room.joinCode));
                          ScaffoldMessenger.of(dialogContext).showSnackBar(
                            SnackBar(
                              content: Text('Copied code ${room.joinCode}'),
                            ),
                          );
                        },
                        icon: const Icon(Icons.copy_rounded, size: 16),
                        label: const Text('Copy Code'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => Navigator.of(dialogContext).pop(),
                        child: const Text('Done'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}
