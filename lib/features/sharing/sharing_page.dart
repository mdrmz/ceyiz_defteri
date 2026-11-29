import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/shopping/link_opener.dart';
import '../../core/theme/ceyiz_palette.dart';
import '../../core/utils/invite_code.dart';
import '../../core/widgets/ceyiz_components.dart';
import '../../core/widgets/ornaments.dart';
import '../../core/widgets/sandik_header.dart';
import '../../data/models/app_user.dart';
import '../../data/models/space_sharing.dart';
import '../../data/repository/providers.dart';
import '../../l10n/app_localizations.dart';
import 'join_dialog.dart';
import 'sharing_messages.dart';

class SharingPage extends ConsumerStatefulWidget {
  const SharingPage({super.key});

  @override
  ConsumerState<SharingPage> createState() => _SharingPageState();
}

class _SharingPageState extends ConsumerState<SharingPage> {
  /// The invite made on this screen, shown until the space changes.
  Invite? _invite;
  bool _busy = false;

  /// Runs [action] with the buttons disabled and shows any failure.
  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);
    try {
      await action();
    } on SharingException catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text(sharingErrorMessage(l10n, e.error))),
      );
    } on Object catch (e) {
      debugPrint('sharing: $e');
      messenger.showSnackBar(SnackBar(content: Text(l10n.sharingErrorGeneric)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _signIn() =>
      _run(() => ref.read(authRepositoryProvider).signInWithGoogle());

  Future<void> _signOut() => _run(() async {
    await ref.read(authRepositoryProvider).signOut();
    if (mounted) setState(() => _invite = null);
  });

  Future<void> _createInvite() => _run(() async {
    final spaceId = await ref.read(currentSpaceIdProvider.future);
    final invite = await ref
        .read(sharingRepositoryProvider)
        .createInvite(spaceId);
    if (mounted) setState(() => _invite = invite);
  });

  Future<void> _join() async {
    final code = await showJoinDialog(context);
    if (code == null || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);
    await _run(() async {
      await ref.read(sharingRepositoryProvider).joinWithCode(code);
      if (mounted) setState(() => _invite = null);
      messenger.showSnackBar(SnackBar(content: Text(l10n.sharingJoined)));
    });
  }

  Future<void> _leave(String spaceId) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.sharingLeaveTitle),
        content: Text(l10n.sharingLeaveMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.actionCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.sharingLeaveAction),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await _run(() async {
      await ref.read(sharingRepositoryProvider).leaveSpace(spaceId);
      messenger.showSnackBar(SnackBar(content: Text(l10n.sharingLeft)));
    });
  }

  Future<void> _copy(Invite invite) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(
      ClipboardData(text: InviteCode.format(invite.code)),
    );
    messenger.showSnackBar(SnackBar(content: Text(l10n.sharingCopied)));
  }

  Future<void> _sendWhatsApp(Invite invite) async {
    final l10n = AppLocalizations.of(context);
    final text = l10n.sharingInviteMessage(InviteCode.format(invite.code));
    await ref.read(linkOpenerProvider)(Uri.https('wa.me', '/', {'text': text}));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final available = ref.watch(sharingRepositoryProvider).isAvailable;
    final user = ref.watch(currentUserProvider).value;
    final sharing = ref.watch(spaceSharingProvider).value;

    // A code made for another space is no longer useful.
    final invite = _invite?.spaceId == sharing?.spaceId ? _invite : null;
    final partners = [
      for (final m in sharing?.members ?? const <SpaceMember>[])
        if (m.userId != user?.id) m,
    ];
    final isShared = (sharing?.isShared ?? false) && partners.isNotEmpty;

    final List<Widget> body;
    if (!available) {
      body = [
        _Intro(title: l10n.sharingEmptyTitle, message: l10n.sharingEmpty),
        const _Features(),
      ];
    } else if (user == null) {
      body = [
        _Intro(
          title: l10n.sharingSignInTitle,
          message: l10n.sharingSignInMessage,
        ),
        _Actions(
          children: [
            FilledButton.icon(
              onPressed: _busy ? null : _signIn,
              icon: const Icon(Icons.account_circle_outlined),
              label: Text(l10n.sharingSignIn),
            ),
          ],
        ),
        const _Features(),
      ];
    } else {
      body = [
        _Intro(
          title: isShared ? l10n.sharingSharedTitle : l10n.sharingSoloTitle,
          message: isShared
              ? l10n.sharingSharedMessage
              : l10n.sharingSoloMessage,
        ),
        if (invite != null)
          _InviteCard(
            invite: invite,
            onCopy: () => _copy(invite),
            onSend: () => _sendWhatsApp(invite),
          ),
        _Actions(
          children: [
            FilledButton.icon(
              onPressed: _busy ? null : _createInvite,
              icon: const Icon(Icons.key_rounded),
              label: Text(
                invite == null
                    ? l10n.sharingCreateInvite
                    : l10n.sharingNewInvite,
              ),
            ),
            if (!isShared)
              OutlinedButton.icon(
                onPressed: _busy ? null : _join,
                icon: const Icon(Icons.login_rounded),
                label: Text(l10n.sharingJoin),
              ),
          ],
        ),
        if (sharing != null && sharing.members.isNotEmpty)
          _Members(sharing: sharing, me: user),
        _Account(
          user: user,
          canLeave:
              sharing != null && sharing.isShared && sharing.ownerId != user.id,
          enabled: !_busy,
          onSignOut: _signOut,
          onLeave: sharing == null ? null : () => _leave(sharing.spaceId),
        ),
      ];
    }

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: SandikHeader(
              title: l10n.sharingHeaderTitle,
              titleAccent: l10n.sharingHeaderAccent,
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(0, 8, 0, 32),
            sliver: SliverList.list(
              children: [
                _Together(
                  partnerName: partners.isEmpty
                      ? null
                      : _firstName(partners.first.displayName),
                  joined: isShared,
                ),
                const SizedBox(height: 18),
                ...body,
              ],
            ),
          ),
        ],
      ),
    );
  }
}

