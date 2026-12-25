import 'package:graveyard/graveyard.dart';
import 'package:material_ui/material_ui.dart';

class PortalsGalleryPage extends StatelessWidget {
  const PortalsGalleryPage({super.key, required this.index});

  final int index;

  static const kinds = GyPortalKind.values;

  @override
  Widget build(BuildContext context) {
    return PortalDemo(kind: kinds[index.clamp(0, kinds.length - 1)]);
  }
}

class PortalDemo extends StatefulWidget {
  const PortalDemo({super.key, required this.kind});

  final GyPortalKind kind;

  @override
  State<PortalDemo> createState() => _PortalDemoState();
}

class _PortalDemoState extends State<PortalDemo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _scrub;
  bool _showB = false;
  bool _scrubbing = false;
  Offset _tap = const Offset(48, 48);
  Rect _cardRect = const Rect.fromLTWH(24, 24, 160, 96);

  @override
  void initState() {
    super.initState();
    _scrub = AnimationController(
      vsync: this,
      duration: GyPortalDefaults.duration,
      value: 0,
    );
  }

  @override
  void didUpdateWidget(PortalDemo oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.kind != widget.kind) {
      _showB = false;
      _scrubbing = false;
      _scrub.value = 0;
    }
  }

  @override
  void dispose() {
    _scrub.dispose();
    super.dispose();
  }

  Object get _origin {
    switch (widget.kind) {
      case GyPortalKind.genie:
      case GyPortalKind.liquidMetaball:
      case GyPortalKind.sharedHeroBlur:
        return _cardRect;
      case GyPortalKind.pixelateMorph:
      case GyPortalKind.pageCurl:
      case GyPortalKind.glassLensSweep:
        return Alignment.center;
      default:
        return _tap;
    }
  }

  Future<void> _replay() async {
    setState(() {
      _scrubbing = true;
      _showB = !_showB;
    });
    await _scrub.forward(from: 0);
    if (mounted) {
      setState(() => _scrubbing = false);
    }
  }

  void _openRoute(BuildContext buttonContext) {
    final rect = gyPortalRectOf(buttonContext) ?? _cardRect;
    Navigator.of(context).push(
      _routeFor(
        widget.kind,
        origin: widget.kind == GyPortalKind.genie ||
                widget.kind == GyPortalKind.liquidMetaball ||
                widget.kind == GyPortalKind.sharedHeroBlur
            ? rect
            : _tap,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = GyTheme.of(context);
    final colors = theme.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          _blurb(widget.kind),
          style: theme.typography.bodySmall,
        ),
        const SizedBox(height: 16),
        Expanded(
          child: GySquircleContainer(
            radius: 24,
            padding: EdgeInsets.zero,
            child: _scrubbing
                ? GyPortalTransition(
                    kind: widget.kind,
                    animation: _scrub,
                    curve: GyPortalDefaults.curveFor(widget.kind),
                    origin: _origin,
                    outgoing: _pane(
                      context,
                      title: _showB ? 'Vault A' : 'Vault B',
                      subtitle: 'Outgoing surface',
                      color: colors.surface,
                    ),
                    child: _pane(
                      context,
                      title: _showB ? 'Vault B' : 'Vault A',
                      subtitle: 'Incoming surface',
                      color: colors.raised,
                    ),
                  )
                : GestureDetector(
                    onTapDown: (details) {
                      setState(() {
                        _tap = details.localPosition;
                      });
                    },
                    child: GyPortalSwitcher(
                      kind: widget.kind,
                      origin: _origin,
                      child: KeyedSubtree(
                        key: ValueKey(_showB),
                        child: _pane(
                          context,
                          title: _showB ? 'Vault B' : 'Vault A',
                          subtitle: 'Tap to set origin, then swap or push',
                          color: _showB ? colors.raised : colors.surface,
                        ),
                      ),
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Text('Progress', style: theme.typography.label),
            Expanded(
              child: Slider(
                value: _scrub.value,
                onChanged: (value) {
                  setState(() {
                    _scrubbing = true;
                    _scrub.value = value;
                  });
                },
                onChangeEnd: (_) {
                  setState(() => _scrubbing = _scrub.value > 0 && _scrub.value < 1);
                },
              ),
            ),
            Text(
              _scrub.value.toStringAsFixed(2),
              style: theme.typography.helper,
            ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            GyButton(
              label: 'Swap views',
              onPressed: () => setState(() {
                _scrubbing = false;
                _showB = !_showB;
              }),
            ),
            GyButton(
              label: 'Replay',
              variant: GyButtonVariant.tonal,
              onPressed: _replay,
            ),
            Builder(
              builder: (buttonContext) {
                return GyButton(
                  label: 'Push route',
                  variant: GyButtonVariant.outlined,
                  onPressed: () {
                    final box =
                        buttonContext.findRenderObject() as RenderBox?;
                    if (box != null && box.hasSize) {
                      _cardRect = box.localToGlobal(Offset.zero) & box.size;
                    }
                    _openRoute(buttonContext);
                  },
                );
              },
            ),
          ],
        ),
      ],
    );
  }

  Widget _pane(
    BuildContext context, {
    required String title,
    required String subtitle,
    required Color color,
  }) {
    final theme = GyTheme.of(context);
    return ColoredBox(
      color: color,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(title, style: theme.typography.display),
            const SizedBox(height: 8),
            Text(subtitle, style: theme.typography.bodySmall),
          ],
        ),
      ),
    );
  }
}

