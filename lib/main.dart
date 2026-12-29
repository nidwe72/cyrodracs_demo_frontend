import 'package:cyrodracs_frontend/core.dart' show plainDisplay;
import 'package:cyrodracs_frontend/cyrodracs_frontend.dart';
import 'package:cyrodracs_frontend/widgets.dart' show StatusDotWidget;

import 'renderer_playground.dart';

/// Shown in the tab and the app bar until the backend answers with the
/// configured name (`cyrodracs.app.name`), and when it cannot be reached.
const fallbackName = 'cyrodracs demo';

/// The text of a status dot: a yes/no value as "active" or "inactive", any
/// other value as the library shows it.
String activeText(Object? value) => switch (value) {
      true => 'active',
      false => 'inactive',
      _ => plainDisplay(value),
    };

/// The demo's entries in the library's widget registry (widgetLibrary.md
/// WG12.2, T0 WBR2; experimental until 1.0): status dots (in the form
/// "Contact overview": `active`) say "active" or "inactive" instead of
/// true or false. Everything else is drawn by the library's built-ins.
final demoWidgets = WidgetRegistry(elements: {
  'statusDot': (r) => StatusDotWidget(
        model: r.model,
        renderer: activeText,
        tone: r.tone,
        label: r.label,
        testIdBase: r.testIdBase,
      ),
});

/// The demo's own screens below the configured views: the renderer
/// playground (renderables.md phase 1b-7), the first place that draws the
/// stored renderer trees.
final demoPages = [
  AppPage(code: 'rendererPlayground', label: 'Renderer playground', builder: (_) => const RendererPlayground()),
];

void main() => runCyrodracsApp(fallbackName: fallbackName, widgets: demoWidgets, pages: demoPages);
