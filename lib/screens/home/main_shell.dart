import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/app_providers.dart';
import '../../widgets/common_widgets.dart';
import '../analysis/result_screen.dart';
import '../authentication/login_screen.dart';
import '../upload/upload_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int index = 0;
  final pages = const [
    HomeScreen(),
    HistoryScreen(),
    TipsScreen(),
    ProfileScreen()
  ];
  final popupPages = const [
    HomeScreen(modal: true),
    HistoryScreen(modal: true),
    TipsScreen(modal: true),
    ProfileScreen(modal: true)
  ];
  final popupTitles = const ['Home', 'History', 'Career Library', 'Profile'];

  Future<void> openTab(int value) async {
    setState(() => index = value);
    await showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Close ${popupTitles[value]}',
      barrierColor: Colors.black.withValues(alpha: .48),
      transitionDuration: const Duration(milliseconds: 280),
      pageBuilder: (_, __, ___) => _ResponsiveTabPopup(
          title: popupTitles[value], child: popupPages[value]),
      transitionBuilder: (_, animation, __, child) {
        final curved =
            CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
        return FadeTransition(
            opacity: curved,
            child: SlideTransition(
                position: Tween(begin: const Offset(0, .06), end: Offset.zero)
                    .animate(curved),
                child: child));
      },
    );
    if (mounted) setState(() => index = 0);
  }

  void upload() => Navigator.push(
      context, MaterialPageRoute(builder: (_) => const UploadScreen()));
  @override
  Widget build(BuildContext context) => Scaffold(
        extendBody: true,
        body: pages.first,
        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
        floatingActionButton: _UploadFab(onTap: upload),
        bottomNavigationBar: _PremiumNav(index: index, onSelect: openTab),
      );
}

class _ResponsiveTabPopup extends StatelessWidget {
  final String title;
  final Widget child;
  const _ResponsiveTabPopup({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final wide = size.width >= 700;
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    return SafeArea(
      child: AnimatedPadding(
        duration: const Duration(milliseconds: 180),
        padding:
            EdgeInsets.fromLTRB(wide ? 24 : 0, 16, wide ? 24 : 0, keyboard),
        child: Align(
          alignment: wide ? Alignment.center : Alignment.bottomCenter,
          child: Material(
            color: Theme.of(context).scaffoldBackgroundColor,
            elevation: 24,
            clipBehavior: Clip.antiAlias,
            borderRadius: BorderRadius.vertical(
                top: const Radius.circular(28),
                bottom: Radius.circular(wide ? 28 : 0)),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                  maxWidth: 820, maxHeight: size.height * (wide ? .88 : .9)),
              child: SizedBox(
                width: wide ? 820 : double.infinity,
                child: Column(children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 10, 10, 6),
                    child: Row(children: [
                      if (!wide)
                        Container(
                            width: 38,
                            height: 4,
                            margin: const EdgeInsets.only(right: 12),
                            decoration: BoxDecoration(
                                color: AppTheme.muted.withValues(alpha: .35),
                                borderRadius: BorderRadius.circular(8))),
                      Expanded(
                          child: Text(title,
                              style: Theme.of(context).textTheme.titleLarge)),
                      IconButton(
                          tooltip: 'Close',
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.close_rounded))
                    ]),
                  ),
                  const Divider(height: 1),
                  Expanded(child: child)
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PremiumNav extends StatelessWidget {
  final int index;
  final ValueChanged<int> onSelect;
  const _PremiumNav({required this.index, required this.onSelect});
  @override
  Widget build(BuildContext context) => SafeArea(
      top: false,
      child: Container(
        height: 78,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        padding: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
            color: Theme.of(context).cardTheme.color?.withValues(alpha: .97),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withValues(alpha: .09),
                  blurRadius: 30,
                  offset: const Offset(0, 10))
            ]),
        child: Row(children: [
          nav(Icons.home_rounded, 'Home', 0),
          nav(Icons.history_rounded, 'History', 1),
          const Spacer(),
          nav(Icons.lightbulb_rounded, 'Tips', 2),
          nav(Icons.person_rounded, 'Profile', 3)
        ]),
      ));
  Widget nav(IconData icon, String label, int value) {
    final active = index == value;
    return Expanded(
        child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: () => onSelect(value),
            child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Icon(icon, color: active ? AppTheme.primary : AppTheme.muted),
                  const SizedBox(height: 4),
                  Text(label,
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight:
                              active ? FontWeight.w700 : FontWeight.w500,
                          color: active ? AppTheme.primary : AppTheme.muted))
                ]))));
  }
}

