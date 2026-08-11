import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../models/analysis_result.dart';
import '../../widgets/common_widgets.dart';

class ResultScreen extends StatelessWidget {
  final AnalysisResult result;
  const ResultScreen({super.key, required this.result});
  @override
  Widget build(BuildContext context) {
    final scores = result.sectionScores.toJson();
    final readability =
        ((result.sectionScores.formatting + result.sectionScores.grammar) / 2)
            .round();
    return Scaffold(
        appBar: AppBar(title: const Text('Analysis Dashboard'), actions: [
          IconButton(
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text('Report saved to your history.'))),
              icon: const Icon(Icons.ios_share_rounded))
        ]),
        body: AppPage(
            padding: const EdgeInsets.fromLTRB(22, 8, 22, 45),
            child: ListView(children: [
              _ScoreHero(result: result),
              const SizedBox(height: 18),
              LayoutBuilder(builder: (_, c) {
                final cards = [
                  _MetricCard('ATS Score', result.atsScore, 'Optimized',
                      const Color(0xFF5B32E6), [.3, .46, .4, .68, .75, .88]),
                  _MetricCard(
                      'Job Match',
                      result.jobMatchScore,
                      'Strong alignment',
                      const Color(0xFF22C55E),
                      [.25, .35, .6, .5, .72, .82]),
                  _MetricCard('Readability', readability, 'Format & grammar',
                      const Color(0xFFF59E0B), [.4, .55, .46, .7, .68, .86])
                ];
                return c.maxWidth > 720
                    ? Row(
                        children: cards
                            .map((e) => Expanded(
                                child: Padding(
                                    padding: const EdgeInsets.only(right: 12),
                                    child: e)))
                            .toList())
                    : Column(
                        children: cards
                            .map((e) => Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: e))
                            .toList());
              }),
              const SizedBox(height: 8),
              SoftCard(
                  color: const Color(0xFFFFFBEB),
                  child: Row(children: [
                    Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                            color: const Color(0xFFFEF3C7),
                            borderRadius: BorderRadius.circular(15)),
                        child: const Icon(Icons.star_rounded,
                            color: Color(0xFFF59E0B), size: 28)),
                    const SizedBox(width: 14),
                    Expanded(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                          const Text('Top Strength',
                              style: TextStyle(
                                  color: Color(0xFF92400E),
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12)),
                          const SizedBox(height: 4),
                          Text(
                              result.strengths.isEmpty
                                  ? 'Project Section'
                                  : result.strengths.first,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  color: Color(0xFF78350F),
                                  fontWeight: FontWeight.w700))
                        ]))
                  ])),
              const SizedBox(height: 28),
              const SectionHeading('Section Scores'),
              const SizedBox(height: 12),
              SoftCard(
                  child: Column(
                      children: scores.entries
                          .map((e) => _Progress(label(e.key), e.value))
                          .toList())),
              const SizedBox(height: 24),
              SizedBox(
                  width: double.infinity,
                  child: GradientButton(
                      label: 'View Detailed Analysis',
                      icon: Icons.arrow_forward_rounded,
                      onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) =>
                                  DetailedAnalysisScreen(result: result))))),
            ])));
  }
}

class _ScoreHero extends StatelessWidget {
  final AnalysisResult result;
  const _ScoreHero({required this.result});
  @override
  Widget build(BuildContext context) => Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color,
          borderRadius: BorderRadius.circular(26),
          boxShadow: [
            BoxShadow(
                color: AppTheme.primary.withValues(alpha: .09),
                blurRadius: 34,
                offset: const Offset(0, 14))
          ]),
      child: LayoutBuilder(builder: (_, c) {
        final score =
            ScoreRing(score: result.overallScore, size: 145, caption: '/ 100');
        final copy =
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(result.rating.isEmpty ? 'Very Good' : result.rating,
              style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 8),
          Text(result.overallFeedback.isEmpty
              ? 'Your resume is competitive and only needs a few focused improvements.'
              : result.overallFeedback),
          const SizedBox(height: 15),
          Chip(
              avatar: const Icon(Icons.fact_check_outlined,
                  size: 18, color: Color(0xFF22C55E)),
              label: Text('${result.atsScore}% ATS compatibility'))
        ]);
        return c.maxWidth > 560
            ? Row(children: [
                score,
                const SizedBox(width: 30),
                Expanded(child: copy)
              ])
            : Column(children: [score, const SizedBox(height: 24), copy]);
      }));
}

class _MetricCard extends StatelessWidget {
  final String title, subtitle;
  final int value;
  final Color color;
  final List<double> points;
  const _MetricCard(
      this.title, this.value, this.subtitle, this.color, this.points);
  @override
  Widget build(BuildContext context) => SoftCard(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
              child: Text(title,
                  style: const TextStyle(fontWeight: FontWeight.w600))),
          Text('$value%',
              style: TextStyle(
                  fontSize: 22, fontWeight: FontWeight.w800, color: color))
        ]),
        const SizedBox(height: 14),
        SizedBox(
            height: 42,
            width: double.infinity,
            child: CustomPaint(painter: _Sparkline(points, color))),
        const SizedBox(height: 8),
        Text(subtitle,
            style: const TextStyle(fontSize: 12, color: AppTheme.muted))
      ]));
}

