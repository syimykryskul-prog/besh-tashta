import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../data/models.dart';
import '../l10n/app_localizations.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../data/session.dart';
import '../data/store.dart';
import 'admin_screen.dart';
import 'application_screen.dart';
import 'auth_screen.dart';
import 'help_screens.dart';
import 'partners_screen.dart';

class CabinetScreen extends StatefulWidget {
  const CabinetScreen({super.key});

  @override
  State<CabinetScreen> createState() => _CabinetScreenState();
}

class _CabinetScreenState extends State<CabinetScreen> {
  final Map<String, bool> _roles = {'don': true, 'vol': true, 'need': false};

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([
      Session.user,
      Store.donated,
      Store.spent,
      Store.admins,
    ]),
    builder: (context, _) => _build(context),
  );

  Widget _build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final user = Session.user.value;
    final donated = Store.donated.value;
    const projects = 4;
    final gender = user?.gender ?? Gender.male;
    final adminRole = Session.adminRole;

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
      backgroundColor: Colors.transparent,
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
                      UserAvatar(name: user?.name ?? '?', photo: user?.photo),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user?.name ?? l.browseAsGuest,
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
                                StatusChip(
                                  donorStatus(donated),
                                  gender: gender,
                                ),
                                StatusChip(
                                  volunteerStatus(projects),
                                  gender: gender,
                                ),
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
                  if (user != null && user.isCompany && user.inn.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          [
                            l.innLabel(user.inn),
                            if (user.contactPerson.isNotEmpty)
                              user.contactPerson,
                          ].join(' · '),
                          style: const TextStyle(color: AppColors.muted),
                        ),
                      ),
                    ),
                  if (user != null && user.about.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        user.about,
                        style: const TextStyle(height: 1.4),
                      ),
                    ),
                  ],
                  if (user != null)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const EditProfileScreen(),
                          ),
                        ),
                        icon: const Icon(Icons.edit_outlined, size: 18),
                        label: Text(l.editProfile),
                      ),
                    )
                  else
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const PhoneScreen(),
                          ),
                        ),
                        icon: const Icon(Icons.login, size: 18),
                        label: Text(l.signInPhone),
                      ),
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
            color: AppColors.tint,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  BeshTashtaBadge(Store.beshTashta, large: true),
                  const SizedBox(height: 4),
                  Text(
                    l.beshTashtaRule,
                    style: const TextStyle(color: AppColors.muted),
                  ),
                  const SizedBox(height: 10),
                  FilledButton.icon(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const PartnersScreen()),
                    ),
                    icon: const Icon(Icons.storefront_outlined),
                    label: Text(l.spendAtPartners),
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
                      StatusChip(Status.seitek, gender: gender),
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
          const SizedBox(height: 12),
          const SubscriptionCard(),
          const MyItemsCard(),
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
          // Виден только владельцу и тем, кому он дал доступ.
          if (adminRole != null) ...[
            const SizedBox(height: 20),
            Card(
              color: AppColors.ink,
              child: ListTile(
                onTap: () => Navigator.of(
                  context,
                ).push(MaterialPageRoute(builder: (_) => const AdminScreen())),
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
                  '${l.adminOnly} · ${adminRoleLabel(l, adminRole)}',
                  style: const TextStyle(color: Color(0xFFB8C4D3)),
                ),
                trailing: Badge(
                  label: Text('${MockData.reviewQueue.length}'),
                  child: const Icon(Icons.chevron_right, color: Colors.white),
                ),
              ),
            ),
          ],
          const SizedBox(height: 12),
          if (user != null)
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

String adminRoleLabel(AppLocalizations l, AdminRole r) => switch (r) {
  AdminRole.owner => l.roleOwner,
  AdminRole.editor => l.roleEditor,
  AdminRole.viewer => l.roleViewer,
};

/// Фото, имя, пол и «О себе».
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late final UserProfile _u = Session.user.value!;
  late final _name = TextEditingController(text: _u.name);
  late final _about = TextEditingController(text: _u.about);
  late Gender _gender = _u.gender;
  late var _photo = _u.photo;

  @override
  void dispose() {
    _name.dispose();
    _about.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    InputDecoration deco(String label) => InputDecoration(
      labelText: label,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
    );
    return Scaffold(
      appBar: AppBar(title: Text(l.editProfile)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        children: [
          Center(
            child: PhotoPicker(
              name: _name.text,
              photo: _photo,
              onPicked: (b) => setState(() => _photo = b),
            ),
          ),
          const SizedBox(height: 16),
          TextField(controller: _name, decoration: deco(l.fullName)),
          const SizedBox(height: 12),
          GenderPicker(
            value: _gender,
            onChanged: (g) => setState(() => _gender = g),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _about,
            minLines: 3,
            maxLines: 6,
            decoration: deco(l.aboutMe).copyWith(hintText: l.aboutHint),
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: () {
              Session.user.value = _u.copyWith(
                name: _name.text.trim().isEmpty ? _u.name : _name.text.trim(),
                about: _about.text.trim(),
                photo: _photo,
                gender: _gender,
              );
              Navigator.pop(context);
            },
            child: Text(l.save),
          ),
        ],
      ),
    );
  }
}
