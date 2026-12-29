import 'package:cyrodracs_frontend/core.dart' as core;
import 'package:cyrodracs_frontend/widgets.dart';
import 'package:flutter/material.dart';

/// The renderer playground (renderables.md RN11 phase 1b-7, RN14.9): the
/// first place that draws the stored renderer trees. Pick a stored renderer
/// (those stored as trees), a real record of its entity type and a context
/// (page, cell, plain); the server's render query draws it, and the page
/// shows the drawn result and its plain text.
///
/// Test IDs: `playground.renderer`, `playground.record` (selects, as wide
/// as their place: a long record text ends in "…"),
/// `playground.context` (radio group), `playground.drawn`,
/// `playground.plain`, `playground.error`.
class RendererPlayground extends StatefulWidget {
  /// The playground on [query]; [initialRenderer] is picked first when it
  /// is stored.
  const RendererPlayground({super.key, this.query = const RenderQuery(), this.initialRenderer = 'contactCard'});

  /// Asks the server (a test passes its own).
  final RenderQuery query;

  /// The renderer shown first.
  final String initialRenderer;

  /// The most records offered in the record select.
  static const recordLimit = 100;

  @override
  State<RendererPlayground> createState() => _RendererPlaygroundState();
}

class _RendererPlaygroundState extends State<RendererPlayground> {
  List<core.RendererSummary> _renderers = const [];
  core.RenderedRecordPage _records = const core.RenderedRecordPage(items: [], totalCount: 0);
  String? _renderer;
  int? _recordId;
  final _context = core.ValueModel<String?>(core.RenderContext.page.name);
  core.RenderedRecord? _drawn;
  String? _error;
  bool _loading = true;
  int _seq = 0;

  @override
  void initState() {
    super.initState();
    _context.addListener(_render);
    _loadRenderers();
  }

  core.RenderContext get _ctx => core.RenderContext.values.byName(_context.value ?? 'page');

  /// A record in the select: its id and its plain string (one line, cut with "…" when long).
  static String _label(core.RenderedRecord r) => r.value.plain.isEmpty ? '#${r.recordId}' : '#${r.recordId} ${r.value.plain}';

  Future<void> _loadRenderers() async {
    try {
      final all = await widget.query.renderers();
      if (!mounted) return;
      final trees = [for (final r in all) if (r.hasTree) r];
      final first = trees.any((r) => r.code == widget.initialRenderer)
          ? widget.initialRenderer
          : (trees.isEmpty ? null : trees.first.code);
      setState(() {
        _renderers = trees;
        _renderer = first;
        if (first == null) _loading = false;
      });
      _loadRecords();
    } catch (e) {
      _failed(e);
    }
  }

  Future<void> _loadRecords() async {
    final renderer = _renderer;
    if (renderer == null) return;
    final seq = ++_seq;
    setState(() {
      _loading = true;
      _drawn = null;
      _error = null;
    });
    try {
      final page = await widget.query.list(renderer: renderer, size: RendererPlayground.recordLimit);
      if (!mounted || seq != _seq) return;
      final first = page.items.isEmpty ? null : page.items.first.recordId;
      setState(() {
        _records = page;
        _recordId = first;
        if (first == null) _loading = false;
      });
      _render();
    } catch (e) {
      _failed(e);
    }
  }

  Future<void> _render() async {
    final renderer = _renderer;
    final id = _recordId;
    if (renderer == null || id == null) return;
    final seq = ++_seq;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final drawn = await widget.query.render(renderer: renderer, recordId: id, context: _ctx);
      if (!mounted || seq != _seq) return;
      setState(() {
        _drawn = drawn;
        _loading = false;
      });
    } catch (e) {
      _failed(e);
    }
  }

  void _failed(Object e) {
    if (!mounted) return;
    setState(() {
      _error = '$e'.replaceFirst('Exception: ', '');
      _loading = false;
    });
  }

  @override
  void dispose() {
    _context.removeListener(_render);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final shown = _records.items.length;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Draws a stored renderer for a record of its entity type, in a context.',
              style: TextStyle(color: theme.colorScheme.onSurfaceVariant)),
          const SizedBox(height: 16),
          Wrap(
            spacing: 16,
            runSpacing: 16,
            crossAxisAlignment: WrapCrossAlignment.start,
            children: [
              SizedBox(
                width: 260,
                child: testId(
                    'playground.renderer',
                    _select<String>(
                      key: ValueKey('renderers:${_renderers.length}'),
                      label: 'Renderer',
                      value: _renderer,
                      options: {for (final r in _renderers) r.code: r.code},
                      onChanged: (code) {
                        setState(() => _renderer = code);
                        _loadRecords();
                      },
                    )),
              ),
              SizedBox(
                width: 360,
                child: testId(
                    'playground.record',
                    _select<int>(
                      key: ValueKey('records:$_renderer:$shown'),
                      label: _records.totalCount > shown ? 'Record (first $shown of ${_records.totalCount})' : 'Record',
                      value: _recordId,
                      options: {for (final r in _records.items) r.recordId: _label(r)},
                      onChanged: (id) {
                        setState(() => _recordId = id);
                        _render();
                      },
                    )),
              ),
              SizedBox(
                width: 160,
                child: testId(
                    'playground.context',
                    RadioGroupField(
                      model: _context,
                      label: const core.Text.literal('Context'),
                      options: [for (final c in core.RenderContext.values.reversed) c.name],
                    )),
              ),
            ],
          ),
          const SizedBox(height: 24),
          if (_error != null)
            testId('playground.error', Text(_error!, style: TextStyle(color: theme.colorScheme.error)))
          else ...[
            Row(children: [
              Text('Drawn', style: theme.textTheme.titleSmall),
              if (_loading) ...[
                const SizedBox(width: 12),
                const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2)),
              ],
            ]),
            const SizedBox(height: 8),
            testId('playground.drawn', _frame(theme)),
            const SizedBox(height: 24),
            Text('Plain text', style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            testId('playground.plain', Text(_drawn?.value.plain ?? '')),
          ],
        ],
      ),
    );
  }

  /// A select in the look of the form's selects (a [DropdownButtonFormField]
  /// with the label above), as wide as its place: long entries end in "…".
  Widget _select<T>(
      {required Key key,
      required String label,
      required T? value,
      required Map<T, String> options,
      required ValueChanged<T?> onChanged}) {
    return DropdownButtonFormField<T>(
      key: key,
      initialValue: value,
      isExpanded: true,
      decoration: InputDecoration(labelText: label),
      items: [
        for (final e in options.entries)
          DropdownMenuItem<T>(value: e.key, child: Text(e.value, overflow: TextOverflow.ellipsis, maxLines: 1)),
      ],
      onChanged: onChanged,
    );
  }

  /// The drawn record: in context cell in a box of a list cell's size (one
  /// line, 44 px high), else in a card of a detail view's width.
  Widget _frame(ThemeData theme) {
    final drawn = _drawn;
    final border = Border.all(color: theme.colorScheme.outlineVariant);
    final ctx = drawn?.context ?? _ctx;
    final view = drawn == null
        ? const SizedBox.shrink()
        : RenderedView(drawn.value, key: ValueKey('drawn:${drawn.renderer}:${drawn.recordId}:${ctx.name}'), context: ctx);
    if (ctx == core.RenderContext.cell) {
      return Container(
        width: 360,
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        alignment: Alignment.centerLeft,
        decoration: BoxDecoration(border: border),
        child: view,
      );
    }
    return Container(
      constraints: const BoxConstraints(maxWidth: 640),
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(border: border, borderRadius: BorderRadius.circular(8)),
      child: view,
    );
  }
}