GyPortalRoute<void> _routeFor(GyPortalKind kind, {Object? origin}) {
  final WidgetBuilder builder = (context) {
    final theme = GyTheme.of(context);
    return Scaffold(
      backgroundColor: theme.colors.canvas,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GyIconButton(
                icon: Icons.arrow_back,
                onPressed: () => Navigator.pop(context),
              ),
              const SizedBox(height: 24),
              Text('Portal detail', style: theme.typography.display),
              const SizedBox(height: 8),
              Text(
                'This page arrived through ${kind.name}.',
                style: theme.typography.bodySmall,
              ),
              const SizedBox(height: 24),
              GyCard(
                child: Text(
                  'Squircle detail surface for the shared hero and genie portals.',
                  style: theme.typography.body,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  };

  switch (kind) {
    case GyPortalKind.liquidRipple:
      return GyPortalRoute.liquidRipple(builder: builder, origin: origin);
    case GyPortalKind.circularInk:
      return GyPortalRoute.circularInk(builder: builder, origin: origin);
    case GyPortalKind.burnDissolve:
      return GyPortalRoute.burnDissolve(builder: builder, origin: origin);
    case GyPortalKind.pixelateMorph:
      return GyPortalRoute.pixelateMorph(builder: builder);
    case GyPortalKind.genie:
      return GyPortalRoute.genie(builder: builder, origin: origin);
    case GyPortalKind.liquidMetaball:
      return GyPortalRoute.liquidMetaball(builder: builder, origin: origin);
    case GyPortalKind.pageCurl:
      return GyPortalRoute.pageCurl(builder: builder);
    case GyPortalKind.particleDisintegration:
      return GyPortalRoute.particleDisintegration(
        builder: builder,
        origin: origin,
      );
    case GyPortalKind.glassLensSweep:
      return GyPortalRoute.glassLensSweep(builder: builder);
    case GyPortalKind.sharedHeroBlur:
      return GyPortalRoute.sharedHeroBlur(builder: builder, origin: origin);
  }
}

String _blurb(GyPortalKind kind) {
  switch (kind) {
    case GyPortalKind.liquidRipple:
      return 'A water ripple spreads from the tap origin, refracting the wave crest and revealing the next surface.';
    case GyPortalKind.circularInk:
      return 'A circle with a wobbly organic ink edge grows from the origin to reveal the next surface.';
    case GyPortalKind.burnDissolve:
      return 'The outgoing surface breaks up through procedural noise with a spectral ember edge.';
    case GyPortalKind.pixelateMorph:
      return 'The outgoing surface quantizes into chunky pixels, swaps at peak pixelation, then sharpens.';
    case GyPortalKind.genie:
      return 'The sheet squeezes along curved rails into the tapped button rect, then reverses cleanly.';
    case GyPortalKind.liquidMetaball:
      return 'A pill melts into a gooey blob and morphs into the destination squircle.';
    case GyPortalKind.pageCurl:
      return 'The surface peels back like paper with curl shading, a highlight, and a cast shadow.';
    case GyPortalKind.particleDisintegration:
      return 'The surface fractures into drifting dust that fades away to reveal the next view.';
    case GyPortalKind.glassLensSweep:
      return 'A refracting band of frosted chromatic glass sweeps across and swaps what sits behind it.';
    case GyPortalKind.sharedHeroBlur:
      return 'A squircle card grows into the detail page while the background blurs and dims.';
  }
}
