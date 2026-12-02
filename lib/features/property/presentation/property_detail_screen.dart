import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/data/favorites_provider.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/property_card.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/skeleton.dart';
import '../../../core/widgets/status_badge.dart';
import '../../chat/application/chat_provider.dart';
import '../../property/domain/property.dart';
import '../application/property_providers.dart';
import 'widgets/inquiry_sheet.dart';
import 'widgets/viewing_sheet.dart';

/// Shared helpers for the contact actions on this screen (wireframes F3).
String _contactNameFor(Property p) {
  if (p.agentId == null) return 'Owner';
  return p.agentId == 'a1' ? 'Kunal Mehta' : 'Aarti Shah';
}

void _showInquirySheet(BuildContext context, Property p) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) =>
        InquirySheet(property: p, contactName: _contactNameFor(p)),
  );
}

void _showViewingSheet(BuildContext context, Property p) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) =>
        ViewingSheet(property: p, agentName: _contactNameFor(p)),
  );
}

/// Creates (or reuses) the conversation and opens the thread.
void _openChatWith(WidgetRef ref, BuildContext context, Property p) {
  final id = ref.read(chatsProvider.notifier).startConversation(
        propertyId: p.id,
        propertyTitle: p.title,
        counterpartName: _contactNameFor(p),
      );
  context.push('/chats/$id');
}

/// Wireframes S09 — Property detail.
///
/// Renders full-screen (route lives outside the bottom-nav shell).
/// Rent variant shows deposit / maintenance / furnishing chips.
class PropertyDetailScreen extends ConsumerStatefulWidget {
  const PropertyDetailScreen({required this.id, super.key});

  final String id;

  @override
  ConsumerState<PropertyDetailScreen> createState() =>
      _PropertyDetailScreenState();
}

class _PropertyDetailScreenState extends ConsumerState<PropertyDetailScreen> {
  bool _expanded = false;

  void _stub(String what) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$what — see wireframes, sprint 4'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    final propertyAsync = ref.watch(propertyDetailProvider(widget.id));
    final similarAsync = ref.watch(similarPropertiesProvider(widget.id));

