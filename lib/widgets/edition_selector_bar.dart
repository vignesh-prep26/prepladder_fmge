import 'package:flutter/material.dart';

import '../models/fmge_models.dart';
import '../state/app_state.dart';

/// Persistent 1-tap version switcher separating PrepLadder 6.0, PrepLadder X,
/// and PrepLadder XI videos, QBank, Tests, Treasures, and Live Classes.
class EditionSelectorBar extends StatelessWidget {
  const EditionSelectorBar({
    super.key,
    required this.appState,
    this.compact = false,
  });

  final AppState appState;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final active = appState.selectedEdition;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: PrepLadderEdition.values.map((ed) {
          final selected = ed == active;
          final playableCount = appState
              .lecturesForEdition(ed)
              .where((v) => v.hasPlayableSource)
              .length;
          final subtitle =
              playableCount > 0 ? '$playableCount videos' : '0 videos';

          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => appState.setEdition(ed),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                padding: EdgeInsets.symmetric(
                  horizontal: compact ? 10 : 12,
                  vertical: compact ? 7 : 9,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: selected
                      ? ed.accentColor.withValues(alpha: 0.14)
                      : Theme.of(context).colorScheme.surface,
                  border: Border.all(
                    color: selected
                        ? ed.accentColor
                        : Theme.of(context).dividerColor,
                    width: selected ? 1.6 : 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircleAvatar(
                      radius: 12,
                      backgroundColor: selected
                          ? ed.accentColor
                          : ed.accentColor.withValues(alpha: 0.15),
                      child: Text(
                        ed.shortLabel,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          color: selected ? Colors.white : ed.accentColor,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Prep ${ed.shortLabel}',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                            color: selected ? ed.accentColor : null,
                          ),
                        ),
                        if (!compact)
                          Text(
                            subtitle,
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      fontSize: 10.5,
                                    ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