class _UploadFab extends StatelessWidget {
  final VoidCallback onTap;
  const _UploadFab({required this.onTap});
  @override
  Widget build(BuildContext context) => Container(
      width: 66,
      height: 66,
      margin: const EdgeInsets.only(top: 24),
      decoration: BoxDecoration(
          gradient: AppTheme.gradient,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
                color: AppTheme.primary.withValues(alpha: .38),
                blurRadius: 24,
                offset: const Offset(0, 10))
          ]),
      child: IconButton(
          onPressed: onTap,
          icon: const Icon(Icons.add_rounded, color: Colors.white, size: 32),
          tooltip: 'Upload resume'));
}

class HomeScreen extends StatefulWidget {
  final bool modal;
  const HomeScreen({super.key, this.modal = false});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController floating;
  @override
  void initState() {
    super.initState();
    floating =
        AnimationController(vsync: this, duration: const Duration(seconds: 3))
          ..repeat(reverse: true);
  }

  @override
  void dispose() {
    floating.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final history = context.watch<ResumeProvider>().history;
    final name = auth.name == 'Demo User' ? 'Pratiksha' : auth.name;
    return AppPage(
        padding: EdgeInsets.fromLTRB(22, 18, 22, widget.modal ? 28 : 120),
        child: ListView(children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  const Text('Good Morning',
                      style: TextStyle(
                          color: AppTheme.muted, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Text(name, style: Theme.of(context).textTheme.headlineMedium),
                  const SizedBox(height: 8),
                  const Text(
                      "Let's improve your resume and land your dream job.")
                ])),
            SoftCard(
                padding: const EdgeInsets.all(12),
                child: Stack(clipBehavior: Clip.none, children: [
                  const Icon(Icons.notifications_none_rounded),
                  Positioned(
                      right: 0,
                      top: 0,
                      child: Container(
                          width: 7,
                          height: 7,
                          decoration: const BoxDecoration(
                              color: Color(0xFFEF4444),
                              shape: BoxShape.circle)))
                ]))
          ]),
          const SizedBox(height: 28),
          AnimatedBuilder(
              animation: floating,
              builder: (_, child) => Transform.translate(
                  offset: Offset(0, -3 * math.sin(floating.value * math.pi)),
                  child: child),
              child: _HeroCard(
                  onUpload: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const UploadScreen())))),
          const SizedBox(height: 30),
          const SectionHeading('Recent Analyses', action: 'View all'),
          const SizedBox(height: 12),
          if (history.isEmpty) ...[
            _AnalysisTile(
                name: 'Software Engineer Resume',
                date: 'July 16, 2026',
                score: 88),
            const SizedBox(height: 14),
            _AnalysisTile(
                name: 'Product Designer Resume',
                date: 'July 12, 2026',
                score: 82),
          ] else
            ...history.take(3).map((e) => Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: _AnalysisTile(
                    name: e.fileName,
                    date: e.date.split('T').first,
                    score: e.score,
                    onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => ResultScreen(result: e.result))))))
        ]));
  }
}

