import 'package:flutter/material.dart';

import '../models/fmge_models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';

class AppearancePreviewPanel extends StatefulWidget {
  const AppearancePreviewPanel({
    super.key,
    required this.appState,
    required this.onClose,
  });

  final AppState appState;
  final VoidCallback onClose;

  @override
  State<AppearancePreviewPanel> createState() => _AppearancePreviewPanelState();
}

class _AppearancePreviewPanelState extends State<AppearancePreviewPanel> {
  bool _previewMobile = true;

  @override
  Widget build(BuildContext context) {
    final appState = widget.appState;
    final accent = Color(appState.accentColorValue);
    final isDark = appState.isDarkMode;

    return Container(
      color: Theme.of(context).colorScheme.surface,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
            child: Row(
              children: [
                Icon(Icons.palette_rounded, color: accent),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Appearance & Live Preview',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                IconButton(
                  tooltip: 'Close Side Panel',
                  onPressed: widget.onClose,
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(14),
              children: [
                _buildLiveMiniPreview(context, appState, accent, isDark),
                const SizedBox(height: 16),
                Text(
                  'Theme Mode',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 8),
                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment<bool>(
                      value: false,
                      icon: Icon(Icons.light_mode_rounded),
                      label: Text('Light'),
                    ),
                    ButtonSegment<bool>(
                      value: true,
                      icon: Icon(Icons.dark_mode_rounded),
                      label: Text('Dark'),
                    ),
                  ],
                  selected: {isDark},
                  onSelectionChanged: (sel) {
                    if (sel.first != isDark) {
                      appState.toggleDarkMode();
                    }
                  },
                ),
                const SizedBox(height: 16),
                Text(
                  'Accent Color',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: AppTheme.accentPresets.map((preset) {
                    final selected =
                        appState.accentColorValue == preset.colorValue;
                    return InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () => appState.setAppearance(
                        accentColorValue: preset.colorValue,
                      ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 7),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: selected
                                ? preset.color
                                : Theme.of(context).dividerColor,
                            width: selected ? 2 : 1,
                          ),
                          color: selected
                              ? preset.color.withValues(alpha: 0.12)
                              : null,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircleAvatar(
                              radius: 7,
                              backgroundColor: preset.color,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              preset.name,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                Text(
                  'PrepLadder Edition',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: PrepLadderEdition.values.map((ed) {
                    return ChoiceChip(
                      label: Text(ed.title),
                      selected: appState.selectedEdition == ed,
                      onSelected: (_) => appState.setEdition(ed),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Card Corner Radius',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    Text('${appState.cardRadius.toInt()} px'),
                  ],
                ),
                Slider(
                  min: 6,
                  max: 24,
                  divisions: 6,
                  value: appState.cardRadius.clamp(6, 24),
                  onChanged: (v) => appState.setAppearance(cardRadius: v),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Text Size',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    Text('${(appState.textScale * 100).round()}%'),
                  ],
                ),
                Slider(
                  min: 0.85,
                  max: 1.25,
                  divisions: 8,
                  value: appState.textScale.clamp(0.85, 1.25),
                  onChanged: (v) => appState.setAppearance(textScale: v),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: appState.resetAppearance,
                  icon: const Icon(Icons.restore_rounded),
                  label: const Text('Reset Default Appearance'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLiveMiniPreview(
    BuildContext context,
    AppState appState,
    Color accent,
    bool isDark,
  ) {
    final bg = isDark ? AppColors.darkBg : AppColors.lightBg;
    final card = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final textCol = isDark ? AppColors.darkText : AppColors.lightText;
    final mutedCol = isDark ? AppColors.darkMuted : AppColors.lightMuted;
    final borderCol = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final radius = appState.cardRadius;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'App Preview',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                  ),
                ),
                ChoiceChip(
                  label: const Text('Android'),
                  selected: _previewMobile,
                  visualDensity: VisualDensity.compact,
                  onSelected: (_) => setState(() => _previewMobile = true),
                ),
                const SizedBox(width: 6),
                ChoiceChip(
                  label: const Text('Laptop'),
                  selected: !_previewMobile,
                  visualDensity: VisualDensity.compact,
                  onSelected: (_) => setState(() => _previewMobile = false),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Center(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                width: _previewMobile ? 205 : double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(_previewMobile ? 20 : 12),
                  border: Border.all(
                    color: isDark ? Colors.white24 : Colors.black26,
                    width: 2,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.local_hospital_rounded,
                            size: 14, color: accent),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            'PrepLadder FMGE (${appState.selectedEdition.shortLabel})',
                            style: TextStyle(
                              color: textCol,
                              fontWeight: FontWeight.w800,
                              fontSize: 11 * appState.textScale,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: accent,
                        borderRadius: BorderRadius.circular(radius * 0.75),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            appState.selectedEdition.title,
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 11.5 * appState.textScale,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${appState.daysRemainingForExam} Days Left • FMGE',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.9),
                              fontSize: 9.5 * appState.textScale,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: card,
                        borderRadius: BorderRadius.circular(radius * 0.75),
                        border: Border.all(color: borderCol),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.play_circle_fill_rounded,
                              color: accent, size: 18),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Continue Learning',
                                  style: TextStyle(
                                    color: textCol,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 10 * appState.textScale,
                                  ),
                                ),
                                Text(
                                  '19 Subjects • QBank & Tests',
                                  style: TextStyle(
                                    color: mutedCol,
                                    fontSize: 9 * appState.textScale,
                                  ),
                                  overflow: TextOverflow.ellipsis,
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
            ),
          ],
        ),
      ),
    );
  }
}
