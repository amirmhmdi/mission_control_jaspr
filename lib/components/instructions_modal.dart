import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

class InstructionsModal extends StatelessComponent {
  const InstructionsModal({super.key});

  @override
  Component build(BuildContext context) {
    return div(
      id: 'instructionsModal',
      classes: 'modal fade',
      attributes: {
        'tabindex': '-1',
        'aria-hidden': 'true',
      },
      [
        div(
          classes: 'modal-dialog modal-dialog-centered',
          attributes: {
            'role': 'dialog',
            'aria-modal': 'true',
            'aria-labelledby': 'instructionsModalLabel',
          },
          [
            div(classes: 'modal-content', [
              div(classes: 'modal-header', [
                h2(id: 'instructionsModalLabel', classes: 'modal-title h5', [
                  Component.text('Mission Briefing'),
                ]),
                button(
                  type: ButtonType.button,
                  classes: 'btn-close btn-close-white',
                  attributes: {
                    'data-bs-dismiss': 'modal',
                    'aria-label': 'Close',
                  },
                  [],
                ),
              ]),
              div(classes: 'modal-body', [
                p([Component.text("Here's how a focus session works:")]),
                ol(classes: 'mb-3', [
                  li([
                    Component.text('Add your missions to the list, and mark one as '),
                    strong([Component.text('current')]),
                    Component.text('.'),
                  ]),
                  li([
                    Component.text('Press '),
                    strong([Component.text('Start')]),
                    Component.text(' to begin a 25-minute Pomodoro focus session.'),
                  ]),
                  li([
                    Component.text('When it ends, take a 5-minute '),
                    strong([Component.text('Short Break')]),
                    Component.text('.'),
                  ]),
                  li([
                    Component.text("After 4 Pomodoros, you'll get a longer 15-minute "),
                    strong([Component.text('Long Break')]),
                    Component.text('.'),
                  ]),
                  li([
                    Component.text('Check missions off as you complete them — your daily stats update automatically.'),
                  ]),
                ]),
                p(classes: 'text-subtle small mb-0', [
                  Component.text('Durations are adjustable any time under "Mission durations," and everything is saved automatically so you won\'t lose your progress on refresh.'),
                ]),
              ]),
              div(classes: 'modal-footer', [
                button(
                  type: ButtonType.button,
                  classes: 'btn btn-primary',
                  attributes: {'data-bs-dismiss': 'modal'},
                  [Component.text('Got it')],
                ),
              ]),
            ]),
          ],
        ),
      ],
    );
  }
}
