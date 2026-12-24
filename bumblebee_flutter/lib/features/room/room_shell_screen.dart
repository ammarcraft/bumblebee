// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../providers/room_provider.dart';
import '../../widgets/glass_panel.dart';
import 'host_command_layout.dart';
import 'landing_screen.dart';
import 'mobile_capture_layout.dart';

/// Root workspace router watching [roomWorkspaceProvider] across loading,
/// empty (Landing), success (Host or Mobile layout), and error states.
class RoomShellScreen extends ConsumerWidget {
  const RoomShellScreen({super.key, this.initialJoinCode});

  final String? initialJoinCode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final workspaceAsync = ref.watch(roomWorkspaceProvider);

    return workspaceAsync.when(
      loading: () => const Scaffold(
        body: StarfieldBackground(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(color: BumbleBeeTheme.amber),
                SizedBox(height: 16),
                Text('Connecting to BumbleBee room...'),
              ],
            ),
          ),
        ),
      ),
      error: (error, _) => Scaffold(
        body: StarfieldBackground(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: GlassPanel(
                borderColor: BumbleBeeTheme.rose.withValues(alpha: 0.5),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.wifi_off_rounded,
                      color: BumbleBeeTheme.rose,
                      size: 36,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Room Sync Error',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      error.toString(),
                      style: Theme.of(context).textTheme.bodySmall,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 18),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        OutlinedButton(
                          onPressed: () => ref
                              .read(roomWorkspaceProvider.notifier)
                              .leaveRoom(),
                          child: const Text('Back to Landing'),
                        ),
                        const SizedBox(width: 10),
                        ElevatedButton(
                          onPressed: () => ref
                              .read(roomWorkspaceProvider.notifier)
                              .refreshSnapshot(),
                          child: const Text('Retry Sync'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
      data: (workspace) {
        if (!workspace.hasRoom) {
          return LandingScreen(initialJoinCode: initialJoinCode);
        }

        final isDesktop = MediaQuery.sizeOf(context).width >= 840;
        if (workspace.isHost && isDesktop) {
          return HostCommandLayout(workspace: workspace);
        }
        if (isDesktop && !workspace.isHost) {
          // Desktop players still get the clean mobile-style capture layout
          // centered or full Host-style view; let's render MobileCaptureLayout
          // cleanly constrained on wide screens or HostCommandLayout for hosts.
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 540),
              child: MobileCaptureLayout(workspace: workspace),
            ),
          );
        }
        return MobileCaptureLayout(workspace: workspace);
      },
    );
  }
}
