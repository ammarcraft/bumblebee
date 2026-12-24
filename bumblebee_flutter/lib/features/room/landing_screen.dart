// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme.dart';
import '../../providers/room_provider.dart';
import '../../widgets/glass_panel.dart';

/// Entry screen allowing a host to create a shared room or a student/peer to
/// join anonymously with a 6-character code or QR invite link.
class LandingScreen extends ConsumerStatefulWidget {
  const LandingScreen({super.key, this.initialJoinCode});

  final String? initialJoinCode;

  @override
  ConsumerState<LandingScreen> createState() => _LandingScreenState();
}

class _LandingScreenState extends ConsumerState<LandingScreen> {
  final _roomTitleController = TextEditingController();
  final _hostNicknameController = TextEditingController();
  final _joinCodeController = TextEditingController();
  final _playerNicknameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final prefilled = widget.initialJoinCode?.trim().toUpperCase();
    if (prefilled != null && prefilled.isNotEmpty) {
      _joinCodeController.text = prefilled;
    }
  }

  @override
  void dispose() {
    _roomTitleController.dispose();
    _hostNicknameController.dispose();
    _joinCodeController.dispose();
    _playerNicknameController.dispose();
    super.dispose();
  }

  String _extractJoinCode(String rawInput) {
    final trimmed = rawInput.trim();
    final uri = Uri.tryParse(trimmed);
    if (uri != null && uri.queryParameters['code'] != null) {
      return uri.queryParameters['code']!.trim().toUpperCase();
    }
    return trimmed.toUpperCase();
  }

  Future<void> _handleCreateRoom() async {
    await ref
        .read(roomWorkspaceProvider.notifier)
        .createRoom(
          title: _roomTitleController.text,
          hostNickname: _hostNicknameController.text,
        );
  }

  Future<void> _handleJoinRoom() async {
    final extractedCode = _extractJoinCode(_joinCodeController.text);
    _joinCodeController.text = extractedCode;
    await ref
        .read(roomWorkspaceProvider.notifier)
        .joinRoom(
          joinCode: extractedCode,
          nickname: _playerNicknameController.text,
        );
  }

  @override
  Widget build(BuildContext context) {
    final workspaceAsync = ref.watch(roomWorkspaceProvider);
    final isLoading = workspaceAsync.isLoading;
    final inlineError = workspaceAsync.valueOrNull?.inlineError;
    final isWide = MediaQuery.sizeOf(context).width >= 860;

    return Scaffold(
      body: StarfieldBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 960),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildHeroHeader(context),
                    const SizedBox(height: 24),
                    if (inlineError != null && inlineError.isNotEmpty) ...[
                      _ErrorBanner(
                        message: inlineError,
                        onDismiss: () => ref
                            .read(roomWorkspaceProvider.notifier)
                            .clearError(),
                      ),
                      const SizedBox(height: 18),
                    ],
                    if (isWide)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: _buildCreateCard(context, isLoading)),
                          const SizedBox(width: 20),
                          Expanded(child: _buildJoinCard(context, isLoading)),
                        ],
                      )
                    else ...[
                      _buildJoinCard(context, isLoading),
                      const SizedBox(height: 16),
                      _buildCreateCard(context, isLoading),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeroHeader(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            color: BumbleBeeTheme.amber.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: BumbleBeeTheme.amber.withValues(alpha: 0.45),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.hub_rounded,
                size: 16,
                color: BumbleBeeTheme.amberBright,
              ),
              const SizedBox(width: 8),
              Text(
                'BUMBLEBEE // HERE, TOGETHER',
                style: GoogleFonts.jetBrainsMono(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: BumbleBeeTheme.amberBright,
                  letterSpacing: 1.1,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Text(
          'Shared Spatial Second Brain',
          style: Theme.of(context).textTheme.displaySmall,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Text(
            'Spin up a live study or hackathon room in seconds. Hosts command the spatial brain; teammates join from any phone with a 6-character code or QR.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: BumbleBeeTheme.textSecondary,
              height: 1.45,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }

  Widget _buildCreateCard(BuildContext context, bool isLoading) {
    return GlassPanel(
      glowColor: BumbleBeeTheme.amber,
      borderColor: BumbleBeeTheme.amber.withValues(alpha: 0.3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: BumbleBeeTheme.amber.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.rocket_launch_rounded,
                  color: BumbleBeeTheme.amberBright,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Create Room',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    Text(
                      'Open the Host Command Space',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _roomTitleController,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'Session Title',
              hintText: 'e.g. Distributed Systems Sprint',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _hostNicknameController,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => isLoading ? null : _handleCreateRoom(),
            decoration: const InputDecoration(
              labelText: 'Host Nickname',
              hintText: 'e.g. Ammar',
            ),
          ),
          const SizedBox(height: 18),
          ElevatedButton.icon(
            onPressed: isLoading ? null : _handleCreateRoom,
            icon: isLoading
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: BumbleBeeTheme.obsidian,
                    ),
                  )
                : const Icon(Icons.add_circle_outline_rounded, size: 18),
            label: Text(isLoading ? 'Creating Room...' : 'Launch Room'),
          ),
        ],
      ),
    );
  }

  Widget _buildJoinCard(BuildContext context, bool isLoading) {
    return GlassPanel(
      glowColor: BumbleBeeTheme.cyan,
      borderColor: BumbleBeeTheme.cyan.withValues(alpha: 0.28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: BumbleBeeTheme.cyan.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.qr_code_2_rounded,
                  color: BumbleBeeTheme.cyan,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Join with Code or QR',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    Text(
                      'No account needed — enter a nickname',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _joinCodeController,
            textCapitalization: TextCapitalization.characters,
            textInputAction: TextInputAction.next,
            style: GoogleFonts.jetBrainsMono(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              letterSpacing: 2.2,
            ),
            decoration: const InputDecoration(
              labelText: 'Room Code or QR Invite Link',
              hintText: '6-char code (e.g. BEE42X)',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _playerNicknameController,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => isLoading ? null : _handleJoinRoom(),
            decoration: const InputDecoration(
              labelText: 'Your Nickname',
              hintText: 'e.g. Maya',
            ),
          ),
          const SizedBox(height: 18),
          OutlinedButton.icon(
            onPressed: isLoading ? null : _handleJoinRoom,
            style: OutlinedButton.styleFrom(
              foregroundColor: BumbleBeeTheme.cyan,
              side: BorderSide(
                color: BumbleBeeTheme.cyan.withValues(alpha: 0.6),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              textStyle: GoogleFonts.outfit(
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
            icon: const Icon(Icons.login_rounded, size: 18),
            label: Text(isLoading ? 'Syncing Snapshot...' : 'Join Shared Room'),
          ),
        ],
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message, required this.onDismiss});

  final String message;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    return GlassPanel(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      borderColor: BumbleBeeTheme.rose.withValues(alpha: 0.55),
      glowColor: BumbleBeeTheme.rose,
      child: Row(
        children: [
          const Icon(
            Icons.error_outline_rounded,
            color: BumbleBeeTheme.rose,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: BumbleBeeTheme.textPrimary,
              ),
            ),
          ),
          IconButton(
            onPressed: onDismiss,
            icon: const Icon(Icons.close_rounded, size: 18),
            color: BumbleBeeTheme.textSecondary,
          ),
        ],
      ),
    );
  }
}
