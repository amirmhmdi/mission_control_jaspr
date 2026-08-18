import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import 'embedded_counter.dart';

class Counter extends StatefulComponent {
  const Counter({super.key});

  @override
  State<Counter> createState() => CounterState();
}

class CounterState extends State<Counter> {
  int count = 0;

  @override
  Component build(BuildContext context) {
    return div([
      div(classes: 'counter', [
        button(
          onClick: () {
            setState(() => count--);
          },
          [Component.text('-')],
        ),
        span([Component.text('$count')]),
        button(
          onClick: () {
            setState(() => count++);
          },
          [Component.text('+')],
        ),
      ]),
      EmbeddedCounter(
        count: count,
        onChange: (value) {
          setState(() => count = value);
        },
      ),
    ]);
  }
}
