import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/app_providers.dart';
import '../../widgets/common_widgets.dart';
import '../analysis/result_screen.dart';

class UploadScreen extends StatefulWidget {
  const UploadScreen({super.key});
  @override
  State<UploadScreen> createState() => _UploadScreenState();
}

class _UploadScreenState extends State<UploadScreen> {
  final job = TextEditingController();
  @override
  void dispose() {
    job.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<ResumeProvider>();
    return Scaffold(
        appBar: AppBar(title: const Text('Upload Resume')),
        body: AppPage(
            padding: const EdgeInsets.fromLTRB(22, 8, 22, 50),
            child: ListView(children: [
              Text('Start your analysis',
                  style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 7),
              const Text(
                  'A focused PDF creates the most accurate recommendations.'),
              const SizedBox(height: 24),
              CustomPaint(
                  painter: _DashedBorderPainter(
                      color: AppTheme.primary.withValues(alpha: .35)),
                  child: Container(
                      width: double.infinity,
                      constraints: const BoxConstraints(minHeight: 260),
                      padding: const EdgeInsets.all(28),
                      child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                                padding: const EdgeInsets.all(18),
                                decoration: BoxDecoration(
                                    color: const Color(0xFFEDE9FE),
                                    borderRadius: BorderRadius.circular(22)),
                                child: const Icon(Icons.cloud_upload_rounded,
                                    size: 42, color: AppTheme.primary)),
                            const SizedBox(height: 18),
                            Text('Upload Resume (PDF)',
                                style: Theme.of(context).textTheme.titleLarge),
                            const SizedBox(height: 7),
                            const Text('Drag & Drop or Browse'),
                            const SizedBox(height: 22),
                            GradientButton(
                                label: p.picking ? 'Opening...' : 'Choose PDF',
                                icon: Icons.add_rounded,
                                onPressed: p.picking ? null : p.pick),
                            const SizedBox(height: 12),
                            TextButton.icon(
                                onPressed: p.picking ? null : p.useSample,
                                icon: const Icon(Icons.science_outlined),
                                label: const Text('Use Sample Resume'))
                          ]))),
              if (p.selected != null) ...[
                const SizedBox(height: 18),
                SoftCard(
                    child: Row(children: [
                  Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                          color: const Color(0xFFFEE2E2),
                          borderRadius: BorderRadius.circular(15)),
                      child: const Icon(Icons.picture_as_pdf_rounded,
                          color: Color(0xFFEF4444))),
                  const SizedBox(width: 14),
                  Expanded(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                        Text(p.selected!.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style:
                                const TextStyle(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 4),
                        Text('${(p.selected!.size / 1024).round()} KB')
                      ])),
                  IconButton(
                      tooltip: 'Remove',
                      onPressed: p.remove,
                      icon: const Icon(Icons.delete_outline_rounded,
                          color: Color(0xFFEF4444)))
                ]))
              ],
              const SizedBox(height: 24),
              DropdownButtonFormField<String>(
                  initialValue: p.role,
                  isExpanded: true,
                  decoration: const InputDecoration(
                      labelText: 'Target Job Role',
                      prefixIcon: Icon(Icons.work_outline_rounded)),
                  items: AppConstants.roles
                      .map((e) => DropdownMenuItem(
                          value: e,
                          child: Text(e, overflow: TextOverflow.ellipsis)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) p.setRole(v);
                  }),
              const SizedBox(height: 16),
              TextField(
                  controller: job,
                  minLines: 5,
                  maxLines: 9,
                  onChanged: p.setJob,
                  decoration: const InputDecoration(
                      labelText: 'Paste Job Description (Optional)',
                      alignLabelWithHint: true,
                      hintText:
                          'Paste the role requirements for precise keyword matching...')),
              if (p.error != null)
                Padding(
                    padding: const EdgeInsets.only(top: 14),
                    child: Text(p.error!,
                        style: const TextStyle(color: Color(0xFFEF4444)))),
              const SizedBox(height: 24),
              SizedBox(
                  width: double.infinity,
                  child: GradientButton(
                      label: 'Analyze Resume',
                      icon: Icons.auto_awesome_rounded,
                      onPressed:
                          p.analyzing ? null : () => _analyze(context, p))),
            ])));
  }

  void _analyze(BuildContext context, ResumeProvider p) {
    if (p.selected == null) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please choose a PDF first.')));
      return;
    }
    Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) => AnalysisLoadingScreen(
                uid: context.read<AuthProvider>().user?.uid ?? 'demo')));
  }
}

class _DashedBorderPainter extends CustomPainter {
  final Color color;
  const _DashedBorderPainter({required this.color});
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(
          Offset.zero & size, const Radius.circular(24)));
    final metric = path.computeMetrics().first;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    double distance = 0;
    while (distance < metric.length) {
      canvas.drawPath(metric.extractPath(distance, distance + 10), paint);
      distance += 17;
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter old) => old.color != color;
}

class AnalysisLoadingScreen extends StatefulWidget {
  final String uid;
  const AnalysisLoadingScreen({super.key, required this.uid});
  @override
  State<AnalysisLoadingScreen> createState() => _AnalysisLoadingState();
}

class _AnalysisLoadingState extends State<AnalysisLoadingScreen>
    with SingleTickerProviderStateMixin {
  int index = 0;
  Timer? timer;
  late final AnimationController pulse;
  final messages = [
    'Reading your resume',
    'Identifying skills',
    'Checking ATS compatibility',
    'Comparing with the selected role',
    'Preparing improvement suggestions'
  ];
  @override
  void initState() {
    super.initState();
    pulse = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1100))
      ..repeat(reverse: true);
    timer = Timer.periodic(const Duration(milliseconds: 950), (_) {
      if (mounted) setState(() => index = (index + 1) % messages.length);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final p = context.read<ResumeProvider>();
      final ok = await p.analyze(widget.uid);
      if (!mounted) return;
      timer?.cancel();
      if (ok) {
        Navigator.pushReplacement(context,
            MaterialPageRoute(builder: (_) => ResultScreen(result: p.result!)));
      } else {
        final error = p.error ?? 'Analysis failed.';
        Navigator.pop(context);
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error)));
      }
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      body: Center(
          child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                ScaleTransition(
                    scale: Tween(begin: .92, end: 1.06).animate(CurvedAnimation(
                        parent: pulse, curve: Curves.easeInOut)),
                    child: Container(
                        width: 108,
                        height: 108,
                        decoration: BoxDecoration(
                            gradient: AppTheme.gradient,
                            borderRadius: BorderRadius.circular(32),
                            boxShadow: [
                              BoxShadow(
                                  color: AppTheme.primary.withValues(alpha: .3),
                                  blurRadius: 35)
                            ]),
                        child: const Icon(Icons.auto_awesome_rounded,
                            color: Colors.white, size: 44))),
                const SizedBox(height: 32),
                AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: Text(messages[index],
                        key: ValueKey(index),
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleLarge)),
                const SizedBox(height: 10),
                const Text('ResumeAI is preparing your personalized report.',
                    textAlign: TextAlign.center)
              ]))));
}
