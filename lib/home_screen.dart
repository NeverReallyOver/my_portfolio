import 'package:flutter/material.dart';
import 'package:my_portfolio/theme.dart';
import 'package:my_portfolio/widgets/apps_section.dart';
import 'package:my_portfolio/widgets/common.dart';
import 'package:my_portfolio/widgets/glide_scroll.dart';
import 'package:my_portfolio/widgets/hero_section.dart';
import 'package:my_portfolio/widgets/mynt_section.dart';
import 'package:my_portfolio/widgets/other_work_section.dart';
import 'package:my_portfolio/widgets/profile_sections.dart';
import 'package:my_portfolio/widgets/project_form.dart';
import 'package:my_portfolio/widgets/scroll_scenes.dart';
import 'package:my_portfolio/widgets/statement_section.dart';
import 'package:my_portfolio/widgets/stutter_section.dart';
import 'package:my_portfolio/widgets/top_bar.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _scroll = GlideController();
  final _heroKey = GlobalKey();
  final _apps = GlobalKey<AppsSectionState>();
  late final _keys = {
    'Work': _apps,
    'Services': GlobalKey(),
    'Experience': GlobalKey(),
    'Contact': GlobalKey(),
  };
  bool _overHero = true;

  @override
  void initState() {
    super.initState();
    // A link ending in ?project opens the project form directly, for sharing
    // with prospective clients.
    if (Uri.base.queryParameters.containsKey('project')) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) showProjectForm(context);
      });
    }
    _scroll.addListener(_onScroll);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    WidgetsBinding.instance.addPostFrameCallback((_) => _onScroll());
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!mounted) return;
    // The bar lifts off the page as soon as something could slide under it.
    final overHero = _scroll.offset < 24;
    if (overHero != _overHero) setState(() => _overHero = overHero);
  }

  void _goTo(String section) {
    final target = section == 'top' ? _heroKey : _keys[section];
    final ctx = target?.currentContext;
    if (ctx == null) return;
    Scrollable.ensureVisible(ctx,
        duration: motion(context, 700), curve: Curves.easeInOutCubic);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Listener(
              onPointerSignal: (event) => _scroll.onPointerSignal(event,
                  still: MediaQuery.disableAnimationsOf(context)),
              child: SingleChildScrollView(
                controller: _scroll,
                child: Column(
                  children: [
                    Recede(
                      key: _heroKey,
                      behind: Palette.ink,
                      child: HeroSection(
                          onSeeWork: () => _goTo('Work'),
                          onSeeApp: (app) => _apps.currentState?.show(app)),
                    ),
                    // Sharing one ground keeps a seam from showing between them.
                    ColoredBox(
                      color: Palette.ink,
                      child: Column(children: [
                        const StatementSection(),
                        ExpandingSection(
                          behind: Palette.ink,
                          child: AppsSection(key: _apps),
                        ),
                      ]),
                    ),
                    const RepaintBoundary(child: MyntSection()),
                    const RepaintBoundary(child: StutterSection()),
                    const ExpandingSection(
                        behind: Palette.white, child: OtherWorkSection()),
                    RepaintBoundary(
                        child: ServicesSection(key: _keys['Services'])),
                    RepaintBoundary(
                        child: ExperienceSection(key: _keys['Experience'])),
                    ExpandingSection(
                        behind: Palette.white,
                        child: ContactSection(key: _keys['Contact'])),
                  ],
                ),
              )),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: RepaintBoundary(
                child: TopBar(
              overHero: _overHero,
              sections: _keys.keys.toList(),
              onNavigate: _goTo,
              onStartProject: () => showProjectForm(context),
            )),
          ),
        ],
      ),
    );
  }
}
