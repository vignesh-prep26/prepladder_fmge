import 'package:flutter/material.dart';

import '../data/fmge_seed_data.dart';
import '../models/fmge_models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';

class TreasuresScreen extends StatefulWidget {
  const TreasuresScreen({super.key, required this.appState});

  final AppState appState;

  @override
  State<TreasuresScreen> createState() => _TreasuresScreenState();
}

class _TreasuresScreenState extends State<TreasuresScreen> {
  String _query = '';
  String? _subjectFilter;
  bool _flashcardMode = false;
  int _flashIndex = 0;
  bool _flashRevealed = false;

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
              onPressed: () => Navigator.of(ctx).pop(true),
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
        mnemonic: mnemonicCtrl.text.trim().isEmpty
            ? null
            : mnemonicCtrl.text.trim(),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = widget.appState;
    final items = appState.allTreasures.where((t) {
      if (_subjectFilter != null && t.subjectId != _subjectFilter) return false;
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
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      decoration: const InputDecoration(
                        hintText: 'Search Treasures, formulas, antidotes...',
                        prefixIcon: Icon(Icons.search_rounded),
                      ),
                      onChanged: (v) => setState(() => _query = v),
                    ),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton.icon(
                    onPressed: () => setState(() {
                      _flashcardMode = !_flashcardMode;
                      _flashIndex = 0;
                      _flashRevealed = false;
                    }),
                    icon: Icon(_flashcardMode
                        ? Icons.view_list_rounded
                        : Icons.style_rounded),
                    label: Text(_flashcardMode ? 'List' : 'Flashcards'),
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
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    ChoiceChip(
                      label: const Text('All Subjects'),
                      selected: _subjectFilter == null,
                      onSelected: (_) => setState(() => _subjectFilter = null),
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
          child: items.isEmpty
              ? const Center(child: Text('No Treasures match your filter.'))
              : (_flashcardMode
                  ? _buildFlashcardView(context, items)
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: items.length,
                      itemBuilder: (ctx, idx) =>
                          _buildTreasureCard(context, appState, items[idx]),
                    )),
        ),
      ],
    );
  }

  Widget _buildFlashcardView(BuildContext context, List<TreasureCard> items) {
    final safeIdx = _flashIndex % items.length;
    final card = items[safeIdx];
    final subject = FmgeSeedData.subjectById(card.subjectId);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Card ${safeIdx + 1} of ${items.length} • ${subject.name}'),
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
                        const SizedBox(height: 16),
                        if (!_flashRevealed)
                          const Text(
                            'Tap card to reveal High-Yield Revision Points',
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
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  OutlinedButton(
                    onPressed: () => setState(() {
                      _flashIndex =
                          (safeIdx - 1 + items.length) % items.length;
                      _flashRevealed = false;
                    }),
                    child: const Text('Previous'),
                  ),
                  const SizedBox(width: 12),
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