    return Scaffold(
      body: propertyAsync.when(
        loading: () => const _DetailSkeleton(),
        error: (error, stack) => SafeArea(
          child: EmptyState(
            icon: Icons.error_outline,
            title: 'Listing unavailable',
            body: 'It may have been sold or removed.',
            actionLabel: 'Back',
            onAction: _back,
          ),
        ),
        data: (p) => _buildDetail(context, p, similarAsync),
      ),
      bottomNavigationBar: propertyAsync.maybeWhen(
        data: (p) => _StickyBar(p: p, onStub: _stub),
        orElse: () => null,
      ),
    );
  }

  Widget _buildDetail(
    BuildContext context,
    Property p,
    AsyncValue<List<Property>> similarAsync,
  ) {
    final isRent = p.purpose == Purpose.rent;
    final isFavorite = ref.watch(favoritesProvider).contains(p.id);
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: _Gallery(
            topInset: MediaQuery.of(context).padding.top,
            onBack: _back,
            onStub: _stub,
            isFavorite: isFavorite,
            onToggleFavorite: () =>
                ref.read(favoritesProvider.notifier).toggle(p.id),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        isRent
                            ? Formatters.rent(p.price)
                            : Formatters.inrShort(p.price),
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: AppColors.text,
                        ),
                      ),
                    ),
                    StatusBadge(status: p.status, purpose: p.purpose),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  p.title,
                  style: const TextStyle(
                    fontSize: AppText.subtitle,
                    fontWeight: FontWeight.w600,
                    color: AppColors.text,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _addressLine(p),
                  style: const TextStyle(
                    fontSize: AppText.body,
                    color: AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(spacing: 8, runSpacing: 8, children: _factChips(p)),
                if (p.reraId != null) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Icon(Icons.verified,
                          size: 16, color: AppColors.active),
                      const SizedBox(width: 6),
                      Text(
                        'RERA project ID: ${p.reraId}',
                        style: const TextStyle(
                          fontSize: AppText.caption,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 8),
                Text(
                  '${_postedLabel(p.postedAt)} · ${p.viewCount} views · '
                  '${p.saveCount} saves',
                  style: const TextStyle(
                    fontSize: AppText.caption,
                    color: AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: 16),
                const Divider(height: 1, thickness: 1, color: AppColors.border),
                const SizedBox(height: 14),
                const Text(
                  'About this property',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.text,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  p.description,
                  style: const TextStyle(
                    fontSize: AppText.body,
                    height: 1.5,
                    color: AppColors.text,
                  ),
                  maxLines: _expanded ? null : 4,
                  overflow:
                      _expanded ? null : TextOverflow.ellipsis,
                ),
                if (!_expanded)
                  GestureDetector(
                    onTap: () => setState(() => _expanded = true),
                    child: const Padding(
                      padding: EdgeInsets.only(top: 4),
                      child: Text(
                        'Read more',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary2,
                        ),
                      ),
                    ),
                  ),
                if (p.amenities.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  const Text(
                    'Amenities',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.text,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final a in p.amenities) _miniChip(a),
                    ],
                  ),
                ],
                const SizedBox(height: 16),
                const _MapPreview(),
                const SizedBox(height: 16),
                _AgentCard(p: p, onStub: _stub),
              ],
            ),
          ),
        ),        const SliverToBoxAdapter(
          child: SectionHeader(title: 'Similar properties'),
        ),
        SliverToBoxAdapter(
          child: similarAsync.when(
            loading: () => const SizedBox(
              height: 320,
              child: _SimilarSkeletonRow(),
            ),
            error: (error, stack) => const SizedBox.shrink(),
            data: (items) => items.isEmpty
                ? const SizedBox.shrink()
                : SizedBox(
                    height: 320,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md),
                      itemCount: items.length,
                      separatorBuilder: (_, __) =>
                          const SizedBox(width: AppSpacing.sm + 4),
                      itemBuilder: (context, i) {
                        final s = items[i];
                        return SizedBox(
                          width: 300,
                          child: PropertyCard(
                            property: s,
                            showHeart: false,
                            onTap: () => context.push('/property/${s.id}'),
                          ),
                        );
                      },
                    ),
                  ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 24)),
      ],
    );
  }

  String _addressLine(Property p) {
    final society =
        p.society != null && p.society!.isNotEmpty ? '${p.society}, ' : '';
    return '$society${p.locality}, ${p.city}';
  }

  List<Widget> _factChips(Property p) {
    final isRent = p.purpose == Purpose.rent;
    final labels = <String>[
      if (p.bedrooms != null && p.bedrooms! > 0) '${p.bedrooms} bed',
      if (p.bathrooms != null && p.bathrooms! > 0) '${p.bathrooms} bath',
      if (p.parking != null && p.parking! > 0) '${p.parking} car',
      if (!isRent && p.yearBuilt != null) 'Built ${p.yearBuilt}',
      if (isRent && p.depositMonths != null) '${p.depositMonths} mo deposit',
      if (isRent && p.maintenance != null)
        'Maint ${Formatters.inr(p.maintenance!)}',
      if (isRent && p.furnishing != null) _furnishingLabel(p.furnishing!),
      if (p.facing != null) '${p.facing} facing',
    ];
    return [
      for (final l in labels) _miniChip(l),
    ];
  }

  Widget _miniChip(String label) => Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.neutralBg,
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: AppText.caption,
            color: AppColors.text,
            fontWeight: FontWeight.w500,
          ),
        ),
      );
}

String _furnishingLabel(Furnishing f) => switch (f) {
      Furnishing.none => 'Unfurnished',
      Furnishing.semi => 'Semi-furnished',
      Furnishing.full => 'Furnished',
    };

String _postedLabel(DateTime t) {
  final d = DateTime.now().difference(t);
  if (d.inMinutes < 60) return '${d.inMinutes} min ago';
  if (d.inHours < 24) return '${d.inHours} h ago';
  if (d.inDays == 1) return 'Yesterday';
  return '${d.inDays} days ago';
}

class _Gallery extends StatelessWidget {
  const _Gallery({
    required this.topInset,
    required this.onBack,
    required this.onStub,
    required this.isFavorite,
    required this.onToggleFavorite,
  });

  final double topInset;
  final VoidCallback onBack;
  final void Function(String) onStub;
  final bool isFavorite;
  final VoidCallback onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          height: 300,
          width: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF2C5F7C), Color(0xFF8FB8C9)],
            ),
          ),
          child: const Center(
            child: Icon(Icons.home_outlined, size: 56, color: Colors.white70),
          ),
        ),
        Positioned(
          top: topInset + 8,
          left: 8,
          right: 8,
          child: Row(
            children: [
              _circle(Icons.arrow_back, onBack),
              const Spacer(),
              _circle(Icons.share_outlined,
                  () => onStub('Share via universal link /p/:id')),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: onToggleFavorite,
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: const BoxDecoration(
                    color: Color(0x66000000),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isFavorite
                        ? Icons.favorite
                        : Icons.favorite_border,
                    size: 20,
                    color: isFavorite
                        ? AppColors.accent
                        : Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
        Positioned(
          left: 12,
          bottom: 12,
          child: Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0x99000000),
              borderRadius: BorderRadius.circular(AppRadius.pill),
            ),
            child: const Text(
              '1 / 12',
              style: TextStyle(color: Colors.white, fontSize: 12),
            ),
          ),
        ),
      ],
    );
  }

  Widget _circle(IconData icon, VoidCallback onTap) => GestureDetector(
        onTap: onTap,
        child: Container(
          width: 36,
          height: 36,
          decoration: const BoxDecoration(
            color: Color(0x66000000),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 20, color: Colors.white),
        ),
      );
}

