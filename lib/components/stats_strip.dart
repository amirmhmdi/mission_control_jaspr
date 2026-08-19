import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

class StatsStrip extends StatelessComponent {
  final int doneCount;
  final int incompleteCount;

  const StatsStrip({
    super.key,
    required this.doneCount,
    required this.incompleteCount,
  });

  @override
  Component build(BuildContext context) {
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
                Component.text('$doneCount'),
              ]),
              p(classes: 'stat-card__label text-subtle small mb-0', [
                Component.text('Total Done'),
              ]),
            ]),
          ]),
          div(classes: 'col-6 col-sm-4 col-md-3', [
            div(classes: 'stat-card card bg-body-tertiary border-0 rounded-4 p-3', [
              p(id: 'stat-incomplete', classes: 'stat-card__value mb-0', [
                Component.text('$incompleteCount'),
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
