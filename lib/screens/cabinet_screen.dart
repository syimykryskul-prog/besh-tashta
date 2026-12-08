import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../data/models.dart';
import '../l10n/app_localizations.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../data/session.dart';
import 'admin_screen.dart';
import 'application_screen.dart';
import 'auth_screen.dart';

class CabinetScreen extends StatefulWidget {
  const CabinetScreen({super.key});

  @override
  State<CabinetScreen> createState() => _CabinetScreenState();
}

class _CabinetScreenState extends State<CabinetScreen> {
  final Map<String, bool> _roles = {'don': true, 'vol': true, 'need': false};

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    const donated = 3500;
    const projects = 4;

    Widget stat(String v, String label) => Expanded(
      child: Column(
        children: [
          Text(
            v,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: AppColors.primary,
            ),
          ),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12, color: AppColors.muted),
          ),
        ],
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l.navCabinet,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    children: [
                      const CircleAvatar(
                        radius: 28,
                        backgroundColor: AppColors.tint,
                        foregroundColor: AppColors.primary,
                        child: Icon(Icons.person),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              Session.user.value?.name ?? 'Сыймык Р.',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Wrap(
                              spacing: 6,
                              runSpacing: 4,
                              children: [
                                StatusChip(donorStatus(donated)),
                                StatusChip(volunteerStatus(projects)),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${l.donorAndVolunteer} · ${l.sinceDate}',
                              style: const TextStyle(
                                color: AppColors.muted,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 28),
                  Row(
                    children: [
                      stat(fmt(donated), l.somDonated),
                      stat('$projects', l.projectsAsVolunteer),
                      stat('27', l.placeInRating),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        '${l.untilStatus} ',
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                      const StatusChip(Status.seitek),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(l.donorLeft(fmt(50000 - donated))),
                  const SizedBox(height: 4),
                  LinearProgressIndicator(
                    value: donated / 50000,
                    minHeight: 6,
                    backgroundColor: AppColors.line,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  const SizedBox(height: 10),
                  Text(l.volunteerLeft(10 - projects)),
                  const SizedBox(height: 4),
                  LinearProgressIndicator(
                    value: projects / 10,
                    minHeight: 6,
                    backgroundColor: AppColors.line,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ],
              ),
            ),
          ),
          SectionHeader(l.myRoles),
          Card(
            child: Column(
              children: [
                _role('don', l.roleDonor, l.roleDonorHint),
                _role('vol', l.roleVolunteer, l.roleVolunteerHint),
                _role('need', l.roleNeedy, l.roleNeedyHint),
              ],
            ),
          ),
          SectionHeader(l.myDonations),
          Card(
            child: Column(
              children: [
                for (final d in MockData.myDonations)
                  ListTile(
                    title: Text(
                      '${d.target} · ${d.method}',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Align(
                      alignment: Alignment.centerLeft,
                      child: d.state == DonationState.counted
                          ? Pill(
                              l.stateCounted,
                              bg: AppColors.successBg,
                              fg: AppColors.success,
                            )
                          : Pill(
                              l.statePending,
                              bg: AppColors.urgentBg,
                              fg: AppColors.urgent,
                            ),
                    ),
                    trailing: Text(
                      l.som(fmt(d.amount)),
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
              ],
            ),
          ),
          const SectionHeader('Язык / Тил'),
          const LanguageSwitch(),
          const SizedBox(height: 20),
          ValueListenableBuilder(
            valueListenable: Session.application,
            builder: (context, app, _) => OutlinedButton.icon(
              onPressed: () => openApplication(context),
              icon: const Icon(Icons.volunteer_activism_outlined),
              label: Text(app == null ? l.applyForHelp : l.myApplication),
            ),
          ),
          const SizedBox(height: 20),
          // В настоящем приложении виден только администраторам.
          Card(
            color: AppColors.ink,
            child: ListTile(
              onTap: () => Navigator.of(context)
                  .push(MaterialPageRoute(builder: (_) => const AdminScreen())),
              leading: const Icon(
                Icons.admin_panel_settings,
                color: Colors.white,
              ),
              title: Text(
                l.adminCabinet,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
              ),
              subtitle: Text(
                l.adminOnly,
                style: const TextStyle(color: Color(0xFFB8C4D3)),
              ),
              trailing: Badge(
                label: Text('${MockData.reviewQueue.length}'),
                child: const Icon(Icons.chevron_right, color: Colors.white),
              ),
            ),
          ),
          const SizedBox(height: 12),
          TextButton.icon(
            onPressed: Session.reset,
            icon: const Icon(Icons.logout),
            label: Text(l.logout),
          ),
          Center(
            child: Text(
              l.prototypeNote,
              style: const TextStyle(color: AppColors.muted, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _role(String key, String label, String hint) => SwitchListTile(
    value: _roles[key]!,
    onChanged: (v) => setState(() => _roles[key] = v),
    title: Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
    subtitle: Text(hint),
  );
}
