import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import 'components/app_footer.dart';
import 'components/app_header.dart';
import 'components/instructions_modal.dart';
import 'components/missions_panel.dart';
import 'components/stats_strip.dart';
import 'components/timer_panel.dart';

class App extends StatelessComponent {
  const App({super.key});

  @override
  Component build(BuildContext context) {
    return div(classes: 'container app-shell py-4 py-md-5', [
      const AppHeader(),
      main_(classes: 'row g-4', [
        const TimerPanel(),
        const MissionsPanel(),
        const StatsStrip(),
      ]),
      const AppFooter(),
      const InstructionsModal(),
    ]);
  }
}