class _HeroCard extends StatelessWidget {
  final VoidCallback onUpload;
  const _HeroCard({required this.onUpload});
  @override
  Widget build(BuildContext context) => Container(
        constraints: const BoxConstraints(minHeight: 300),
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
            gradient: AppTheme.gradient,
            borderRadius: BorderRadius.circular(26),
            boxShadow: [
              BoxShadow(
                  color: AppTheme.primary.withValues(alpha: .35),
                  blurRadius: 38,
                  offset: const Offset(0, 18))
            ]),
        child: LayoutBuilder(builder: (_, c) {
          final wide = c.maxWidth > 650;
          final copy = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('Analyze Your Resume',
                    style: Theme.of(context)
                        .textTheme
                        .headlineMedium
                        ?.copyWith(color: Colors.white)),
                const SizedBox(height: 13),
                Text(
                    'Upload your resume and receive detailed AI-powered feedback, ATS analysis, skill recommendations and resume improvements.',
                    style: TextStyle(
                        color: Colors.white.withValues(alpha: .82),
                        height: 1.55)),
                const SizedBox(height: 24),
                GradientButton(
                    label: 'Upload Resume',
                    icon: Icons.upload_file_rounded,
                    light: true,
                    onPressed: onUpload)
              ]);
          final art = const _ResumeArt();
          return wide
              ? Row(children: [
                  Expanded(flex: 3, child: copy),
                  const SizedBox(width: 24),
                  Expanded(flex: 2, child: art)
                ])
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                      copy,
                      const SizedBox(height: 24),
                      SizedBox(height: 140, child: art)
                    ]);
        }),
      );
}

class _ResumeArt extends StatelessWidget {
  const _ResumeArt();
  @override
  Widget build(BuildContext context) => Center(
        child: FittedBox(
          fit: BoxFit.contain,
          child: SizedBox(
            width: 190,
            height: 205,
            child: Stack(alignment: Alignment.center, children: [
              Transform.rotate(
                  angle: -.08,
                  child: Container(
                      width: 145,
                      height: 175,
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(22),
                          boxShadow: [
                            BoxShadow(
                                color: Colors.black.withValues(alpha: .18),
                                blurRadius: 25,
                                offset: const Offset(0, 14))
                          ]),
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                                width: 38,
                                height: 38,
                                decoration: BoxDecoration(
                                    color: const Color(0xFFEDE9FE),
                                    borderRadius: BorderRadius.circular(12)),
                                child: const Icon(Icons.person_rounded,
                                    color: AppTheme.primary)),
                            const SizedBox(height: 15),
                            ...[.8, .95, .65, .9].map((v) => Container(
                                margin: const EdgeInsets.only(bottom: 10),
                                width: 105 * v,
                                height: 7,
                                decoration: BoxDecoration(
                                    color: const Color(0xFFE4E4E7),
                                    borderRadius: BorderRadius.circular(9))))
                          ]))),
              Positioned(
                  right: 8,
                  bottom: 6,
                  child: Transform.rotate(
                      angle: -.35,
                      child: const Icon(Icons.search_rounded,
                          size: 78, color: Color(0xFFD8B4FE)))),
              const Positioned(
                  right: 8,
                  top: 6,
                  child: Icon(Icons.auto_awesome_rounded,
                      color: Color(0xFFFDE68A), size: 34))
            ]),
          ),
        ),
      );
}

class _AnalysisTile extends StatelessWidget {
  final String name, date;
  final int score;
  final VoidCallback? onTap;
  const _AnalysisTile(
      {required this.name,
      required this.date,
      required this.score,
      this.onTap});
  @override
  Widget build(BuildContext context) => SoftCard(
      onTap: onTap,
      child: Row(children: [
        Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
                color: const Color(0xFFFEE2E2),
                borderRadius: BorderRadius.circular(16)),
            child: const Icon(Icons.picture_as_pdf_rounded,
                color: Color(0xFFEF4444))),
        const SizedBox(width: 15),
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 5),
          Text(date,
              style: const TextStyle(color: AppTheme.muted, fontSize: 12))
        ])),
        const SizedBox(width: 12),
        ScoreRing(score: score, size: 58)
      ]));
}

