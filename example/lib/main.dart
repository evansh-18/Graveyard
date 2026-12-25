import 'package:graveyard/graveyard.dart';
import 'package:material_ui/material_ui.dart';

import 'portraits.dart';
import 'portals_gallery.dart';
import 'wraiths_gallery.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GyBorderBeam.precache();
  await gyPrecachePortals();
  runApp(const GraveyardGalleryApp());
}

class GraveyardGalleryApp extends StatelessWidget {
  const GraveyardGalleryApp({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = GyThemeData.dark();
    return GyTheme(
      data: theme,
      child: MaterialApp(
        title: 'Graveyard UI',
        debugShowCheckedModeBanner: false,
        theme: theme.toThemeData(),
        home: const GalleryHome(),
      ),
    );
  }
}

class GalleryHome extends StatefulWidget {
  const GalleryHome({super.key});

  @override
  State<GalleryHome> createState() => _GalleryHomeState();
}

enum _GalleryCategory { relics, wraiths, portals }

class _GalleryHomeState extends State<GalleryHome> {
  int _index = 0;
  _GalleryCategory _category = _GalleryCategory.relics;
  String _filter = 'All';
  bool _cardSelected = true;
  String _bio = '';
  final _email = TextEditingController(text: 'devansh@graveyard.dev');
  final _search = TextEditingController(text: 'squircle');
  final _password = TextEditingController(text: 'graveyard');
  final _username = TextEditingController(text: 'grave yard');

  static const _relicPages = [
    ('01', 'Squircle Container', 'GySquircleContainer'),
    ('02', 'Button', 'GyButton'),
    ('03', 'Icon Button', 'GyIconButton'),
    ('04', 'Card', 'GyCard'),
    ('05', 'Text Field', 'GyTextField'),
    ('06', 'Badge', 'GyBadge'),
    ('07', 'Avatar', 'GyAvatar'),
    ('08', 'Chip', 'GyChip'),
    ('09', 'Divider', 'GyDivider'),
    ('10', 'List Tile', 'GyListTile'),
  ];

  static const _wraithPages = [
    ('01', 'Animated Counter', 'GyAnimatedCounter'),
    ('02', 'Pressable', 'GyPressable'),
    ('03', 'Animated Button', 'GyAnimatedButton'),
    ('04', 'Segmented Control', 'GySegmentedControl'),
    ('05', 'Spring Switch', 'GySpringSwitch'),
    ('06', 'Expandable', 'GyExpandable'),
    ('07', 'Tilt Card', 'GyTiltCard'),
    ('08', 'Dynamic Toast', 'GyDynamicToast'),
    ('09', 'Staggered List', 'GyStaggeredList'),
    ('10', 'Skeleton & Loaders', 'GySkeleton'),
    ('11', 'Border Beam', 'GyBorderBeam'),
  ];

  static const _portalPages = [
    ('01', 'Liquid Ripple', 'GyLiquidRippleTransition'),
    ('02', 'Circular Ink', 'GyCircularInkTransition'),
    ('03', 'Burn Dissolve', 'GyBurnDissolveTransition'),
    ('04', 'Pixelate Morph', 'GyPixelateMorphTransition'),
    ('05', 'Genie', 'GyGenieTransition'),
    ('06', 'Liquid Metaball', 'GyLiquidMetaballTransition'),
    ('07', 'Page Curl', 'GyPageCurlTransition'),
    ('08', 'Particle Disintegration', 'GyParticleDisintegrationTransition'),
    ('09', 'Glass Lens Sweep', 'GyGlassLensSweepTransition'),
    ('10', 'Shared Hero Blur', 'GySharedHeroBlurTransition'),
  ];

  List<(String, String, String)> get _pages {
    switch (_category) {
      case _GalleryCategory.wraiths:
        return _wraithPages;
      case _GalleryCategory.portals:
        return _portalPages;
      case _GalleryCategory.relics:
        return _relicPages;
    }
  }

