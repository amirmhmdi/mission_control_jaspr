import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import 'components/app_footer.dart';
import 'components/app_header.dart';
import 'components/instructions_modal.dart';
import 'components/missions_panel.dart';
import 'components/stats_strip.dart';
import 'components/timer_panel.dart';

class App extends StatefulComponent {
  const App({super.key});

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  int _doneCount = 0;
  int _incompleteCount = 0;

  void _handleMissionsChanged(int done, int incomplete) {
    setState(() {
      _doneCount = done;
      _incompleteCount = incomplete;
    });
  }

  @override
  Component build(BuildContext context) {
    return div(classes: 'container app-shell py-4 py-md-5', [
      const AppHeader(),
      main_(classes: 'row g-4', [
        const TimerPanel(),
        MissionsPanel(onMissionsChanged: _handleMissionsChanged),
        StatsStrip(doneCount: _doneCount, incompleteCount: _incompleteCount),
      ]),
      const AppFooter(),
      const InstructionsModal(),
    ]);
  }
}
