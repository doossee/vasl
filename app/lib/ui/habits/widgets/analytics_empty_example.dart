import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../core/theme/vasl_tokens.dart';
import 'add_planner_activity_screen.dart';

class AnalyticsEmptyExample extends StatelessWidget {
  const AnalyticsEmptyExample({super.key, required this.example});

  final String example;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          container: true,
          excludeSemantics: true,
          label: example,
          child: Text(example),
        ),
        const SizedBox(height: VaslSpace.s8),
        OutlinedButton(
          key: const Key('analytics-add-activity'),
          onPressed: () async {
            final added = await Navigator.of(context).push<bool>(
              MaterialPageRoute(
                builder: (_) => const AddPlannerActivityScreen(),
              ),
            );
            if (context.mounted && added == true) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(AppLocalizations.of(context).activityAdded),
                ),
              );
            }
          },
          child: Text(l10n.activityAdd),
        ),
      ],
    );
  }
}