class _Sparkline extends CustomPainter {
  final List<double> p;
  final Color color;
  _Sparkline(this.p, this.color);
  @override
  void paint(Canvas c, Size s) {
    final path = Path();
    for (var i = 0; i < p.length; i++) {
      final o = Offset(s.width * i / (p.length - 1), s.height * (1 - p[i]));
      i == 0 ? path.moveTo(o.dx, o.dy) : path.lineTo(o.dx, o.dy);
    }
    c.drawPath(
        path,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round);
  }

  @override
  bool shouldRepaint(covariant _Sparkline old) => false;
}

class _Progress extends StatelessWidget {
  final String title;
  final int value;
  const _Progress(this.title, this.value);
  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(children: [
        Row(children: [
          Expanded(
              child: Text(title,
                  style: const TextStyle(fontWeight: FontWeight.w600))),
          Text('$value%', style: const TextStyle(fontWeight: FontWeight.w700))
        ]),
        const SizedBox(height: 9),
        TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: value / 100),
            duration: const Duration(milliseconds: 1100),
            curve: Curves.easeOutCubic,
            builder: (_, v, __) => ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                    value: v,
                    minHeight: 9,
                    backgroundColor: AppTheme.primary.withValues(alpha: .09),
                    valueColor: AlwaysStoppedAnimation(value >= 80
                        ? const Color(0xFF22C55E)
                        : AppTheme.primary))))
      ]));
}

class DetailedAnalysisScreen extends StatelessWidget {
  final AnalysisResult result;
  const DetailedAnalysisScreen({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    final sections = <_AnalysisSection>[
      _AnalysisSection(
          'Summary',
          Icons.summarize_outlined,
          _ListView(
              items: [result.overallFeedback, result.improvedSummary],
              title: 'Professional Summary',
              color: AppTheme.primary)),
      _AnalysisSection('Required Changes', Icons.build_outlined,
          _Changes(items: result.changesRequired)),
      _AnalysisSection(
          'Recommended Additions',
          Icons.add_circle_outline,
          _ListView(
              items: result.contentToAdd,
              title: 'Recommended additions',
              color: const Color(0xFF22C55E))),
      _AnalysisSection(
          'Content to Reconsider',
          Icons.remove_circle_outline,
          _ListView(
              items: result.contentToRemove,
              title: 'Content to reconsider',
              color: const Color(0xFFEF4444))),
      _AnalysisSection(
          'Skills',
          Icons.psychology_outlined,
          _ListView(
              items: [
                ...result.skillsAnalysis.detectedSkills,
                ...result.skillsAnalysis.missingSkills,
                ...result.skillsAnalysis.recommendedSkills
              ],
              title: 'Detected and recommended skills',
              color: const Color(0xFF0EA5E9))),
      _AnalysisSection(
          'Keywords',
          Icons.key_outlined,
          _ListView(items: [
            ...result.keywordAnalysis.matchedKeywords,
            ...result.keywordAnalysis.missingKeywords,
            ...result.keywordAnalysis.recommendations
          ], title: 'Keyword analysis', color: const Color(0xFFF59E0B))),
      _AnalysisSection(
          'Grammar and Wording',
          Icons.spellcheck_rounded,
          _Grammar(
              items: result.grammarIssues, weakPhrases: result.weakPhrases)),
      _AnalysisSection('Projects', Icons.rocket_launch_outlined,
          _Projects(items: result.projectImprovements)),
      _AnalysisSection(
          'ATS and Action Plan',
          Icons.fact_check_outlined,
          _ListView(
              items: [...result.atsIssues, ...result.finalActionPlan],
              title: 'ATS issues and action plan',
              color: AppTheme.primary))
    ];
    return Scaffold(
        appBar: AppBar(title: const Text('Detailed Analysis')),
        body: LayoutBuilder(builder: (_, constraints) {
          final horizontal = constraints.maxWidth >= 900 ? 36.0 : 16.0;
          return AppPage(
              padding: EdgeInsets.fromLTRB(horizontal, 18, horizontal, 30),
              child: ListView.builder(
                  itemCount: sections.length,
                  itemBuilder: (_, index) => _AnalysisAccordion(
                      section: sections[index],
                      initiallyExpanded: index == 0)));
        }));
  }
}

class _AnalysisSection {
  final String title;
  final IconData icon;
  final Widget child;
  const _AnalysisSection(this.title, this.icon, this.child);
}

class _AnalysisAccordion extends StatelessWidget {
  final _AnalysisSection section;
  final bool initiallyExpanded;
  const _AnalysisAccordion(
      {required this.section, required this.initiallyExpanded});
  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: SoftCard(
          padding: EdgeInsets.zero,
          child: ExpansionTile(
              initiallyExpanded: initiallyExpanded,
              maintainState: true,
              tilePadding:
                  const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
              leading: Icon(section.icon, color: AppTheme.primary),
              title: Text(section.title,
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              children: [
                SizedBox(width: double.infinity, child: section.child)
              ])));
}

class _Changes extends StatelessWidget {
  final List<ChangeRequired> items;
  const _Changes({required this.items});
  @override
  Widget build(BuildContext context) {
    final shown = items;
    if (shown.isEmpty) {
      return const EmptyState(
          icon: Icons.check_circle_outline_rounded,
          title: 'No required changes found',
          message: 'The analysis did not identify a specific change here.');
    }
    return ListView(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        children: shown
            .map((e) => Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: SoftCard(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Row(children: [
                        Expanded(
                            child: Text(e.problem,
                                style:
                                    Theme.of(context).textTheme.titleMedium)),
                        _Priority(e.priority)
                      ]),
                      const SizedBox(height: 14),
                      Text(e.reason),
                      const SizedBox(height: 16),
                      Container(
                          padding: const EdgeInsets.all(15),
                          decoration: BoxDecoration(
                              color: AppTheme.primary.withValues(alpha: .06),
                              borderRadius: BorderRadius.circular(16)),
                          child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                    child: Text(e.suggestion,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w600)))
                              ]))
                    ]))))
            .toList());
  }
}

