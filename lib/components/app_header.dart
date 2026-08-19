import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

class AppHeader extends StatelessComponent {
  const AppHeader({super.key});

  @override
  Component build(BuildContext context) {
    return header(classes: 'text-center mb-4 mb-md-5', [
      h1(classes: 'app-title d-inline-flex align-items-center gap-2', [
        span(classes: 'app-title__icon', attributes: {'aria-hidden': 'true'}, [
          img(src: 'images/logo.webp', alt: '', width: 32, height: 32, attributes: {'decoding': 'async'}),
        ]),
        Component.text('Mission Control'),
      ]),
      div([
        button(
          type: ButtonType.button,
          classes: 'btn btn-link instructions-link p-0',
          attributes: {
            'data-bs-toggle': 'modal',
            'data-bs-target': '#instructionsModal',
          },
          [Component.text('How it works')],
        ),
      ]),
    ]);
  }
}
