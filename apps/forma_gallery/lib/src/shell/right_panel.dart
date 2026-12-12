import 'package:forma_gallery/src/controls/controls_panel.dart';
import 'package:forma_gallery/src/docs/docs_view.dart';
import 'package:forma_gallery/src/knobs/knobs_controller.dart';
import 'package:forma_gallery/src/model/component_docs.dart';
import 'package:material_ui/material_ui.dart';

/// Right-hand inspector with two tabs: live "Controls" and "Docs".
class RightPanel extends StatelessWidget {
  /// Creates the inspector for [controller] and [docs].
  const new({required this.controller, required this.docs, super.key});

  /// The knob controller backing the Controls tab.
  final KnobsController controller;

  /// The component docs backing the Docs tab.
  final ComponentDocs? docs;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Material(
        color: Theme.of(context).colorScheme.surface,
        child: Column(
          children: [
            const SafeArea(
              bottom: false,
              left: false,
              child: TabBar(
                tabs: [
                  Tab(text: 'Controls'),
                  Tab(text: 'Docs'),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  ControlsPanel(controller: controller),
                  DocsView(docs: docs),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