String? _firstName(String? name) {
  final trimmed = name?.trim() ?? '';
  return trimmed.isEmpty ? null : trimmed.split(RegExp(r'\s+')).first;
}

class _Intro extends StatelessWidget {
  const _Intro({required this.title, required this.message});

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = CeyizPalette.of(context);
    return Column(
      children: [
        Text(
          title,
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineSmall?.copyWith(color: p.accent),
        ),
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: Text(
            message,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge?.copyWith(color: p.inkSoft),
          ),
        ),
      ],
    );
  }
}

class _Actions extends StatelessWidget {
  const _Actions({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 18, 32, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, child) in children.indexed) ...[
            if (i > 0) const SizedBox(height: 10),
            child,
          ],
        ],
      ),
    );
  }
}

class _Features extends StatelessWidget {
  const _Features();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(title: l10n.sharingFeaturesTitle),
        StitchedCard(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Column(
            children: [
              _Line(icon: Icons.key_rounded, text: l10n.sharingFeatureInvite),
              _Line(icon: Icons.sync_rounded, text: l10n.sharingFeatureSync),
              _Line(
                icon: Icons.visibility_outlined,
                text: l10n.sharingFeatureSeen,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The invite code in large letters, with ways to pass it on.
class _InviteCard extends StatelessWidget {
  const _InviteCard({
    required this.invite,
    required this.onCopy,
    required this.onSend,
  });

  final Invite invite;
  final VoidCallback onCopy;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final p = CeyizPalette.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(title: l10n.sharingInviteTitle, icon: Icons.key_rounded),
        StitchedCard(
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 14),
          child: Column(
            children: [
              SelectableText(
                InviteCode.format(invite.code),
                key: const Key('inviteCode'),
                textAlign: TextAlign.center,
                style: theme.textTheme.displaySmall?.copyWith(
                  color: p.accent,
                  letterSpacing: 6,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                l10n.sharingInviteExpires(invite.expiresAt),
                style: theme.textTheme.labelMedium?.copyWith(color: p.inkSoft),
              ),
              const SizedBox(height: 12),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  StitchChip(
                    label: l10n.sharingCopy,
                    icon: Icons.copy_rounded,
                    selected: false,
                    onTap: onCopy,
                  ),
                  StitchChip(
                    label: l10n.sharingSendWhatsApp,
                    icon: Icons.send_rounded,
                    selected: true,
                    onTap: onSend,
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Members extends StatelessWidget {
  const _Members({required this.sharing, required this.me});

  final SpaceSharing sharing;
  final AppUser me;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final p = CeyizPalette.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(
          title: l10n.sharingMembersTitle,
          trailing: '${sharing.members.length}',
        ),
        StitchedCard(
          padding: const EdgeInsets.fromLTRB(14, 6, 14, 6),
          child: Column(
            children: [
              for (final m in sharing.members)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      IconMedallion(
                        icon: m.isOwner
                            ? Icons.inventory_2_outlined
                            : Icons.favorite_border_rounded,
                        size: 40,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _memberName(l10n, m),
                              style: theme.textTheme.titleSmall?.copyWith(
                                color: p.ink,
                              ),
                            ),
                            Text(
                              m.isOwner
                                  ? l10n.sharingOwner
                                  : l10n.sharingMember,
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: p.inkSoft,
                              ),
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
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
          child: Row(
            children: [
              Icon(Icons.photo_outlined, size: 16, color: p.brass),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.sharingSyncNote,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: p.inkSoft,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _memberName(AppLocalizations l10n, SpaceMember m) {
    final name = m.displayName?.trim().isNotEmpty ?? false
        ? m.displayName!.trim()
        : l10n.sharingUnknownName;
    return m.userId == me.id ? l10n.sharingYouSuffix(name) : name;
  }
}

class _Account extends StatelessWidget {
  const _Account({
    required this.user,
    required this.canLeave,
    required this.enabled,
    required this.onSignOut,
    required this.onLeave,
  });

  final AppUser user;
  final bool canLeave;
  final bool enabled;
  final VoidCallback onSignOut;
  final VoidCallback? onLeave;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final p = CeyizPalette.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(title: l10n.sharingAccountTitle),
        StitchedCard(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.sharingSignedInAs(user.email ?? user.displayName ?? ''),
                style: theme.textTheme.bodyMedium?.copyWith(color: p.ink),
              ),
              const SizedBox(height: 4),
              Text(
                l10n.sharingSignOutNote,
                style: theme.textTheme.labelMedium?.copyWith(color: p.inkSoft),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton(
                    onPressed: enabled ? onSignOut : null,
                    child: Text(l10n.sharingSignOut),
                  ),
                  if (canLeave)
                    TextButton(
                      onPressed: enabled ? onLeave : null,
                      style: TextButton.styleFrom(foregroundColor: p.danger),
                      child: Text(l10n.sharingLeave),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Two medallions joined by a stitched thread with a heart in the middle.
/// The thread is dashed until someone has joined.
class _Together extends StatelessWidget {
  const _Together({required this.partnerName, required this.joined});

  final String? partnerName;
  final bool joined;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = CeyizPalette.of(context);
    final theme = Theme.of(context);

    Widget person(String label, IconData icon) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconMedallion(icon: icon, size: 76),
        const SizedBox(height: 8),
        Text(
          label,
          style: theme.textTheme.labelLarge?.copyWith(color: p.inkSoft),
        ),
      ],
    );

    return SizedBox(
      height: 120,
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          Positioned(
            top: 38,
            left: 100,
            right: 100,
            child: CustomPaint(
              size: const Size.fromHeight(2),
              painter: _ThreadPainter(p.brass, solid: joined),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              person(l10n.sharingYou, Icons.face_3_outlined),
              const SizedBox(width: 28),
              Padding(
                padding: const EdgeInsets.only(top: 22),
                child: Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: p.brass,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: p.brass.withValues(alpha: .45),
                        blurRadius: 12,
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.favorite_rounded,
                    size: 18,
                    color: CeyizPalette.light.headerTop,
                  ),
                ),
              ),
              const SizedBox(width: 28),
              person(partnerName ?? l10n.sharingPartner, Icons.face_6_outlined),
            ],
          ),
        ],
      ),
    );
  }
}

class _ThreadPainter extends CustomPainter {
  const _ThreadPainter(this.color, {required this.solid});

  final Color color;
  final bool solid;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 1)
      ..lineTo(size.width, 1);
    final paint = Paint()
      ..color = color
      ..strokeWidth = solid ? 2.2 : 1.8
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    if (solid) {
      canvas.drawPath(path, paint);
    } else {
      drawStitches(canvas, path, paint);
    }
  }

  @override
  bool shouldRepaint(_ThreadPainter old) =>
      old.color != color || old.solid != solid;
}

class _Line extends StatelessWidget {
  const _Line({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final p = CeyizPalette.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: p.brass, size: 22),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: p.ink),
            ),
          ),
        ],
      ),
    );
  }
}
