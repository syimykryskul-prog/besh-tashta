import 'package:flutter/material.dart';

import '../data/models.dart';
import '../data/repo.dart';
import '../data/store.dart';
import '../l10n/app_localizations.dart';
import '../theme.dart';
import '../widgets/v2.dart';

/// Уведомления: слова благодарности от ИИ, новые сборы, новости.
/// В настоящем приложении они же приходят push-уведомлениями.
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  @override
  void initState() {
    super.initState();
    // Открыли — значит прочитали.
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => Repo.markNotificationsRead(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final ml = MaterialLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          l.notifications,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: ValueListenableBuilder(
        valueListenable: Store.notifications,
        builder: (context, list, _) => list.isEmpty
            ? Center(child: Text(l.noNotifications))
            : ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                itemCount: list.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, i) {
                  final n = list[i];
                  final (icon, color) = switch (n.kind) {
                    NotificationKind.thanks => (
                      Icons.auto_awesome,
                      AppColors.primary,
                    ),
                    NotificationKind.fundraiser => (
                      Icons.volunteer_activism,
                      AppColors.urgent,
                    ),
                    NotificationKind.news => (
                      Icons.campaign_outlined,
                      AppColors.success,
                    ),
                    NotificationKind.application => (
                      Icons.assignment_turned_in_outlined,
                      AppColors.primary,
                    ),
                    NotificationKind.auction => (Icons.gavel, V2.limeInk),
                  };
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CircleAvatar(
                            backgroundColor: color.withValues(alpha: 0.12),
                            foregroundColor: color,
                            child: Icon(icon, size: 20),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (n.kind == NotificationKind.thanks)
                                  Text(
                                    l.aiThanks,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                Text(
                                  n.titleFor(lang),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  n.textFor(lang),
                                  style: const TextStyle(height: 1.35),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${ml.formatMediumDate(n.time)}, '
                                  '${ml.formatTimeOfDay(TimeOfDay.fromDateTime(n.time), alwaysUse24HourFormat: true)}',
                                  style: TextStyle(
                                    color: AppColors.muted,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
