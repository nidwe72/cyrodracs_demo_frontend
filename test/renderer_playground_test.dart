// The renderer playground (renderables.md phase 1b-7) on a fake render
// query: it offers the renderers stored as trees, starts with contactCard
// and its first record in context page, draws the tree and shows the plain
// text; another context or record is drawn again.
import 'package:cyrodracs_demo_frontend/main.dart';
import 'package:cyrodracs_demo_frontend/renderer_playground.dart';
import 'package:cyrodracs_frontend/core.dart' as core;
import 'package:cyrodracs_frontend/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeRenderQuery extends RenderQuery {
  final calls = <String>[];

  @override
  Future<List<core.RendererSummary>> renderers() async => const [
        core.RendererSummary(code: 'contactName', entityType: 'CONTACT', hasTree: true),
        core.RendererSummary(code: 'templateOnly', entityType: 'CONTACT'),
        core.RendererSummary(code: 'contactCard', entityType: 'CONTACT', hasTree: true),
      ];

  @override
  Future<core.RenderedRecordPage> list(
      {required String renderer, core.RenderContext context = core.RenderContext.plain, int page = 0, int size = 20}) async {
    calls.add('list $renderer $size');
    return core.RenderedRecordPage(totalCount: 2, items: [
      for (final (id, name) in [(1, 'Austrian Chess Federation'), (3, 'Chess Club Graz')])
        core.RenderedRecord(
            renderer: renderer, recordId: id, context: context, value: core.RenderedValue(name)),
    ]);
  }

  @override
  Future<core.RenderedRecord?> render(
      {required String renderer,
      required int recordId,
      core.RenderContext context = core.RenderContext.page,
      bool trace = false}) async {
    calls.add('render $renderer $recordId ${context.name}');
    final name = recordId == 1 ? 'Austrian Chess Federation' : 'Chess Club Graz';
    return core.RenderedRecord(
        renderer: renderer,
        recordId: recordId,
        context: context,
        value: core.RenderedValue.fromJson({
          'plain': '$name · Partner',
          'filled': {
            'v': 1,
            'kind': 'EntityRenderer',
            'code': renderer,
            'children': [
              name,
              {'kind': 'Chip', 'code': 'tag', 'tone': 'NEUTRAL', 'children': ['Partner']},
            ],
          },
        }));
  }
}

void main() {
  testWidgets('draws contactCard for its first record in page, then in cell and for another record', (tester) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final query = FakeRenderQuery();
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: RendererPlayground(query: query))));
    await tester.pumpAndSettle();

    expect(query.calls, ['list contactCard 100', 'render contactCard 1 page']);
    expect(find.text('contactCard'), findsOneWidget, reason: 'the initial renderer is picked');
    expect(find.text('#1 Austrian Chess Federation'), findsOneWidget, reason: 'its first record');
    expect(find.descendant(of: find.byType(RenderedView), matching: find.text('Partner')), findsOneWidget,
        reason: 'the tree is drawn: the chip');
    expect(find.text('Austrian Chess Federation · Partner'), findsOneWidget, reason: 'the plain text');

    await tester.tap(find.text('cell'));
    await tester.pumpAndSettle();
    expect(query.calls.last, 'render contactCard 1 cell');
    expect(tester.getSize(find.ancestor(of: find.byType(RenderedView), matching: find.byType(Container)).first).height, 44,
        reason: 'a cell is drawn in a box of a cell\'s height');

    await tester.tap(find.text('#1 Austrian Chess Federation'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('#3 Chess Club Graz').last);
    await tester.pumpAndSettle();
    expect(query.calls.last, 'render contactCard 3 cell');
    expect(find.text('Chess Club Graz · Partner'), findsOneWidget);

    await tester.tap(find.text('contactCard'));
    await tester.pumpAndSettle();
    expect(find.text('templateOnly'), findsNothing, reason: 'only renderers stored as trees');
    await tester.tap(find.text('contactName').last);
    await tester.pumpAndSettle();
    expect(query.calls.sublist(query.calls.length - 2), ['list contactName 100', 'render contactName 1 cell']);
  });

  test('the demo adds the playground to the menu', () {
    expect([for (final p in demoPages) '${p.code} ${p.label}'], ['rendererPlayground Renderer playground']);
  });
}
