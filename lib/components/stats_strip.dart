import 'dart:async';
import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../bloc/missions/missions_bloc.dart';
import '../injection.dart';

class StatsStrip extends StatefulComponent {
  const StatsStrip({super.key});

  @override
  State<StatsStrip> createState() => _StatsStripState();
}

class _StatsStripState extends State<StatsStrip> {
  late final MissionsBloc _missionsBloc;
  StreamSubscription? _sub;

  @override
  void initState() {
    super.initState();
    _missionsBloc = getIt<MissionsBloc>();
    _sub = _missionsBloc.stream.listen((_) {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Component build(BuildContext context) {
    final state = _missionsBloc.state;

    return div(classes: 'col-12', [
      section(classes: 'stats-strip text-center pt-2', attributes: {'aria-labelledby': 'stats-heading'}, [
        p(classes: 'stats-strip__tagline text-subtle mb-4', [
          Component.text('One small step today.'),
          br(),
          Component.text('One giant leap tomorrow.'),
        ]),
        h2(id: 'stats-heading', classes: 'h5 mb-3', [
          Component.text('Mission Stats:'),
        ]),
        div(classes: 'row justify-content-center g-3', [
          div(classes: 'col-6 col-sm-4 col-md-3', [
            div(classes: 'stat-card card bg-body-tertiary border-0 rounded-4 p-3', [
              p(id: 'stat-done', classes: 'stat-card__value mb-0', [
                Component.text('${state.doneCount}'),
              ]),
              p(classes: 'stat-card__label text-subtle small mb-0', [
                Component.text('Total Done'),
              ]),
            ]),
          ]),
          div(classes: 'col-6 col-sm-4 col-md-3', [
            div(classes: 'stat-card card bg-body-tertiary border-0 rounded-4 p-3', [
              p(id: 'stat-incomplete', classes: 'stat-card__value mb-0', [
                Component.text('${state.incompleteCount}'),
              ]),
              p(classes: 'stat-card__label text-subtle small mb-0', [
                Component.text('Missions Incomplete'),
              ]),
            ]),
          ]),
        ]),
      ]),
    ]);
  }
}