  @override
  void dispose() {
    _email.dispose();
    _search.dispose();
    _password.dispose();
    _username.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = GyTheme.of(context);
    final colors = theme.colors;
    final page = _pages[_index];

    return Scaffold(
      backgroundColor: colors.canvas,
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(0.7, -1.1),
            radius: 1.1,
            colors: [colors.accent.withValues(alpha: 0.07), colors.canvas],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(28, 22, 28, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      width: 14,
                      height: 16,
                      decoration: BoxDecoration(
                        color: colors.accent,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(7),
                          bottom: Radius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'GRAVEYARD',
                      style: theme.typography.overline.copyWith(
                        color: colors.text,
                        letterSpacing: 1.6,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text('·', style: TextStyle(color: colors.textSecondary)),
                    const SizedBox(width: 10),
                    Text(
                      '${page.$1} / ${_pages.length.toString().padLeft(2, '0')}',
                      style: theme.typography.overline.copyWith(
                        color: colors.accentLight,
                      ),
                    ),
                    const Spacer(),
                    GyChip(
                      label: 'Relics',
                      selected: _category == _GalleryCategory.relics,
                      onSelected: (_) => setState(() {
                        _category = _GalleryCategory.relics;
                        _index = 0;
                      }),
                    ),
                    const SizedBox(width: 8),
                    GyChip(
                      label: 'Wraiths',
                      selected: _category == _GalleryCategory.wraiths,
                      onSelected: (_) => setState(() {
                        _category = _GalleryCategory.wraiths;
                        _index = 0;
                      }),
                    ),
                    const SizedBox(width: 8),
                    GyChip(
                      label: 'Portals',
                      selected: _category == _GalleryCategory.portals,
                      onSelected: (_) => setState(() {
                        _category = _GalleryCategory.portals;
                        _index = 0;
                      }),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 16,
                  runSpacing: 8,
                  children: [
                    Text(page.$2, style: theme.typography.display),
                    GySquircleContainer(
                      radius: 8,
                      color: colors.accentTint,
                      border: BorderSide(color: colors.accentBorder),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      child: Text(
                        page.$3,
                        style: theme.typography.body.copyWith(
                          color: colors.accentLight,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(
                        width: 196,
                        child: GySquircleContainer(
                          radius: 22,
                          padding: const EdgeInsets.all(10),
                          child: ListView.builder(
                            itemCount: _pages.length,
                            itemBuilder: (context, i) {
                              final selected = i == _index;
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 4),
                                child: GyListTile(
                                  dense: true,
                                  selected: selected,
                                  title: _pages[i].$2,
                                  onTap: () => setState(() => _index = i),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: GySquircleContainer(
                          radius: 28,
                          color: colors.surface,
                          padding: const EdgeInsets.all(24),
                          child: _buildPage(),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPage() {
    if (_category == _GalleryCategory.wraiths) {
      return WraithsGalleryPage(index: _index);
    }
    if (_category == _GalleryCategory.portals) {
      return PortalsGalleryPage(index: _index);
    }
    switch (_index) {
      case 0:
        return const _SquirclePage();
      case 1:
        return const _ButtonPage();
      case 2:
        return const _IconButtonPage();
      case 3:
        return _CardPage(
          selected: _cardSelected,
          onToggle: () => setState(() => _cardSelected = !_cardSelected),
        );
      case 4:
        return _TextFieldPage(
          email: _email,
          search: _search,
          password: _password,
          username: _username,
          bio: _bio,
          onBio: (value) => setState(() => _bio = value),
        );
      case 5:
        return const _BadgePage();
      case 6:
        return const _AvatarPage();
      case 7:
        return _ChipPage(
          filter: _filter,
          onFilter: (value) => setState(() => _filter = value),
        );
      case 8:
        return const _DividerPage();
      default:
        return const _ListTilePage();
    }
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: GyTheme.of(context).typography.overline,
    );
  }
}

class _SquirclePage extends StatelessWidget {
  const _SquirclePage();

  @override
  Widget build(BuildContext context) {
    final theme = GyTheme.of(context);
    Widget tile(Widget child, String label, GySquircleContainer box) {
      return Column(children: [box, const SizedBox(height: 12), _Label(label)]);
    }

    Widget caption(String title, String subtitle) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(title, style: theme.typography.title.copyWith(fontSize: 24)),
          const SizedBox(height: 4),
          Text(subtitle, style: theme.typography.helper),
        ],
      );
    }

    return SingleChildScrollView(
      child: Column(
        children: [
          Wrap(
            spacing: 18,
            runSpacing: 18,
            alignment: WrapAlignment.spaceBetween,
            children: [
              tile(
                const SizedBox(),
                'solid surface',
                GySquircleContainer.solid(
                  width: 160,
                  height: 160,
                  alignment: Alignment.center,
                  child: caption('Surface', 'solid fill'),
                ),
              ),
              tile(
                const SizedBox(),
                'subtle gradient',
                GySquircleContainer.gradient(
                  width: 160,
                  height: 160,
                  alignment: Alignment.center,
                  child: caption('Gradient', 'subtle depth'),
                ),
              ),
              tile(
                const SizedBox(),
                'bordered',
                GySquircleContainer.bordered(
                  width: 160,
                  height: 160,
                  alignment: Alignment.center,
                  child: caption('Bordered', '1px hairline'),
                ),
              ),
              tile(
                const SizedBox(),
                'elevated shadow',
                GySquircleContainer.elevated(
                  width: 160,
                  height: 160,
                  alignment: Alignment.center,
                  child: caption('Elevated', 'soft shadow'),
                ),
              ),
              tile(
                const SizedBox(),
                'clipped image child',
                const GySquircleContainer(
                  width: 160,
                  height: 160,
                  padding: EdgeInsets.zero,
                  child: GyNightScene(),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Wrap(
            spacing: 18,
            runSpacing: 18,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: 320,
                child: GySquircleContainer(
                  height: 64,
                  color: theme.colors.raised,
                  padding: const EdgeInsets.symmetric(horizontal: 22),
                  child: Row(
                    children: [
                      Icon(
                        Icons.bolt,
                        color: theme.colors.accentLight,
                        size: 20,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Any child works',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.typography.titleSmall,
                            ),
                            Text(
                              'icon + text row inside a squircle',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.typography.helper,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              GySquircleContainer(
                width: 64,
                height: 64,
                radius: 24,
                color: theme.colors.accentTint,
                border: BorderSide(color: theme.colors.accentBorder),
                alignment: Alignment.center,
                child: Icon(
                  Icons.favorite_border,
                  color: theme.colors.accentLight,
                ),
              ),
              GySquircleContainer(
                width: 120,
                height: 64,
                radius: 32,
                color: theme.colors.accent,
                border: BorderSide.none,
                alignment: Alignment.center,
                child: Text(
                  'Pill-like',
                  style: theme.typography.titleSmall.copyWith(
                    color: theme.colors.onAccent,
                  ),
                ),
              ),
              GySquircleContainer(
                width: 150,
                height: 64,
                radius: 14,
                alignment: Alignment.center,
                child: Text('small radius', style: theme.typography.helper),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ButtonPage extends StatelessWidget {
  const _ButtonPage();

  @override
  Widget build(BuildContext context) {
    Widget cell(Widget child, String label) {
      return Column(
        children: [child, const SizedBox(height: 12), _Label(label)],
      );
    }

    return Center(
      child: SingleChildScrollView(
        child: Column(
          children: [
            const _Label('Variants & states'),
            const SizedBox(height: 14),
            Wrap(
              spacing: 18,
              runSpacing: 18,
              children: [
                cell(
                  GyButton(label: 'Get started', onPressed: () {}),
                  'filled',
                ),
                cell(
                  GyButton(
                    label: 'Save draft',
                    variant: GyButtonVariant.tonal,
                    onPressed: () {},
                  ),
                  'tonal',
                ),
                cell(
                  GyButton(
                    label: 'Cancel',
                    variant: GyButtonVariant.outlined,
                    onPressed: () {},
                  ),
                  'outlined',
                ),
                cell(
                  GyButton(
                    label: 'Learn more',
                    variant: GyButtonVariant.text,
                    onPressed: () {},
                  ),
                  'text',
                ),
                cell(const GyButton(label: 'Unavailable'), 'disabled'),
                cell(const GyButton(label: 'Saving', loading: true), 'loading'),
              ],
            ),
            const SizedBox(height: 40),
            Wrap(
              spacing: 44,
              runSpacing: 24,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _Label('Sizes'),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        cell(
                          GyButton(
                            label: 'Small',
                            size: GyButtonSize.sm,
                            onPressed: () {},
                          ),
                          'sm · 34',
                        ),
                        const SizedBox(width: 16),
                        cell(
                          GyButton(label: 'Medium', onPressed: () {}),
                          'md · 42',
                        ),
                        const SizedBox(width: 16),
                        cell(
                          GyButton(
                            label: 'Large',
                            size: GyButtonSize.lg,
                            onPressed: () {},
                          ),
                          'lg · 52',
                        ),
                      ],
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _Label('Icon + label'),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        cell(
                          GyButton(
                            label: 'New item',
                            leading: const Icon(Icons.add),
                            onPressed: () {},
                          ),
                          'leading icon',
                        ),
                        const SizedBox(width: 16),
                        cell(
                          GyButton(
                            label: 'Continue',
                            trailing: const Icon(Icons.arrow_forward),
                            variant: GyButtonVariant.tonal,
                            onPressed: () {},
                          ),
                          'trailing icon',
                        ),
                        const SizedBox(width: 16),
                        cell(
                          GyButton(
                            label: 'Download',
                            leading: const Icon(Icons.download),
                            variant: GyButtonVariant.outlined,
                            onPressed: () {},
                          ),
                          'outlined + icon',
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _IconButtonPage extends StatelessWidget {
  const _IconButtonPage();

  @override
  Widget build(BuildContext context) {
    Widget cell(Widget child, String label) {
      return Column(
        children: [child, const SizedBox(height: 10), _Label(label)],
      );
    }

    Widget variants(GyIconButtonShape shape) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          cell(
            GyIconButton(
              icon: Icons.add,
              shape: shape,
              variant: GyIconButtonVariant.filled,
              onPressed: () {},
            ),
            'filled',
          ),
          const SizedBox(width: 22),
          cell(
            GyIconButton(
              icon: Icons.favorite_border,
              shape: shape,
              onPressed: () {},
            ),
            'tonal',
          ),
          const SizedBox(width: 22),
          cell(
            GyIconButton(
              icon: Icons.share_outlined,
              shape: shape,
              variant: GyIconButtonVariant.outlined,
              onPressed: () {},
            ),
            'outlined',
          ),
          const SizedBox(width: 22),
          cell(
            GyIconButton(
              icon: Icons.tune,
              shape: shape,
              variant: GyIconButtonVariant.ghost,
              onPressed: () {},
            ),
            'ghost',
          ),
          const SizedBox(width: 22),
          cell(
            GyIconButton(
              icon: Icons.delete_outline,
              shape: shape,
              enabled: false,
              onPressed: () {},
            ),
            'disabled',
          ),
        ],
      );
    }

    return Center(
      child: SingleChildScrollView(
        child: Column(
          children: [
            Wrap(
              spacing: 40,
              runSpacing: 28,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _Label('Squircle · variants'),
                    const SizedBox(height: 14),
                    variants(GyIconButtonShape.squircle),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _Label('Circular · variants'),
                    const SizedBox(height: 14),
                    variants(GyIconButtonShape.circle),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 36),
            Wrap(
              spacing: 40,
              runSpacing: 28,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _Label('Sizes · squircle'),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        cell(
                          GyIconButton(
                            icon: Icons.notifications_none,
                            size: GyIconButtonSize.sm,
                            onPressed: () {},
                          ),
                          'sm · 34',
                        ),
                        const SizedBox(width: 18),
                        cell(
                          GyIconButton(
                            icon: Icons.notifications_none,
                            onPressed: () {},
                          ),
                          'md · 44',
                        ),
                        const SizedBox(width: 18),
                        cell(
                          GyIconButton(
                            icon: Icons.notifications_none,
                            size: GyIconButtonSize.lg,
                            onPressed: () {},
                          ),
                          'lg · 54',
                        ),
                      ],
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _Label('Sizes · circular'),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        cell(
                          GyIconButton(
                            icon: Icons.search,
                            shape: GyIconButtonShape.circle,
                            variant: GyIconButtonVariant.outlined,
                            size: GyIconButtonSize.sm,
                            onPressed: () {},
                          ),
                          'sm · 34',
                        ),
                        const SizedBox(width: 18),
                        cell(
                          GyIconButton(
                            icon: Icons.search,
                            shape: GyIconButtonShape.circle,
                            variant: GyIconButtonVariant.outlined,
                            onPressed: () {},
                          ),
                          'md · 44',
                        ),
                        const SizedBox(width: 18),
                        cell(
                          GyIconButton(
                            icon: Icons.search,
                            shape: GyIconButtonShape.circle,
                            variant: GyIconButtonVariant.outlined,
                            size: GyIconButtonSize.lg,
                            onPressed: () {},
                          ),
                          'lg · 54',
                        ),
                      ],
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _Label('Toolbar example'),
                    const SizedBox(height: 14),
                    GySquircleContainer(
                      radius: 22,
                      padding: const EdgeInsets.all(6),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          GyIconButton(
                            icon: Icons.bookmark_border,
                            variant: GyIconButtonVariant.ghost,
                            onPressed: () {},
                          ),
                          GyIconButton(
                            icon: Icons.share_outlined,
                            variant: GyIconButtonVariant.ghost,
                            onPressed: () {},
                          ),
                          GyIconButton(
                            icon: Icons.star_border,
                            selected: true,
                            onPressed: () {},
                          ),
                          GyIconButton(
                            icon: Icons.more_horiz,
                            variant: GyIconButtonVariant.ghost,
                            onPressed: () {},
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CardPage extends StatelessWidget {
  const _CardPage({required this.selected, required this.onToggle});

  final bool selected;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = GyTheme.of(context);
    final colors = theme.colors;
    return Center(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                GyCard(
                  width: 280,
                  height: 330,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GySquircleContainer(
                        width: 46,
                        height: 46,
                        radius: 17,
                        color: colors.accentTint,
                        border: BorderSide.none,
                        alignment: Alignment.center,
                        child: Icon(
                          Icons.dark_mode_outlined,
                          color: colors.accentLight,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text('Standard card', style: theme.typography.title),
                      const SizedBox(height: 6),
                      Text(
                        'A quiet surface for grouping related content. Built on the squircle container.',
                        style: theme.typography.bodySmall,
                      ),
                      const Spacer(),
                      const Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          GyBadge.status('Surface', tone: GyTone.accent),
                          GyBadge.status('Static', tone: GyTone.neutral),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                const _Label('standard'),
              ],
            ),
            const SizedBox(width: 26),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                GyCard(
                  width: 310,
                  height: 380,
                  header: Row(
                    children: [
                      const SizedBox(
                        width: 38,
                        height: 38,
                        child: ClipOval(child: GyPortrait.green()),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Night shift',
                              style: theme.typography.titleSmall,
                            ),
                            Text(
                              'Header · with avatar',
                              style: theme.typography.helper,
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.more_horiz,
                        color: colors.textSecondary,
                        size: 18,
                      ),
                    ],
                  ),
                  footer: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      GyButton(
                        label: 'Dismiss',
                        size: GyButtonSize.sm,
                        variant: GyButtonVariant.text,
                        onPressed: () {},
                      ),
                      const SizedBox(width: 10),
                      GyButton(
                        label: 'Open',
                        size: GyButtonSize.sm,
                        onPressed: () {},
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GySquircleContainer(
                        height: 100,
                        radius: 18,
                        gradient: LinearGradient(
                          colors: [colors.initialsStart, colors.surface],
                        ),
                        padding: const EdgeInsets.all(12),
                        alignment: Alignment.bottomCenter,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            for (final (i, h) in [
                              34,
                              52,
                              40,
                              70,
                              58,
                              84,
                              64,
                            ].indexed)
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 3,
                                  ),
                                  child: Container(
                                    height: h.toDouble(),
                                    decoration: BoxDecoration(
                                      color: h == 84
                                          ? colors.accentHover
                                          : GyColors.redScale[3 + (i % 5)],
                                      borderRadius: const BorderRadius.vertical(
                                        top: Radius.circular(4),
                                        bottom: Radius.circular(2),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Body slot holds any widget: media, charts, text or lists.',
                        style: theme.typography.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                const _Label('header + body + footer'),
              ],
            ),
            const SizedBox(width: 26),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                GyCard(
                  width: 280,
                  height: 330,
                  elevated: true,
                  selected: selected,
                  onTap: onToggle,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          GySquircleContainer(
                            width: 46,
                            height: 46,
                            radius: 17,
                            color: colors.accent,
                            border: BorderSide.none,
                            alignment: Alignment.center,
                            child: Icon(Icons.bolt, color: colors.onAccent),
                          ),
                          const Spacer(),
                          if (selected)
                            const GyBadge.status(
                              'Selected',
                              tone: GyTone.success,
                            ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Text('Interactive card', style: theme.typography.title),
                      const SizedBox(height: 6),
                      Text(
                        'Tappable, raised and highlighted with the accent border when selected.',
                        style: theme.typography.bodySmall,
                      ),
                      const Spacer(),
                      const GyDivider(),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Text(
                            'View details',
                            style: theme.typography.titleSmall.copyWith(
                              color: colors.accentLight,
                              fontSize: 13,
                            ),
                          ),
                          const Spacer(),
                          Icon(
                            Icons.arrow_forward,
                            color: colors.accentLight,
                            size: 17,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                const _Label('interactive · elevated'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TextFieldPage extends StatelessWidget {
  const _TextFieldPage({
    required this.email,
    required this.search,
    required this.password,
    required this.username,
    required this.bio,
    required this.onBio,
  });

  final TextEditingController email;
  final TextEditingController search;
  final TextEditingController password;
  final TextEditingController username;
  final String bio;
  final ValueChanged<String> onBio;

  @override
  Widget build(BuildContext context) {
    Widget wrap(Widget child, String label) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [child, const SizedBox(height: 10), _Label(label)],
      );
    }

    return Center(
      child: SingleChildScrollView(
        child: Wrap(
          spacing: 40,
          runSpacing: 30,
          children: [
            Column(
              children: [
                wrap(
                  const GyTextField(
                    width: 300,
                    label: 'Email',
                    hint: 'you@example.com',
                  ),
                  'default',
                ),
                const SizedBox(height: 30),
                wrap(
                  GyTextField(
                    width: 300,
                    label: 'Email',
                    controller: email,
                    helper: "We'll never share your email.",
                    autofocus: true,
                  ),
                  'focused · accent ring + helper',
                ),
              ],
            ),
            Column(
              children: [
                wrap(
                  GyTextField(
                    width: 300,
                    label: 'Password',
                    helper: 'Prefix and suffix icons.',
                    obscureText: true,
                    controller: password,
                    prefix: const Icon(Icons.lock_outline),
                    suffix: const Icon(Icons.visibility_outlined),
                  ),
                  'filled · prefix + suffix icons',
                ),
                const SizedBox(height: 30),
                wrap(
                  GyTextField(
                    width: 300,
                    label: 'Username',
                    controller: username,
                    error: "Usernames can't contain spaces.",
                    prefix: const Icon(Icons.person_outline),
                    suffix: const Icon(Icons.error_outline),
                  ),
                  'error · message',
                ),
              ],
            ),
            Column(
              children: [
                wrap(
                  GyTextField(
                    width: 220,
                    label: 'Search',
                    controller: search,
                    shape: GyTextFieldShape.pill,
                    prefix: const Icon(Icons.search),
                  ),
                  'search · pill shape',
                ),
                const SizedBox(height: 30),
                wrap(
                  GyTextField(
                    width: 220,
                    label: 'Bio',
                    hint: 'Tell us about yourself',
                    maxLength: 140,
                    showCounter: true,
                    onChanged: onBio,
                  ),
                  'with counter',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _BadgePage extends StatelessWidget {
  const _BadgePage();

  @override
  Widget build(BuildContext context) {
    Widget cell(Widget child, String label) {
      return Column(
        children: [child, const SizedBox(height: 12), _Label(label)],
      );
    }

    return Center(
      child: SingleChildScrollView(
        child: Column(
          children: [
            Wrap(
              spacing: 44,
              runSpacing: 28,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _Label('Count'),
                    SizedBox(height: 14),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        GyBadge.count(3),
                        SizedBox(width: 16),
                        GyBadge.count(12),
                        SizedBox(width: 16),
                        GyBadge.count(120),
                        SizedBox(width: 16),
                        GyBadge.count(7, neutral: true),
                      ],
                    ),
                  ],
                ),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _Label('Dot indicator'),
                    SizedBox(height: 14),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        GyBadge.dot(),
                        SizedBox(width: 22),
                        GyBadge.dot(tone: GyTone.success),
                        SizedBox(width: 22),
                        GyBadge.dot(tone: GyTone.warning),
                        SizedBox(width: 22),
                        GyBadge.dot(tone: GyTone.error),
                      ],
                    ),
                  ],
                ),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _Label('Status labels · semantic tones'),
                    SizedBox(height: 14),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        GyBadge.status('Active'),
                        SizedBox(width: 12),
                        GyBadge.status('Pending', tone: GyTone.warning),
                        SizedBox(width: 12),
                        GyBadge.status('Error', tone: GyTone.error),
                        SizedBox(width: 12),
                        GyBadge.status('Beta', tone: GyTone.accent),
                      ],
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 40),
            const Align(
              alignment: Alignment.centerLeft,
              child: _Label('Attached to icon or avatar'),
            ),
            const SizedBox(height: 18),
            Wrap(
              spacing: 48,
              runSpacing: 24,
              children: [
                cell(
                  GyBadge.wrap(
                    count: 3,
                    child: GyIconButton(
                      icon: Icons.notifications_none,
                      onPressed: () {},
                    ),
                  ),
                  'count on icon',
                ),
                cell(
                  GyBadge.wrap(
                    count: 120,
                    child: GyIconButton(
                      icon: Icons.mail_outline,
                      onPressed: () {},
                    ),
                  ),
                  'overflow count',
                ),
                cell(
                  GyBadge.wrap(
                    dot: true,
                    tone: GyTone.error,
                    child: GyIconButton(
                      icon: Icons.tune,
                      shape: GyIconButtonShape.circle,
                      onPressed: () {},
                    ),
                  ),
                  'dot on icon',
                ),
                cell(
                  const GyAvatar(
                    size: GyAvatarSize.lg,
                    status: GyAvatarStatus.online,
                    child: GyPortrait.oxblood(),
                  ),
                  'status on avatar',
                ),
                cell(
                  GyBadge.wrap(
                    count: 5,
                    child: const GyAvatar(
                      size: GyAvatarSize.lg,
                      shape: GyAvatarShape.squircle,
                      child: GyPortrait.amber(),
                    ),
                  ),
                  'count on squircle avatar',
                ),
                cell(
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Inbox',
                        style: GyTheme.of(context).typography.titleSmall,
                      ),
                      const SizedBox(width: 8),
                      const GyBadge.count(24, neutral: true),
                    ],
                  ),
                  'inline with label',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _AvatarPage extends StatelessWidget {
  const _AvatarPage();

  @override
  Widget build(BuildContext context) {
    Widget portrait({
      required GyAvatarSize size,
      GyAvatarShape shape = GyAvatarShape.circle,
      required Widget art,
      GyAvatarStatus? status,
    }) {
      return GyAvatar(size: size, shape: shape, status: status, child: art);
    }

    Widget cell(Widget child, String label) {
      return Column(
        children: [child, const SizedBox(height: 10), _Label(label)],
      );
    }

    const sizes = [
      (GyAvatarSize.xs, 'xs · 24'),
      (GyAvatarSize.sm, 'sm · 32'),
      (GyAvatarSize.md, 'md · 44'),
      (GyAvatarSize.lg, 'lg · 60'),
      (GyAvatarSize.xl, 'xl · 84'),
    ];

    return SingleChildScrollView(
      child: Column(
        children: [
          Wrap(
            spacing: 40,
            runSpacing: 28,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _Label('Sizes · circle'),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      for (final item in sizes) ...[
                        cell(
                          portrait(
                            size: item.$1,
                            art: const GyPortrait.oxblood(),
                          ),
                          item.$2,
                        ),
                        const SizedBox(width: 18),
                      ],
                    ],
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _Label('Sizes · squircle'),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      for (final item in sizes) ...[
                        cell(
                          portrait(
                            size: item.$1,
                            shape: GyAvatarShape.squircle,
                            art: const GyPortrait.green(),
                          ),
                          item.$2,
                        ),
                        const SizedBox(width: 18),
                      ],
                    ],
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 34),
          Wrap(
            spacing: 40,
            runSpacing: 28,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _Label('Content fallbacks'),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      cell(
                        portrait(
                          size: GyAvatarSize.lg,
                          art: const GyPortrait.amber(),
                        ),
                        'portrait',
                      ),
                      const SizedBox(width: 22),
                      cell(
                        const GyAvatar(size: GyAvatarSize.lg, initials: 'DI'),
                        'initials',
                      ),
                      const SizedBox(width: 22),
                      cell(
                        const GyAvatar(
                          size: GyAvatarSize.lg,
                          shape: GyAvatarShape.squircle,
                          initials: 'GY',
                        ),
                        'initials · squircle',
                      ),
                      const SizedBox(width: 22),
                      cell(
                        const GyAvatar(size: GyAvatarSize.lg),
                        'icon fallback',
                      ),
                    ],
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _Label('Status dot'),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      cell(
                        portrait(
                          size: GyAvatarSize.lg,
                          art: const GyPortrait.oxblood(),
                          status: GyAvatarStatus.online,
                        ),
                        'online',
                      ),
                      const SizedBox(width: 22),
                      cell(
                        portrait(
                          size: GyAvatarSize.lg,
                          shape: GyAvatarShape.squircle,
                          art: const GyPortrait.green(),
                          status: GyAvatarStatus.away,
                        ),
                        'away',
                      ),
                      const SizedBox(width: 22),
                      cell(
                        const GyAvatar(
                          size: GyAvatarSize.lg,
                          initials: 'AB',
                          status: GyAvatarStatus.offline,
                        ),
                        'offline',
                      ),
                    ],
                  ),
                ],
              ),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Label('Stacked group'),
                  SizedBox(height: 14),
                  GyAvatarGroup(
                    max: 3,
                    size: GyAvatarSize.md,
                    avatars: [
                      GyAvatar(initials: 'DI'),
                      GyAvatar(initials: 'AM'),
                      GyAvatar(initials: 'MK'),
                      GyAvatar(initials: 'RK'),
                      GyAvatar(initials: 'NS'),
                      GyAvatar(initials: 'PL'),
                      GyAvatar(initials: 'QT'),
                    ],
                  ),
                  SizedBox(height: 10),
                  _Label('overlapping'),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ChipPage extends StatelessWidget {
  const _ChipPage({required this.filter, required this.onFilter});

  final String filter;
  final ValueChanged<String> onFilter;

  @override
  Widget build(BuildContext context) {
    Widget cell(Widget child, String label) {
      return Column(
        children: [child, const SizedBox(height: 12), _Label(label)],
      );
    }

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _Label('States'),
          const SizedBox(height: 14),
          Wrap(
            spacing: 14,
            runSpacing: 14,
            children: [
              cell(const GyChip(label: 'Default'), 'default'),
              cell(const GyChip(label: 'Selected', selected: true), 'selected'),
              cell(GyChip(label: 'Removable', onDeleted: () {}), 'removable'),
              cell(
                GyChip(label: 'Selected', selected: true, onDeleted: () {}),
                'selected + removable',
              ),
              cell(const GyChip(label: 'Disabled', enabled: false), 'disabled'),
            ],
          ),
          const SizedBox(height: 36),
          const _Label('Leading icon or avatar'),
          const SizedBox(height: 14),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              const GyChip(
                label: 'Nearby',
                leading: Icon(Icons.place_outlined),
              ),
              const GyChip(
                label: 'Favourites',
                selected: true,
                leading: Icon(Icons.star_border),
              ),
              GyChip(
                label: 'Music',
                leading: const Icon(Icons.music_note_outlined),
                onDeleted: () {},
              ),
              const GyChip(
                label: 'Devansh',
                leading: SizedBox(
                  width: 22,
                  height: 22,
                  child: ClipOval(child: GyPortrait.oxblood()),
                ),
              ),
              GyChip(
                label: 'Aarav',
                selected: true,
                leading: const SizedBox(
                  width: 22,
                  height: 22,
                  child: ClipOval(child: GyPortrait.green()),
                ),
                onDeleted: () {},
              ),
            ],
          ),
          const SizedBox(height: 36),
          const _Label('Filter row example'),
          const SizedBox(height: 14),
          GySquircleContainer(
            radius: 22,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.filter_list,
                  size: 17,
                  color: GyTheme.of(context).colors.textSecondary,
                ),
                const SizedBox(width: 10),
                GyChip(
                  label: 'All',
                  selected: filter == 'All',
                  onSelected: (_) => onFilter('All'),
                ),
                const SizedBox(width: 10),
                GyChip(
                  label: 'Design',
                  selected: filter == 'Design',
                  onSelected: (_) => onFilter('Design'),
                ),
                const SizedBox(width: 10),
                GyChip(
                  label: 'Flutter',
                  selected: filter == 'Flutter',
                  onSelected: (_) => onFilter('Flutter'),
                ),
                const SizedBox(width: 10),
                GyChip(
                  label: 'Motion',
                  selected: filter == 'Motion',
                  onSelected: (_) => onFilter('Motion'),
                ),
                const SizedBox(width: 10),
                GyChip(
                  label: 'Backend',
                  selected: filter == 'Backend',
                  onSelected: (_) => onFilter('Backend'),
                ),
                const SizedBox(width: 10),
                const GyChip(label: 'Archived', enabled: false),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DividerPage extends StatelessWidget {
  const _DividerPage();

  @override
  Widget build(BuildContext context) {
    final theme = GyTheme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          flex: 5,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const _Label('Horizontal hairline'),
              const SizedBox(height: 14),
              const GyDivider(),
              const SizedBox(height: 32),
              const _Label('Centered label'),
              const SizedBox(height: 14),
              const GyDivider(label: 'OR'),
              const SizedBox(height: 16),
              const GyDivider(label: 'TODAY'),
              const SizedBox(height: 32),
              const _Label('Left label · section header'),
              const SizedBox(height: 14),
              const GyDivider(
                label: 'ACCOUNT',
                labelAlign: GyDividerLabelAlign.start,
              ),
              const SizedBox(height: 16),
              GyDivider(
                label: 'PROJECTS',
                icon: const Icon(Icons.folder_outlined),
                labelAlign: GyDividerLabelAlign.start,
                labelColor: theme.colors.accentLight,
              ),
            ],
          ),
        ),
        const SizedBox(width: 24),
        const GyDivider.vertical(),
        const SizedBox(width: 24),
        Expanded(
          flex: 4,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const _Label('Vertical · between inline items'),
              const SizedBox(height: 14),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: GySquircleContainer(
                  height: 44,
                  radius: 18,
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: '128',
                              style: theme.typography.titleSmall,
                            ),
                            TextSpan(
                              text: ' posts',
                              style: theme.typography.helper,
                            ),
                          ],
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 12,
                        ),
                        child: GyDivider.vertical(),
                      ),
                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: '4.2k',
                              style: theme.typography.titleSmall,
                            ),
                            TextSpan(
                              text: ' followers',
                              style: theme.typography.helper,
                            ),
                          ],
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 12,
                        ),
                        child: GyDivider.vertical(),
                      ),
                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: '312',
                              style: theme.typography.titleSmall,
                            ),
                            TextSpan(
                              text: ' following',
                              style: theme.typography.helper,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  GyIconButton(
                    icon: Icons.favorite_border,
                    variant: GyIconButtonVariant.ghost,
                    onPressed: () {},
                  ),
                  GyIconButton(
                    icon: Icons.bookmark_border,
                    variant: GyIconButtonVariant.ghost,
                    onPressed: () {},
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 6, vertical: 10),
                    child: SizedBox(height: 24, child: GyDivider.vertical()),
                  ),
                  GyIconButton(
                    icon: Icons.share_outlined,
                    variant: GyIconButtonVariant.ghost,
                    onPressed: () {},
                  ),
                  GyIconButton(
                    icon: Icons.more_horiz,
                    variant: GyIconButtonVariant.ghost,
                    onPressed: () {},
                  ),
                ],
              ),
              const SizedBox(height: 30),
              const _Label('In context · list separators'),
              const SizedBox(height: 14),
              GyListGroup(
                children: [
                  for (final title in ['Profile', 'Notifications', 'Privacy'])
                    GyListTile(
                      dense: true,
                      title: title,
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {},
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ListTilePage extends StatelessWidget {
  const _ListTilePage();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                GyListGroup(
                  width: 460,
                  children: [
                    GyListTile(
                      leading: const GyAvatar(
                        child: GyPortrait.oxblood(),
                        status: GyAvatarStatus.online,
                      ),
                      title: 'Devansh Indoriya',
                      subtitle: 'Lead · Backend and mobile',
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [GyBadge.count(3), Icon(Icons.chevron_right)],
                      ),
                    ),
                    GyListTile(
                      selected: true,
                      leading: GyAvatar(child: GyPortrait.green()),
                      title: 'Aarav Mehta',
                      subtitle: 'Selected · active row',
                      trailing: Icon(Icons.check),
                    ),
                    GyListTile(
                      leading: GyAvatar(
                        shape: GyAvatarShape.squircle,
                        child: GyPortrait.amber(),
                      ),
                      title: 'Mira Kapoor',
                      subtitle: 'Design · squircle avatar',
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [Text('2:14 PM'), Icon(Icons.chevron_right)],
                      ),
                    ),
                    GyListTile(
                      leading: GyAvatar(initials: 'RK'),
                      title: 'Rohan Khanna',
                      subtitle: 'Pending invite',
                      trailing: GyBadge.status('Pending', tone: GyTone.warning),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                const _Label('default · selected · trailing badge / time'),
              ],
            ),
            const SizedBox(width: 28),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                GyListGroup(
                  width: 400,
                  children: [
                    GyListTile(
                      dense: true,
                      leading: const GyListIcon(icon: Icons.notifications_none),
                      title: 'Notifications',
                      trailing: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [Text('On'), Icon(Icons.chevron_right)],
                      ),
                      onTap: () {},
                    ),
                    GyListTile(
                      dense: true,
                      leading: const GyListIcon(icon: Icons.lock_outline),
                      title: 'Privacy & security',
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {},
                    ),
                    GyListTile(
                      dense: true,
                      selected: true,
                      leading: const GyListIcon(
                        icon: Icons.dark_mode_outlined,
                        selected: true,
                      ),
                      title: 'Appearance',
                      trailing: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [Text('Dark'), Icon(Icons.chevron_right)],
                      ),
                      onTap: () {},
                    ),
                    GyListTile(
                      dense: true,
                      leading: const GyListIcon(icon: Icons.folder_outlined),
                      title: 'Storage',
                      trailing: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [Text('12.4 GB'), Icon(Icons.chevron_right)],
                      ),
                      onTap: () {},
                    ),
                    GyListTile(
                      dense: true,
                      destructive: true,
                      leading: GyListIcon(
                        icon: Icons.delete_outline,
                        color: GyTheme.of(context).colors.error,
                      ),
                      title: 'Delete account',
                      onTap: () {},
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                const _Label('compact · leading icon'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
