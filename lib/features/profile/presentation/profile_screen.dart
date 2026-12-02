import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_settings.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/app_button.dart';
import '../../auth/application/auth_controller.dart';

/// Wireframes S25 — Profile & settings.
///
/// Demo scope: role switcher (reshapes the bottom nav), theme mode (applies
/// for real via app.dart), language (cosmetic until ARB files land, sprint 1),
/// links to favorites/saved searches, notifications, admin console, sign out.
/// Full account screens (biometric lock, plan, verification, delete account —
/// S27) arrive in sprint 5–6.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    final themeMode = ref.watch(themeModeProvider);
    final locale = ref.watch(localeProvider);
    final roleLabel = switch (auth.role) {
      UserRole.buyer => 'Buyer / Renter',
      UserRole.owner => 'Owner',
      UserRole.agent => 'Agent / Broker',
      UserRole.admin => 'Admin',
    };

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          // Identity card
          Container(
            margin: const EdgeInsets.all(AppSpacing.md),
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: AppColors.primary,
                  child: const Text(
                    'K',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Demo User',
                        style: TextStyle(
                          fontSize: AppText.title,
                          fontWeight: FontWeight.w700,
                          color: AppColors.text,
                        ),
                      ),
                      const Text(
                        '+91 98XXXXXXXX · Ahmedabad',
                        style: TextStyle(
                          fontSize: AppText.body,
                          color: AppColors.textMuted,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.activeBg,
                          borderRadius:
                              BorderRadius.circular(AppRadius.pill),
                        ),
                        child: Text(
                          roleLabel,
                          style: const TextStyle(
                            fontSize: AppText.caption,
                            fontWeight: FontWeight.w600,
                            color: AppColors.active,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          _sectionTitle(context, 'Role (demo switcher)'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final r in UserRole.values)
                      _roleChip(
                        context,
                        ref,
                        role: r,
                        label: switch (r) {
                          UserRole.buyer => 'Buyer / Renter',
                          UserRole.owner => 'Owner',
                          UserRole.agent => 'Agent / Broker',
                          UserRole.admin => 'Admin',
                        },
                        selected: auth.role == r,
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                const Text(
                  'Agent reshapes the bottom nav (Today · Leads · …). Admin '
                  'unlocks the moderation console below. Demo-only switcher — '
                  'real roles come from the profiles table (spec §4).',
                  style: TextStyle(
                    fontSize: AppText.caption,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),

          _sectionTitle(context, 'Preferences'),
          _card(context, [
            _prefRow(
              label: 'Theme',
              control: SegmentedButton<ThemeMode>(
                segments: const [
                  ButtonSegment(
                      value: ThemeMode.system,
                      label: Text('System', style: TextStyle(fontSize: 12))),
                  ButtonSegment(
                      value: ThemeMode.light,
                      label: Text('Light', style: TextStyle(fontSize: 12))),
                  ButtonSegment(
                      value: ThemeMode.dark,
                      label: Text('Dark', style: TextStyle(fontSize: 12))),
                ],
                selected: {themeMode},
                showSelectedIcon: false,
                onSelectionChanged: (s) => ref
                    .read(themeModeProvider.notifier)
                    .set(s.first),
              ),
            ),
            const Divider(height: 1, thickness: 1, color: AppColors.border),
            _prefRow(
              label: 'Language',
              control: SegmentedButton<String>(
                segments: const [
                  ButtonSegment(
                      value: 'en',
                      label: Text('EN', style: TextStyle(fontSize: 12))),
                  ButtonSegment(
                      value: 'hi',
                      label: Text('हिં', style: TextStyle(fontSize: 12))),
                  ButtonSegment(
                      value: 'gu',
                      label: Text('ગુ', style: TextStyle(fontSize: 12))),
                ],
                selected: {locale},
                showSelectedIcon: false,
                onSelectionChanged: (s) =>
                    ref.read(localeProvider.notifier).set(s.first),
              ),
            ),
          ]),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 6, 16, 0),
            child: Text(
              'Language is cosmetic in the demo — EN/hi/gu strings land with '
              'the ARB files in sprint 1 (wireframes §10.3).',
              style: TextStyle(fontSize: AppText.caption, color: AppColors.textMuted),
            ),
          ),

          _sectionTitle(context, 'Saved'),
          _card(context, [
            _navRow(
              icon: Icons.favorite_border,
              label: 'Favorites & saved searches',
              onTap: () => context.push('/saved'),
            ),
            const Divider(height: 1, thickness: 1, color: AppColors.border),
            _navRow(
              icon: Icons.notifications_none,
              label: 'Notifications',
              onTap: () => context.push('/notifications'),
            ),
          ]),

          _sectionTitle(context, 'Platform (demo)'),
          _card(context, [
            _navRow(
              icon: Icons.admin_panel_settings_outlined,
              label: 'Admin console — moderation queue',
              subtitle: 'Listings, verifications, reports, users, audit',
              onTap: () => context.push('/admin'),
            ),
          ]),

          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: AppButton.secondary(
              label: 'Sign out (mock)',
              onPressed: () =>
                  ref.read(authControllerProvider.notifier).signOut(),
            ),
          ),
          const Center(
            child: Text(
              'GharKhoj demo build · all data is in-memory and resets on restart',
              style: TextStyle(fontSize: 11, color: AppColors.textMuted),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(BuildContext context, String title) => Padding(
        padding: const EdgeInsets.fromLTRB(
            AppSpacing.md, AppSpacing.lg, AppSpacing.md, AppSpacing.sm),
        child: Text(
          title,
          style: const TextStyle(
            fontSize: AppText.caption,
            fontWeight: FontWeight.w700,
            color: AppColors.textMuted,
            letterSpacing: 0.4,
          ),
        ),
      );

  Widget _card(BuildContext context, List<Widget> children) => Container(
        margin: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(children: children),
      );

  Widget _prefRow({required String label, required Widget control}) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: AppText.body,
                  fontWeight: FontWeight.w500,
                  color: AppColors.text,
                ),
              ),
            ),
            control,
          ],
        ),
      );

  Widget _navRow({
    required IconData icon,
    required String label,
    String? subtitle,
    required VoidCallback onTap,
  }) =>
      ListTile(
        onTap: onTap,
        leading: Icon(icon, color: AppColors.primary, size: 22),
        title: Text(
          label,
          style: const TextStyle(
            fontSize: AppText.body,
            fontWeight: FontWeight.w500,
            color: AppColors.text,
          ),
        ),
        subtitle: subtitle == null
            ? null
            : Text(
                subtitle,
                style: const TextStyle(
                  fontSize: AppText.caption,
                  color: AppColors.textMuted,
                ),
              ),
        trailing: const Icon(Icons.chevron_right,
            size: 20, color: AppColors.textMuted),
      );

  Widget _roleChip(
    BuildContext context,
    WidgetRef ref, {
    required UserRole role,
    required String label,
    required bool selected,
  }) {
    return GestureDetector(
      onTap: () => ref.read(authControllerProvider.notifier).setRole(role),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.pill),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : AppColors.text,
          ),
        ),
      ),
    );
  }
}
