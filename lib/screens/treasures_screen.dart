import 'package:flutter/material.dart';

import '../data/fmge_seed_data.dart';
import '../models/fmge_models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/edition_selector_bar.dart';
import '../widgets/medical_image_viewer.dart';

class TreasuresScreen extends StatefulWidget {
  const TreasuresScreen({
    super.key,
    required this.appState,
    this.initialModeIndex = 0,
  });

  final AppState appState;
  final int initialModeIndex;

  @override
  State<TreasuresScreen> createState() => _TreasuresScreenState();
}

class _TreasuresScreenState extends State<TreasuresScreen> {
  String _query = '';
  String? _subjectFilter;
  late int _modeIndex; // 0 = List, 1 = SPARK Flashcards, 2 = Integrated
  int _flashIndex = 0;
  bool _flashRevealed = false;

  @override
  void initState() {
    super.initState();
    _modeIndex = widget.initialModeIndex.clamp(0, 2);
  }

  Future<void> _showAddTreasureDialog() async {
    var subjectId = FmgeSeedData.subjects.first.id;
    final titleCtrl = TextEditingController();
    final pointsCtrl = TextEditingController();
    final mnemonicCtrl = TextEditingController();

    final created = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Add Custom FMGE Treasure'),
          content: SizedBox(
            width: 440,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<String>(
                    initialValue: subjectId,
                    decoration: const InputDecoration(labelText: 'Subject'),
                    items: FmgeSeedData.subjects
                        .map((s) => DropdownMenuItem(
                              value: s.id,
                              child: Text(s.name),
                            ))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setDialogState(() => subjectId = v);
                    },
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: titleCtrl,
                    decoration: const InputDecoration(labelText: 'Card Title'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: pointsCtrl,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      labelText: 'High-Yield Points (one per line)',
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: mnemonicCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Mnemonic (optional)',
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (titleCtrl.text.trim().isEmpty) {
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    const SnackBar(content: Text('Enter a title first.')),
                  );
                  return;
                }
                Navigator.of(ctx).pop(true);
              },
              child: const Text('Save Treasure'),
            ),
          ],
        ),
      ),
    );

    if (created == true && titleCtrl.text.trim().isNotEmpty) {
      final pts = pointsCtrl.text
          .split('\n')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();
      await widget.appState.addCustomTreasure(
        subjectId: subjectId,
        title: titleCtrl.text.trim(),
        points: pts.isEmpty ? ['High-yield revision summary'] : pts,
        mnemonic:
            mnemonicCtrl.text.trim().isEmpty ? null : mnemonicCtrl.text.trim(),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = widget.appState;
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final items = appState.activeEditionTreasures.where((t) {
          if (_subjectFilter != null && t.subjectId != _subjectFilter) {
            return false;
          }
          if (_query.trim().isNotEmpty) {
            final q = _query.toLowerCase();
            return t.title.toLowerCase().contains(q) ||
                t.summaryPoints.any((p) => p.toLowerCase().contains(q));
          }
          return true;
        }).toList();

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Column(
                children: [
                  EditionSelectorBar(appState: appState, compact: true),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          decoration: InputDecoration(
                            hintText:
                                'Search ${appState.selectedEdition.title} Treasures...',
                            prefixIcon: const Icon(Icons.search_rounded),
                          ),
                          onChanged: (v) => setState(() => _query = v),
                        ),
                      ),
                      const SizedBox(width: 8),
                      FilledButton.icon(
                        onPressed: _showAddTreasureDialog,
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('Add'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ChoiceChip(
                        avatar: const Icon(Icons.view_list_rounded, size: 16),
                        label: const Text('List'),
                        selected: _modeIndex == 0,
                        onSelected: (_) => setState(() => _modeIndex = 0),
                      ),
                      ChoiceChip(
                        avatar: const Icon(Icons.bolt_rounded, size: 16),
                        label: Text('SPARK (${appState.sparkDueCount})'),
                        selected: _modeIndex == 1,
                        onSelected: (_) => setState(() {
                          _modeIndex = 1;
                          _flashIndex = 0;
                          _flashRevealed = false;
                        }),
                      ),
                      ChoiceChip(
                        avatar: const Icon(Icons.hub_rounded, size: 16),
                        label: const Text('Integrated'),
                        selected: _modeIndex == 2,
                        onSelected: (_) => setState(() => _modeIndex = 2),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        ChoiceChip(
                          label: const Text('All Subjects'),
                          selected: _subjectFilter == null,
                          onSelected: (_) =>
                              setState(() => _subjectFilter = null),
                        ),
                        const SizedBox(width: 6),
                        ...appState.subjects.map(
                          (s) => Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: ChoiceChip(
                              label: Text(s.shortName),
                              selected: _subjectFilter == s.id,
                              onSelected: (_) =>
                                  setState(() => _subjectFilter = s.id),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: _modeIndex == 2
                  ? _buildIntegratedView(context, appState)
                  : items.isEmpty
                      ? const Center(
                          child: Text('No Treasures match your filter.'))
                      : (_modeIndex == 1
                          ? _buildFlashcardView(
                              context,
                              appState,
                              items
                                  .where((t) => appState.isSparkDue(t.id))
                                  .toList()
                                ..sort((a, b) => a.title.compareTo(b.title)),
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.all(16),
                              itemCount: items.length,
                              itemBuilder: (ctx, idx) => _buildTreasureCard(
                                  context, appState, items[idx]),
                            )),
            ),
          ],
        );
      },
    );
  }

  Widget _buildFlashcardView(
    BuildContext context,
    AppState appState,
    List<TreasureCard> items,
  ) {
    if (items.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Text(
            'No SPARK cards due right now.\nCome back tomorrow or browse the List tab.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    final safeIdx = _flashIndex % items.length;
    final card = items[safeIdx];
    final subject = FmgeSeedData.subjectById(card.subjectId);
    final isDue = appState.isSparkDue(card.id);
    final nextReview = appState.sparkNextReviewFor(card.id);
    final statusLabel = isDue
        ? 'SPARK Due Now'
        : 'Next review in ${nextReview != null ? nextReview.difference(DateTime.now()).inDays.clamp(1, 30) : 1}d';

    Future<void> gradeCard(int days) async {
      await appState.recordSparkReview(card.id, days);
      if (!mounted) return;
      setState(() {
        _flashIndex = (safeIdx + 1) % items.length;
        _flashRevealed = false;
      });
    }

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 6,
                children: [
                  Text(
                      'SPARK • ${safeIdx + 1} / ${items.length} • ${subject.name}'),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: (isDue ? AppColors.amber : AppColors.emerald)
                          .withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      statusLabel,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: isDue ? AppColors.amber : AppColors.emerald,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () => setState(() => _flashRevealed = !_flashRevealed),
                child: Card(
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          card.title,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        if (card.imageAssetPath != null) ...[
                          const SizedBox(height: 12),
                          MedicalImageCard(
                            assetPath: card.imageAssetPath!,
                            caption: '${subject.shortName} • Visual Aid',
                            height: 160,
                          ),
                        ],
                        const SizedBox(height: 16),
                        if (!_flashRevealed)
                          const Text(
                            'Tap card to reveal High-Yield Revision Points',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: AppColors.primary),
                          )
                        else ...[
                          if (card.mnemonic != null)
                            Container(
                              width: double.infinity,
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppColors.amber.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                'Mnemonic: ${card.mnemonic}',
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700),
                              ),
                            ),
                          ...card.summaryPoints.map(
                            (p) => Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('• '),
                                  Expanded(child: Text(p)),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              if (_flashRevealed) ...[
                const Text(
                  'Rate recall to schedule next SPARK interval:',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton(
                      onPressed: () => gradeCard(1),
                      child: const Text('Again (1d)'),
                    ),
                    OutlinedButton(
                      onPressed: () => gradeCard(3),
                      child: const Text('Hard (3d)'),
                    ),
                    FilledButton(
                      onPressed: () => gradeCard(7),
                      child: const Text('Good (7d)'),
                    ),
                    FilledButton.tonal(
                      onPressed: () => gradeCard(14),
                      child: const Text('Easy (14d)'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
              ],
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 12,
                runSpacing: 8,
                children: [
                  OutlinedButton(
                    onPressed: () => setState(() {
                      _flashIndex = (safeIdx - 1 + items.length) % items.length;
                      _flashRevealed = false;
                    }),
                    child: const Text('Previous'),
                  ),
                  FilledButton(
                    onPressed: () => setState(() {
                      _flashIndex = (safeIdx + 1) % items.length;
                      _flashRevealed = false;
                    }),
                    child: const Text('Next Card'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIntegratedView(BuildContext context, AppState appState) {
    final q = _query.trim().toLowerCase();
    final items = appState.integratedEssentials.where((item) {
      final subOk =
          _subjectFilter == null || item.subjectIds.contains(_subjectFilter);
      if (!subOk) return false;
      if (q.isEmpty) return true;
      return item.title.toLowerCase().contains(q) ||
          item.systemName.toLowerCase().contains(q) ||
          item.clinicalCorrelation.toLowerCase().contains(q) ||
          item.keyPoints.any((p) => p.toLowerCase().contains(q));
    }).toList();

    if (items.isEmpty) {
      return const Center(
        child: Text('No Integrated Essentials match your filter.'),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: items.length + 1,
      itemBuilder: (ctx, idx) {
        if (idx == 0) {
          return Card(
            color: AppColors.primary.withValues(alpha: 0.08),
            margin: const EdgeInsets.only(bottom: 12),
            child: const Padding(
              padding: EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Integrated Essentials (Version XI)',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Multi-system bridge connecting Anatomy, Pathology, Pharmacology & Medicine for NExT / FMGE.',
                    style: TextStyle(fontSize: 13),
                  ),
                ],
              ),
            ),
          );
        }
        final item = items[idx - 1];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      Chip(
                        label: Text(item.systemName),
                        backgroundColor:
                            AppColors.primary.withValues(alpha: 0.14),
                        visualDensity: VisualDensity.compact,
                      ),
                      ...item.subjectIds.map((sid) {
                        final sub = FmgeSeedData.subjectById(sid);
                        return Chip(
                          label: Text(sub.shortName),
                          backgroundColor: sub.color.withValues(alpha: 0.14),
                          visualDensity: VisualDensity.compact,
                        );
                      }),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    item.title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.emerald.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      'Clinical Correlation: ${item.clinicalCorrelation}',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                  if (item.imageAssetPath != null) ...[
                    const SizedBox(height: 10),
                    MedicalImageCard(
                      assetPath: item.imageAssetPath!,
                      caption: '${item.systemName} • Integrated Visual',
                      height: 175,
                    ),
                  ],
                  const SizedBox(height: 10),
                  ...item.keyPoints.map(
                    (pt) => Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('• ',
                              style: TextStyle(fontWeight: FontWeight.w800)),
                          Expanded(child: Text(pt)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTreasureCard(
    BuildContext context,
    AppState appState,
    TreasureCard card,
  ) {
    final subject = FmgeSeedData.subjectById(card.subjectId);
    final bookmarked = appState.isTreasureBookmarked(card.id);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Chip(
                    label: Text(subject.shortName),
                    backgroundColor: subject.color.withValues(alpha: 0.14),
                    visualDensity: VisualDensity.compact,
                  ),
                  const SizedBox(width: 8),
                  Chip(
                    label: Text(card.category),
                    visualDensity: VisualDensity.compact,
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => appState.toggleTreasureBookmark(card.id),
                    icon: Icon(
                      bookmarked
                          ? Icons.bookmark_rounded
                          : Icons.bookmark_border_rounded,
                      color: bookmarked ? AppColors.amber : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                card.title,
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
              ),
              if (card.imageAssetPath != null) ...[
                const SizedBox(height: 10),
                MedicalImageCard(
                  assetPath: card.imageAssetPath!,
                  caption: '${subject.shortName} • Treasure Diagram',
                  height: 170,
                ),
              ],
              if (card.mnemonic != null) ...[
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.amber.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    'Mnemonic: ${card.mnemonic}',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
              const SizedBox(height: 10),
              ...card.summaryPoints.map(
                (pt) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('• ',
                          style: TextStyle(fontWeight: FontWeight.w800)),
                      Expanded(child: Text(pt)),
                    ],
                  ),
                ),
              ),
              if (card.tableRows.length >= 2) ...[
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    headingRowHeight: 36,
                    dataRowMinHeight: 34,
                    dataRowMaxHeight: 44,
                    columns: card.tableRows.first
                        .map((h) => DataColumn(
                              label: Text(
                                h,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700),
                              ),
                            ))
                        .toList(),
                    rows: card.tableRows
                        .skip(1)
                        .map(
                          (row) => DataRow(
                            cells: row
                                .map((cell) => DataCell(Text(cell)))
                                .toList(),
                          ),
                        )
                        .toList(),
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