class HistoryScreen extends StatefulWidget {
  final bool modal;
  const HistoryScreen({super.key, this.modal = false});
  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  String filter = 'All';
  String query = '';
  @override
  Widget build(BuildContext context) {
    final real = context.watch<ResumeProvider>().history;
    final mocks = [
      ('Software Engineer Resume', 'July 16, 2026', 88),
      ('Product Designer Resume', 'July 12, 2026', 82),
      ('Frontend Developer Resume', 'June 28, 2026', 76)
    ];
    final list = real.isEmpty
        ? mocks
        : real
            .map((e) => (e.fileName, e.date.split('T').first, e.score))
            .toList();
    var shown = list
        .where((e) => e.$1.toLowerCase().contains(query.toLowerCase()))
        .toList();
    if (filter == 'Highest Score') shown.sort((a, b) => b.$3.compareTo(a.$3));
    if (filter == 'Oldest') shown = shown.reversed.toList();
    return AppPage(
        padding: EdgeInsets.fromLTRB(22, 18, 22, widget.modal ? 28 : 120),
        child: ListView(children: [
          Text('History', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 7),
          const Text('Track your progress across every application.'),
          const SizedBox(height: 24),
          TextField(
              onChanged: (v) => setState(() => query = v),
              decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search_rounded),
                  hintText: 'Search resumes...')),
          const SizedBox(height: 16),
          SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                  children: ['All', 'Highest Score', 'Recent', 'Oldest']
                      .map((e) => Padding(
                          padding: const EdgeInsets.only(right: 9),
                          child: ChoiceChip(
                              label: Text(e),
                              selected: filter == e,
                              onSelected: (_) => setState(() => filter = e),
                              showCheckmark: false)))
                      .toList())),
          const SizedBox(height: 22),
          ...shown.map((e) => Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Stack(children: [
                _AnalysisTile(name: e.$1, date: e.$2, score: e.$3),
                const Positioned(
                    right: 4,
                    top: 4,
                    child: Icon(Icons.more_horiz_rounded,
                        color: AppTheme.muted, size: 20))
              ])))
        ]));
  }
}

class TipsScreen extends StatefulWidget {
  final bool modal;
  const TipsScreen({super.key, this.modal = false});
  @override
  State<TipsScreen> createState() => _TipsScreenState();
}

class _TipsScreenState extends State<TipsScreen> {
  String filter = 'All';
  final saved = <int>{};
  final tips = [
    (
      'Resume Tips',
      'Lead with measurable impact, not responsibilities.',
      Icons.description_rounded,
      Color(0xFF5B32E6)
    ),
    (
      'ATS Tips',
      'Mirror the role language naturally in your resume.',
      Icons.document_scanner_rounded,
      Color(0xFF0EA5E9)
    ),
    (
      'Interview Tips',
      'Build concise stories using the STAR framework.',
      Icons.forum_rounded,
      Color(0xFFF59E0B)
    ),
    (
      'Portfolio Tips',
      'Show the problem, your decisions, and the outcome.',
      Icons.web_rounded,
      Color(0xFF22C55E)
    ),
    (
      'Project Tips',
      'Quantify scale, latency, users, or business impact.',
      Icons.rocket_launch_rounded,
      Color(0xFFEC4899)
    )
  ];
  @override
  Widget build(BuildContext context) {
    final shown = filter == 'All'
        ? tips
        : tips.where((e) => e.$1.startsWith(filter)).toList();
    return AppPage(
        padding: EdgeInsets.fromLTRB(22, 18, 22, widget.modal ? 28 : 120),
        child: ListView(children: [
          Text('Career Library',
              style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 7),
          const Text('Small improvements that compound into better offers.'),
          const SizedBox(height: 24),
          const TextField(
              decoration: InputDecoration(
                  prefixIcon: Icon(Icons.search_rounded),
                  hintText: 'Search expert tips...')),
          const SizedBox(height: 16),
          SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                  children: [
                'All',
                'Resume',
                'ATS',
                'Interview',
                'Portfolio',
                'Project'
              ]
                      .map((e) => Padding(
                          padding: const EdgeInsets.only(right: 9),
                          child: ChoiceChip(
                              label: Text(e),
                              selected: filter == e,
                              onSelected: (_) => setState(() => filter = e),
                              showCheckmark: false)))
                      .toList())),
          const SizedBox(height: 22),
          ...shown.map((e) {
            final i = tips.indexOf(e);
            return Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: SoftCard(
                    child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Container(
                          padding: const EdgeInsets.all(13),
                          decoration: BoxDecoration(
                              color: e.$4.withValues(alpha: .1),
                              borderRadius: BorderRadius.circular(16)),
                          child: Icon(e.$3, color: e.$4)),
                      const SizedBox(width: 15),
                      Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                            Text(e.$1,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700)),
                            const SizedBox(height: 7),
                            Text(e.$2)
                          ])),
                      IconButton(
                          onPressed: () => setState(() => saved.contains(i)
                              ? saved.remove(i)
                              : saved.add(i)),
                          icon: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 220),
                              child: Icon(
                                  saved.contains(i)
                                      ? Icons.bookmark_rounded
                                      : Icons.bookmark_border_rounded,
                                  key: ValueKey(saved.contains(i)),
                                  color: saved.contains(i)
                                      ? AppTheme.primary
                                      : AppTheme.muted)))
                    ])));
          })
        ]));
  }
}

