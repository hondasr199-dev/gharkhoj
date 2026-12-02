import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/empty_state.dart';

/// Placeholder for the [+] tab until the 6-step listing stepper lands
/// (wireframes S15–S16, sprint 2: photos with background upload, map pin,
/// carpet area + RERA ID, autosaved drafts, quality score).
class CreateStubScreen extends StatelessWidget {
  const CreateStubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: SafeArea(
        child: EmptyState(
          icon: Icons.add_circle_outline,
          title: 'Add listing',
          body: 'The 6-step listing stepper (wireframes S15–S16) lands in '
              'sprint 2: photos, map pin, carpet area, RERA ID, quality score.',
        ),
      ),
    );
  }
}