class _MapPreview extends StatelessWidget {
  const _MapPreview();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 110,
      decoration: BoxDecoration(
        color: const Color(0xFFE8EEF2),
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: const Center(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.location_on, size: 18, color: AppColors.textMuted),
            SizedBox(width: 6),
            Text(
              'Map — tap for fullscreen (sprint 4)',
              style: TextStyle(fontSize: 12, color: AppColors.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}

class _AgentInfo {
  const _AgentInfo(this.name, this.agency, this.rera, this.rating);

  final String name;
  final String agency;
  final String rera;
  final String rating;
}

class _AgentCard extends ConsumerWidget {
  const _AgentCard({required this.p, required this.onStub});

  final Property p;
  final void Function(String) onStub;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final card = Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.border),
      ),
    );

    if (p.agentId == null) {
      // Owner-listed: phone hidden until inquiry (wireframes S09 note 2).
      return Container(
        decoration: card.decoration,
        child: Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: AppColors.chipBg,
              child: const Icon(Icons.person_outline,
                  color: AppColors.textMuted),
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Owner-listed',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.text,
                    ),
                  ),
                  Text(
                    'Phone reveals after you send an inquiry',
                    style: TextStyle(
                      fontSize: AppText.caption,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            TextButton(
              onPressed: () => _showInquirySheet(context, p),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Text(
                'Inquire',
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.primary2,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      );
    }

    final info = p.agentId == 'a1'
        ? const _AgentInfo(
            'Kunal Mehta', 'Mehta Estates', 'GJ-AG-2021-000456', '4.8 (23)')
        : const _AgentInfo(
            'Aarti Shah', 'Shah Realty', 'GJ-AG-2019-001234', '4.6 (17)');
    final initials = info.name
        .split(' ')
        .map((w) => w.isEmpty ? '' : w[0])
        .take(2)
        .join();

    return Container(
      decoration: card.decoration,
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: AppColors.primary,
            child: Text(
              initials,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        '${info.name} · ${info.agency}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.text,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(Icons.verified,
                        size: 14, color: AppColors.active),
                  ],
                ),
                Text(
                  'RERA ${info.rera} · ${info.rating}',
                  style: const TextStyle(
                    fontSize: AppText.caption,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.phone_outlined,
                size: 20, color: AppColors.primary),
            onPressed: () => onStub('Call agent'),
            padding: const EdgeInsets.all(6),
            constraints: const BoxConstraints(),
          ),
          const SizedBox(width: 4),
          IconButton(
            icon: const Icon(Icons.chat_bubble_outline,
                size: 20, color: AppColors.primary),
            onPressed: () => _openChatWith(ref, context, p),
            padding: const EdgeInsets.all(6),
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }
}

class _StickyBar extends ConsumerWidget {
  const _StickyBar({required this.p, required this.onStub});

  final Property p;
  final void Function(String) onStub;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isOwner = p.agentId == null;
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          child: Row(
            children: [
              if (isOwner) ...[
                Expanded(
                  child: AppButton.secondary(
                    label: 'Inquire',
                    onPressed: () => _showInquirySheet(context, p),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: AppButton.primary(
                    label: 'Call owner',
                    onPressed: () => onStub(
                        'Call — phone reveals after inquiry'),
                  ),
                ),
              ] else ...[
                Expanded(
                  child: AppButton.secondary(
                    label: 'Chat',
                    onPressed: () => _openChatWith(ref, context, p),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: AppButton.secondary(
                    label: 'Call',
                    onPressed: () => onStub('Call agent'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: AppButton.primary(
                    label: 'Book viewing',
                    onPressed: () => _showViewingSheet(context, p),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailSkeleton extends StatelessWidget {
  const _DetailSkeleton();

  @override
  Widget build(BuildContext context) {
    return const SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SkeletonBox(height: 280, radius: 0),
          Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonBox(width: 160, height: 26),
                SizedBox(height: 8),
                SkeletonBox(width: 240, height: 14),
                SizedBox(height: 6),
                SkeletonBox(width: 180, height: 14),
                SizedBox(height: 16),
                SkeletonBox(width: 320, height: 60),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SimilarSkeletonRow extends StatelessWidget {
  const _SimilarSkeletonRow();

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      itemCount: 2,
      separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.sm + 4),
      itemBuilder: (context, i) =>
          const SizedBox(width: 300, child: SkeletonCard()),
    );
  }
}
