import 'package:flutter/material.dart';

import '../data/models.dart';
import '../data/repo.dart';
import '../data/session.dart';
import '../data/store.dart';
import '../l10n/app_localizations.dart';
import '../theme.dart';
import '../widgets/v2.dart';

/// Кабинет админа → Пользователи: 2 предупреждения, потом блокировка.
class UsersAdminScreen extends StatefulWidget {
  const UsersAdminScreen({super.key});

  @override
  State<UsersAdminScreen> createState() => _UsersAdminScreenState();
}

class _UsersAdminScreenState extends State<UsersAdminScreen> {
  String _query = '';

  static String _digits(String v) => v.replaceAll(RegExp(r'\D'), '');

  bool get _canEdit {
    final r = Session.adminRole;
    return r != null && r != AdminRole.viewer;
  }

  bool _isMe(String phone) =>
      _digits(Session.user.value?.phone ?? '') == _digits(phone);

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final q = _query.trim().toLowerCase();
    final qd = _digits(q).replaceFirst(RegExp(r'^0'), '');
    final users = Store.users.value
        .where(
          (u) =>
              q.isEmpty ||
              u.$1.toLowerCase().contains(q) ||
              (qd.isNotEmpty && _digits(u.$2).contains(qd)),
        )
        .toList();
    return Scaffold(
      appBar: AppBar(title: Text(l.users)),
      body: ValueListenableBuilder(
        valueListenable: Store.moderation,
        builder: (context, _, _) => RefreshIndicator(
          onRefresh: Repo.refresh,
          child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.tint,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.gavel_outlined, color: AppColors.primary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      l.moderationRules,
                      style: TextStyle(color: AppColors.inkSoft, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('usersSearch'),
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                labelText: l.searchUserHint,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
            const SizedBox(height: 12),
            for (final u in users) ...[
              _row(context, l, u.$1, u.$2),
              const SizedBox(height: 10),
            ],
          ],
        ),
        ),
      ),
    );
  }

  Widget _row(
    BuildContext context,
    AppLocalizations l,
    String name,
    String phone,
  ) {
    final m = Store.moderationOf(phone);
    final d = _digits(phone);
    final me = _isMe(phone);
    Widget action;
    if (!_canEdit || me) {
      action = const SizedBox.shrink();
    } else if (m.blocked) {
      action = TextButton(
        key: Key('unblock_$d'),
        onPressed: () => Repo.guard(() => Repo.unblockUser(phone)),
        child: Text(l.unblockUser),
      );
    } else if (m.warnings >= maxWarnings) {
      action = FilledButton(
        key: Key('block_$d'),
        style: FilledButton.styleFrom(
          backgroundColor: const Color(0xFFC62828),
          minimumSize: const Size(0, 40),
        ),
        onPressed: () => _block(context, name, phone),
        child: Text(l.blockUser),
      );
    } else {
      action = OutlinedButton(
        key: Key('warn_$d'),
        style: OutlinedButton.styleFrom(minimumSize: const Size(0, 40)),
        onPressed: () => _warn(context, name, phone),
        child: Text(l.warnUser),
      );
    }
    return SoftCard(
      padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
      child: Row(
        children: [
          LetterAvatar(name, size: 40, border: false),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: const TextStyle(fontWeight: FontWeight.w800)),
                Text(
                  phone,
                  style: TextStyle(color: AppColors.muted, fontSize: 12),
                ),
                const SizedBox(height: 4),
                if (m.blocked)
                  TagChip(
                    l.blockedLabel,
                    bg: const Color(0xFFC62828),
                    fg: Colors.white,
                    icon: Icons.block,
                  )
                else if (m.warnings > 0)
                  TagChip(
                    l.warningsCount(m.warnings),
                    bg: V2.amber,
                    fg: V2.amberInk,
                    icon: Icons.warning_amber,
                  ),
                const SizedBox(height: 6),
                action,
              ],
            ),
          ),
          if (_canEdit && !me && !m.blocked)
            PopupMenuButton<int>(
              key: Key('more_$d'),
              onSelected: (_) => _block(context, name, phone),
              itemBuilder: (_) => [
                PopupMenuItem(value: 0, child: Text(l.blockNow)),
              ],
            ),
        ],
      ),
    );
  }

  Future<void> _warn(BuildContext context, String name, String phone) async {
    final l = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final reason = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.warnTitle(name)),
        content: TextField(
          key: const Key('warnReason'),
          controller: reason,
          maxLines: 3,
          decoration: InputDecoration(labelText: l.warnReason),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l.cancel),
          ),
          FilledButton(
            key: const Key('warnYes'),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l.warnUser),
          ),
        ],
      ),
    );
    final text = reason.text.trim();
    reason.dispose();
    if (ok != true) return;
    final n = await Repo.guard(
      () => Repo.warnUser(phone, reason: text, isMe: _isMe(phone)),
    );
    if (n == null) return;
    messenger.showSnackBar(SnackBar(content: Text(l.warnedSnack(n))));
  }

  Future<void> _block(BuildContext context, String name, String phone) async {
    final l = AppLocalizations.of(context)!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.blockUser),
        content: Text(l.blockConfirm(name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l.cancel),
          ),
          FilledButton(
            key: const Key('blockYes'),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFC62828),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l.blockUser),
          ),
        ],
      ),
    );
    if (ok == true) await Repo.guard(() => Repo.blockUser(phone));
  }
}
