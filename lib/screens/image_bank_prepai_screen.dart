import 'package:flutter/material.dart';

import '../data/fmge_seed_data.dart';
import '../models/fmge_models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/medical_image_viewer.dart';
import 'quiz_session_screen.dart';
import 'treasures_screen.dart';

/// Combines three core modules identified in the PrepLadder 3.8.3-p APK:
/// Image Bank (a2025.image_bank), Exam Blueprint / LRR (BlueprintActivity & LRRActivity),
/// and offline PrepAI Doubt Resolution (a2024.prepAi).
class ImageBankPrepAiScreen extends StatefulWidget {
  const ImageBankPrepAiScreen({
    super.key,
    required this.appState,
    this.initialTabIndex = 0,
  });

  final AppState appState;
  final int initialTabIndex;

  @override
  State<ImageBankPrepAiScreen> createState() => _ImageBankPrepAiScreenState();
}

class _ImageBankPrepAiScreenState extends State<ImageBankPrepAiScreen> {
  String _prepAiQuery = '';
  final TextEditingController _prepAiController = TextEditingController();

  @override
  void dispose() {
    _prepAiController.dispose();
    super.dispose();
  }

  static const _quickPrompts = [
    'Hyperkalemia',
    'Brachial Plexus',
    'Epidural',
    'Cryptococcus',
    'Antidotes',
  ];

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      initialIndex: widget.initialTabIndex.clamp(0, 2),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('PrepLadder Studio • Image Bank & PrepAI'),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.photo_library_rounded), text: 'Image Bank'),
              Tab(
                  icon: Icon(Icons.table_chart_rounded),
                  text: 'Blueprint & LRR'),
              Tab(icon: Icon(Icons.psychology_rounded), text: 'PrepAI Helper'),
            ],
          ),
        ),
        body: ListenableBuilder(
          listenable: widget.appState,
          builder: (context, _) {
            return TabBarView(
              children: [
                _buildImageBankTab(context),
                _buildBlueprintTab(context),
                _buildPrepAiTab(context),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildImageBankTab(BuildContext context) {
    final ibqs = widget.appState.ibqQuestions;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          color: AppColors.primary.withValues(alpha: 0.08),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 10,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'High-Yield Image Bank (${ibqs.length} Spotters)',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Tap any ECG, CT scan, microbiology slide, or nerve plexus diagram to zoom.',
                    ),
                  ],
                ),
                FilledButton.icon(
                  onPressed: ibqs.isEmpty
                      ? null
                      : () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => QuizSessionScreen(
                                appState: widget.appState,
                                title: 'Image Bank Spotters Quiz',
                                questions: ibqs,
                              ),
                            ),
                          ),
                  icon: const Icon(Icons.quiz_rounded, size: 18),
                  label: const Text('Practice All IBQs'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        ...ibqs.map((q) {
          final subject = FmgeSeedData.subjectById(q.subjectId);
          return Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        Chip(
                          label: Text(subject.shortName),
                          backgroundColor:
                              subject.color.withValues(alpha: 0.14),
                          visualDensity: VisualDensity.compact,
                        ),
                        Chip(
                          label: Text(q.topic),
                          visualDensity: VisualDensity.compact,
                        ),
                        if (q.pyqTag != null)
                          Chip(
                            label: Text(q.pyqTag!),
                            backgroundColor:
                                AppColors.amber.withValues(alpha: 0.16),
                            visualDensity: VisualDensity.compact,
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    MedicalImageCard(
                      assetPath: q.imageAssetPath!,
                      caption: '${subject.shortName} • ${q.topic}',
                      height: 195,
                    ),
                    if (q.learningObjective != null) ...[
                      const SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.emerald.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          'Learning Objective: ${q.learningObjective}',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                    const SizedBox(height: 10),
                    Text(
                      'Pearl: ${q.pearl}',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 10),
                    Align(
                      alignment: Alignment.centerRight,
                      child: OutlinedButton.icon(
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => QuizSessionScreen(
                              appState: widget.appState,
                              title: '${subject.shortName} IBQ Practice',
                              questions: [q],
                            ),
                          ),
                        ),
                        icon: const Icon(Icons.play_arrow_rounded, size: 18),
                        label: const Text('Solve Spotter MCQ'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildBlueprintTab(BuildContext context) {
    final totalMarks = widget.appState.subjects
        .fold<int>(0, (sum, s) => sum + s.weightageMarks);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          color: AppColors.secondary.withValues(alpha: 0.08),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'FMGE Blueprint & LRR Weightage ($totalMarks Marks)',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Subject distribution across Pre-Clinical, Para-Clinical & Clinical phases for Last-Minute Rapid Revision (LRR).',
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        ...SubjectPhase.values.map((phase) {
          final phaseSubjects = widget.appState.subjects
              .where((s) => s.phase == phase)
              .toList()
            ..sort((a, b) => b.weightageMarks.compareTo(a.weightageMarks));
          final phaseMarks =
              phaseSubjects.fold<int>(0, (sum, s) => sum + s.weightageMarks);

          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${phase.label} Subjects',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Chip(
                          label: Text('$phaseMarks Marks'),
                          visualDensity: VisualDensity.compact,
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ...phaseSubjects.map((s) {
                      final subjectQs = widget.appState.allQuestions
                          .where((q) => q.subjectId == s.id)
                          .toList();
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Row(
                          children: [
                            Expanded(
                              flex: 3,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${s.name} (${s.weightageMarks} Qs)',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w700),
                                  ),
                                  const SizedBox(height: 4),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(999),
                                    child: LinearProgressIndicator(
                                      value: (s.weightageMarks / 35)
                                          .clamp(0.05, 1.0),
                                      minHeight: 6,
                                      color: s.color,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            OutlinedButton(
                              onPressed: subjectQs.isEmpty
                                  ? null
                                  : () => Navigator.of(context).push(
                                        MaterialPageRoute<void>(
                                          builder: (_) => QuizSessionScreen(
                                            appState: widget.appState,
                                            title: '${s.shortName} LRR QBank',
                                            questions: subjectQs,
                                          ),
                                        ),
                                      ),
                              child: Text('LRR (${subjectQs.length})'),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildPrepAiTab(BuildContext context) {
    final q = _prepAiQuery.trim().toLowerCase();
    final matchedQs = widget.appState.allQuestions.where((item) {
      if (q.isEmpty) return true;
      return item.stem.toLowerCase().contains(q) ||
          item.topic.toLowerCase().contains(q) ||
          item.pearl.toLowerCase().contains(q) ||
          (item.learningObjective?.toLowerCase().contains(q) ?? false);
    }).toList();

    final matchedTreasures = widget.appState.allTreasures.where((t) {
      if (q.isEmpty) return false;
      return t.title.toLowerCase().contains(q) ||
          (t.mnemonic?.toLowerCase().contains(q) ?? false) ||
          t.summaryPoints.any((p) => p.toLowerCase().contains(q));
    }).toList();

    final matchedEssentials = widget.appState.integratedEssentials.where((e) {
      if (q.isEmpty) return false;
      return e.title.toLowerCase().contains(q) ||
          e.clinicalCorrelation.toLowerCase().contains(q) ||
          e.keyPoints.any((p) => p.toLowerCase().contains(q));
    }).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          color: AppColors.violet.withValues(alpha: 0.08),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'PrepAI Offline Doubt & Concept Helper',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Ask any high-yield FMGE concept to search Pearls, Learning Objectives, Treasures, and Integrated Essentials.',
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _prepAiController,
                  decoration: const InputDecoration(
                    hintText:
                        'Ask e.g. hyperkalemia, brachial plexus, pterion...',
                    prefixIcon: Icon(Icons.psychology_alt_rounded),
                  ),
                  onChanged: (v) => setState(() => _prepAiQuery = v),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: _quickPrompts.map((prompt) {
                    return ActionChip(
                      label: Text(prompt),
                      onPressed: () => setState(() {
                        _prepAiQuery = prompt;
                        _prepAiController.text = prompt;
                      }),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        if (matchedEssentials.isNotEmpty) ...[
          const Text(
            'Integrated Clinical Correlations',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
          ),
          const SizedBox(height: 8),
          ...matchedEssentials.map(
            (e) => Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                title: Text(e.title,
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text(e.clinicalCorrelation),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => Scaffold(
                      appBar:
                          AppBar(title: const Text('Integrated Essentials')),
                      body: TreasuresScreen(
                          appState: widget.appState, initialModeIndex: 2),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
        if (matchedTreasures.isNotEmpty) ...[
          const Text(
            'Matched Treasures & Mnemonics',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
          ),
          const SizedBox(height: 8),
          ...matchedTreasures.map(
            (t) => Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                title: Text(t.title,
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text(t.mnemonic ?? t.summaryPoints.firstOrNull ?? ''),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => Scaffold(
                      appBar: AppBar(title: const Text('Treasures')),
                      body: TreasuresScreen(appState: widget.appState),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Matched Concept Pearls (${matchedQs.length})',
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
            ),
            if (matchedQs.isNotEmpty)
              FilledButton.tonal(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => QuizSessionScreen(
                      appState: widget.appState,
                      title: 'PrepAI Concept Practice',
                      questions: matchedQs.take(15).toList(),
                    ),
                  ),
                ),
                child: const Text('Practice Matched MCQs'),
              ),
          ],
        ),
        const SizedBox(height: 8),
        ...matchedQs.take(8).map((item) {
          final sub = FmgeSeedData.subjectById(item.subjectId);
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${sub.shortName} • ${item.topic}',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: sub.color,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.pearl,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  if (item.learningObjective != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Objective: ${item.learningObjective}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}