class _Priority extends StatelessWidget {
  final String value;
  const _Priority(this.value);
  @override
  Widget build(BuildContext context) {
    final v = value.toLowerCase();
    final color = v.contains('high')
        ? const Color(0xFFEF4444)
        : v.contains('low')
            ? const Color(0xFF22C55E)
            : const Color(0xFFF59E0B);
    return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
            color: color.withValues(alpha: .1),
            borderRadius: BorderRadius.circular(20)),
        child: Text(value.isEmpty ? 'Medium' : value,
            style: TextStyle(
                fontSize: 11, fontWeight: FontWeight.w700, color: color)));
  }
}

class _ListView extends StatelessWidget {
  final List<String> items;
  final String title;
  final Color color;
  const _ListView(
      {required this.items, required this.title, required this.color});
  @override
  Widget build(BuildContext context) {
    final shown = items.where((e) => e.trim().isNotEmpty).toList();
    return ListView(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          Padding(
              padding: const EdgeInsets.only(bottom: 18),
              child: Text(title,
                  style: Theme.of(context)
                      .textTheme
                      .headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w800))),
          if (shown.isEmpty)
            const EmptyState(
                icon: Icons.info_outline_rounded,
                title: 'No analysis available',
                message: 'No specific findings were returned for this section.')
          else
            ...shown.map((e) => Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: SoftCard(
                    child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Container(
                          width: 9,
                          height: 9,
                          margin: const EdgeInsets.only(top: 7),
                          decoration: BoxDecoration(
                              color: color, shape: BoxShape.circle)),
                      const SizedBox(width: 13),
                      Expanded(child: Text(e))
                    ]))))
        ]);
  }
}

class _Grammar extends StatelessWidget {
  final List<GrammarIssue> items;
  final List<WeakPhrase> weakPhrases;
  const _Grammar({required this.items, required this.weakPhrases});

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty && weakPhrases.isEmpty) {
      return const EmptyState(
          icon: Icons.spellcheck_rounded,
          title: 'No language issues returned',
          message:
              'The analysis did not report grammar or phrase corrections.');
    }
    return ListView(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          Text('Grammar and wording',
              style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 18),
          ...items.map((e) => _CorrectionCard(
              original: e.original,
              improved: e.improved,
              explanation: e.explanation)),
          ...weakPhrases.map((e) => _CorrectionCard(
              original: e.original,
              improved: e.suggested,
              explanation: 'Use a clearer, stronger phrase.'))
        ]);
  }
}

class _CorrectionCard extends StatelessWidget {
  final String original, improved, explanation;
  const _CorrectionCard(
      {required this.original,
      required this.improved,
      required this.explanation});

  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: SoftCard(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(original, style: const TextStyle(color: Color(0xFFEF4444))),
        const SizedBox(height: 10),
        Text(improved, style: const TextStyle(fontWeight: FontWeight.w700)),
        if (explanation.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(explanation, style: const TextStyle(color: AppTheme.muted))
        ]
      ])));
}

class _Projects extends StatelessWidget {
  final List<ProjectImprovement> items;
  const _Projects({required this.items});

  @override
  Widget build(BuildContext context) => items.isEmpty
      ? const EmptyState(
          icon: Icons.rocket_launch_outlined,
          title: 'No project changes returned',
          message:
              'The analysis did not provide project-specific improvements.')
      : ListView(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: items
              .map((e) => Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: SoftCard(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                        Text(
                            e.projectName.isEmpty
                                ? 'Project improvement'
                                : e.projectName,
                            style: Theme.of(context).textTheme.titleMedium),
                        if (e.problem.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          Text(e.problem)
                        ],
                        if (e.originalDescription.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          Text(e.originalDescription,
                              style: const TextStyle(color: AppTheme.muted))
                        ],
                        if (e.improvedDescription.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          Text(e.improvedDescription,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w700))
                        ]
                      ]))))
              .toList());
}