class ProfileScreen extends StatelessWidget {
  final bool modal;
  const ProfileScreen({super.key, this.modal = false});
  @override
  Widget build(BuildContext context) {
    final a = context.watch<AuthProvider>(), t = context.watch<ThemeProvider>();
    final name = a.name == 'Demo User' ? 'Pratiksha' : a.name;
    return AppPage(
        padding: EdgeInsets.fromLTRB(22, 18, 22, modal ? 28 : 120),
        child: ListView(children: [
          Text('Profile', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 20),
          Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.bottomCenter,
              children: [
                Container(
                    height: 150,
                    decoration: BoxDecoration(
                        gradient: AppTheme.gradient,
                        borderRadius: BorderRadius.circular(26)),
                    child: const Align(
                        alignment: Alignment.topRight,
                        child: Padding(
                            padding: EdgeInsets.all(20),
                            child: Icon(Icons.auto_awesome,
                                color: Colors.white54, size: 36)))),
                Transform.translate(
                    offset: const Offset(0, 48),
                    child: Container(
                        padding: const EdgeInsets.all(5),
                        decoration: const BoxDecoration(
                            color: Colors.white, shape: BoxShape.circle),
                        child: const CircleAvatar(
                            radius: 48,
                            backgroundColor: Color(0xFFEDE9FE),
                            child: Icon(Icons.person_rounded,
                                size: 50, color: AppTheme.primary))))
              ]),
          const SizedBox(height: 60),
          Center(
              child: Column(children: [
            Text(name, style: Theme.of(context).textTheme.titleLarge),
            Text(a.email),
            const SizedBox(height: 10),
            const Chip(
                avatar: Icon(Icons.workspace_premium_rounded,
                    size: 16, color: AppTheme.primary),
                label: Text('ResumeAI Pro'))
          ])),
          const SizedBox(height: 26),
          SoftCard(
              padding: EdgeInsets.zero,
              child: Column(children: [
                _setting(Icons.flag_outlined, 'Career Goal',
                    'Senior Product Designer'),
                SwitchListTile(
                    value: t.dark,
                    onChanged: t.setDark,
                    secondary: const Icon(Icons.dark_mode_outlined,
                        color: AppTheme.primary),
                    title: const Text('Dark Mode',
                        style: TextStyle(fontWeight: FontWeight.w600))),
                _setting(Icons.help_outline_rounded, 'Help', 'Support & FAQs'),
                _setting(Icons.shield_outlined, 'Privacy', 'Data preferences'),
                _setting(Icons.info_outline_rounded, 'About', 'Version 1.0.0')
              ])),
          const SizedBox(height: 14),
          SoftCard(
              padding: EdgeInsets.zero,
              child: ListTile(
                  leading: const Icon(Icons.logout_rounded,
                      color: Color(0xFFEF4444)),
                  title: const Text('Logout',
                      style: TextStyle(
                          color: Color(0xFFEF4444),
                          fontWeight: FontWeight.w700)),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () async {
                    await a.logout();
                    if (context.mounted)
                      Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const LoginScreen()),
                          (_) => false);
                  }))
        ]));
  }

  Widget _setting(IconData icon, String title, String subtitle) => ListTile(
      leading: Icon(icon, color: AppTheme.primary),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right_rounded, color: AppTheme.muted));
}
