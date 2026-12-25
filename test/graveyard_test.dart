import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:graveyard/graveyard.dart';
import 'package:material_ui/material_ui.dart';

Widget gyHarness(Widget child, {GyThemeData? theme}) {
  final data = theme ?? GyThemeData.dark();
  return GyTheme(
    data: data,
    child: MaterialApp(
      theme: data.toThemeData(),
      home: Scaffold(
        backgroundColor: data.colors.canvas,
        body: Center(child: child),
      ),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('GyTheme', () {
    test('dark tokens match the Relics spec', () {
      const colors = GyColors.dark;
      expect(colors.canvas, const Color(0xFF0A0A0A));
      expect(colors.surface, const Color(0xFF191111));
      expect(colors.raised, const Color(0xFF221718));
      expect(colors.neutral, const Color(0xFF2F2122));
      expect(colors.hairline, const Color(0xFF2F2122));
      expect(colors.text, const Color(0xFFEDE3E1));
      expect(colors.textSecondary, const Color(0xFFA18F8D));
      expect(colors.accent, const Color(0xFF9B2226));
      expect(colors.accentHover, const Color(0xFFD7263D));
      expect(colors.accentLight, const Color(0xFFEA7275));
      expect(colors.onAccent, const Color(0xFFFFFFFF));
      expect(colors.success, const Color(0xFF4ADE80));
      expect(colors.warning, const Color(0xFFF5B942));
      expect(colors.error, const Color(0xFFE0685C));
      expect(GyColors.red500, const Color(0xFFD7263D));
      expect(GyColors.redScale, hasLength(10));
    });

    test('spacing, radii, and motion tokens are defined', () {
      expect(GySpacing.lg, 16);
      expect(GyRadii.container, 34);
      expect(GyRadii.card, 30);
      expect(GyMotion.fast, const Duration(milliseconds: 120));
      expect(GyMotion.standard, Curves.easeOutCubic);
    });

    testWidgets('falls back to the dark theme when none is provided', (
      tester,
    ) async {
      late GyThemeData resolved;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              resolved = GyTheme.of(context);
              return const SizedBox();
            },
          ),
        ),
      );
      expect(resolved.colors.accent, GyColors.dark.accent);
    });

    testWidgets('custom accent is inherited by Relics', (tester) async {
      const customAccent = Color(0xFF00FFAA);
      final theme = GyThemeData.dark().copyWith(
        colors: GyColors.dark.copyWith(accent: customAccent),
      );
      await tester.pumpWidget(
        gyHarness(
          GyButton(label: 'Go', onPressed: () {}),
          theme: theme,
        ),
      );
      final container = tester.widget<AnimatedContainer>(
        find.descendant(
          of: find.byType(GyButton),
          matching: find.byType(AnimatedContainer),
        ),
      );
      final decoration = container.decoration! as ShapeDecoration;
      expect(decoration.color, customAccent);
    });

    testWidgets('filled button hover uses the red-scale accent', (
      tester,
    ) async {
      await tester.pumpWidget(
        gyHarness(GyButton(label: 'Hover me', onPressed: () {})),
      );
      final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await gesture.addPointer(location: Offset.zero);
      addTearDown(gesture.removePointer);
      await tester.pump();
      await gesture.moveTo(tester.getCenter(find.text('Hover me')));
      await tester.pump();
      final container = tester.widget<AnimatedContainer>(
        find.descendant(
          of: find.byType(GyButton),
          matching: find.byType(AnimatedContainer),
        ),
      );
      final decoration = container.decoration! as ShapeDecoration;
      expect(decoration.color, GyColors.dark.accentHover);
    });
  });

  group('GySquircleContainer', () {
    testWidgets('renders every variant and clips children', (tester) async {
      await tester.pumpWidget(
        gyHarness(
          const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              GySquircleContainer.solid(
                width: 80,
                height: 80,
                child: Text('Surface'),
              ),
              GySquircleContainer.gradient(
                width: 80,
                height: 80,
                child: Text('Gradient'),
              ),
              GySquircleContainer.bordered(
                width: 80,
                height: 80,
                child: Text('Bordered'),
              ),
              GySquircleContainer.elevated(
                width: 80,
                height: 80,
                child: Text('Elevated'),
              ),
            ],
          ),
        ),
      );
      expect(find.text('Surface'), findsOneWidget);
      expect(find.text('Gradient'), findsOneWidget);
      expect(find.text('Bordered'), findsOneWidget);
      expect(find.text('Elevated'), findsOneWidget);
      expect(find.byType(ClipRSuperellipse), findsNWidgets(4));
      expect(find.byType(GySquircleContainer), findsNWidgets(4));
    });

    testWidgets('honors custom radius, padding, and tap', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        gyHarness(
          GySquircleContainer(
            width: 120,
            height: 64,
            radius: 14,
            padding: const EdgeInsets.all(8),
            alignment: Alignment.center,
            onTap: () => taps++,
            child: const Text('small radius'),
          ),
        ),
      );
      await tester.tap(find.text('small radius'));
      expect(taps, 1);
    });
  });

  group('GyButton', () {
    testWidgets('renders variants, sizes, icons, disabled, and loading', (
      tester,
    ) async {
      await tester.pumpWidget(
        gyHarness(
          SingleChildScrollView(
            child: Column(
              children: [
                GyButton(label: 'Get started', onPressed: () {}),
                GyButton(
                  label: 'Save draft',
                  variant: GyButtonVariant.tonal,
                  onPressed: () {},
                ),
                GyButton(
                  label: 'Cancel',
                  variant: GyButtonVariant.outlined,
                  onPressed: () {},
                ),
                GyButton(
                  label: 'Learn more',
                  variant: GyButtonVariant.text,
                  onPressed: () {},
                ),
                const GyButton(label: 'Unavailable'),
                GyButton(label: 'Saving', loading: true, onPressed: () {}),
                GyButton(
                  label: 'Small',
                  size: GyButtonSize.sm,
                  onPressed: () {},
                ),
                GyButton(
                  label: 'Large',
                  size: GyButtonSize.lg,
                  onPressed: () {},
                ),
                GyButton(
                  label: 'New item',
                  leading: const Icon(Icons.add),
                  onPressed: () {},
                ),
                GyButton(
                  label: 'Continue',
                  trailing: const Icon(Icons.arrow_forward),
                  variant: GyButtonVariant.tonal,
                  onPressed: () {},
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.text('Get started'), findsOneWidget);
      expect(find.text('Save draft'), findsOneWidget);
      expect(find.text('Cancel'), findsOneWidget);
      expect(find.text('Learn more'), findsOneWidget);
      expect(find.text('Unavailable'), findsOneWidget);
      expect(find.text('Saving'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Small'), findsOneWidget);
      expect(find.text('Large'), findsOneWidget);
      expect(find.byIcon(Icons.add), findsOneWidget);
      expect(find.byIcon(Icons.arrow_forward), findsOneWidget);
    });

    testWidgets('invokes onPressed unless disabled or loading', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        gyHarness(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              GyButton(label: 'Tap me', onPressed: () => taps++),
              const GyButton(label: 'Nope'),
              GyButton(label: 'Wait', loading: true, onPressed: () => taps++),
            ],
          ),
        ),
      );
      await tester.tap(find.text('Tap me'));
      await tester.tap(find.text('Nope'));
      await tester.tap(find.text('Wait'));
      expect(taps, 1);
    });
  });

  group('GyIconButton', () {
    testWidgets('renders squircle and circular variants and sizes', (
      tester,
    ) async {
      await tester.pumpWidget(
        gyHarness(
          Wrap(
            children: [
              GyIconButton(
                icon: Icons.add,
                variant: GyIconButtonVariant.filled,
                onPressed: () {},
              ),
              GyIconButton(icon: Icons.favorite_border, onPressed: () {}),
              GyIconButton(
                icon: Icons.share_outlined,
                variant: GyIconButtonVariant.outlined,
                onPressed: () {},
              ),
              GyIconButton(
                icon: Icons.tune,
                variant: GyIconButtonVariant.ghost,
                onPressed: () {},
              ),
              const GyIconButton(icon: Icons.delete_outline),
              GyIconButton(
                icon: Icons.add,
                shape: GyIconButtonShape.circle,
                variant: GyIconButtonVariant.filled,
                onPressed: () {},
              ),
              GyIconButton(
                icon: Icons.search,
                shape: GyIconButtonShape.circle,
                variant: GyIconButtonVariant.outlined,
                size: GyIconButtonSize.sm,
                onPressed: () {},
              ),
              GyIconButton(
                icon: Icons.search,
                shape: GyIconButtonShape.circle,
                variant: GyIconButtonVariant.outlined,
                size: GyIconButtonSize.lg,
                onPressed: () {},
              ),
              GyIconButton(icon: Icons.star, selected: true, onPressed: () {}),
            ],
          ),
        ),
      );
      expect(find.byType(GyIconButton), findsNWidgets(9));
      expect(find.byIcon(Icons.add), findsNWidgets(2));
    });

    testWidgets('taps when enabled', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        gyHarness(GyIconButton(icon: Icons.add, onPressed: () => taps++)),
      );
      await tester.tap(find.byType(GyIconButton));
      expect(taps, 1);
    });
  });

  group('GyCard', () {
    testWidgets('renders standard, slotted, and selected cards', (
      tester,
    ) async {
      var opened = 0;
      await tester.pumpWidget(
        gyHarness(
          SizedBox(
            width: 720,
            child: Row(
              children: [
                const Expanded(child: GyCard(child: Text('Standard card'))),
                Expanded(
                  child: GyCard(
                    header: const Text('Night shift'),
                    footer: GyButton(
                      label: 'Open',
                      size: GyButtonSize.sm,
                      onPressed: () => opened++,
                    ),
                    child: const Text('Body slot'),
                  ),
                ),
                Expanded(
                  child: GyCard(
                    elevated: true,
                    selected: true,
                    onTap: () => opened++,
                    child: const Text('Interactive card'),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      expect(find.text('Standard card'), findsOneWidget);
      expect(find.text('Night shift'), findsOneWidget);
      expect(find.text('Body slot'), findsOneWidget);
      expect(find.text('Interactive card'), findsOneWidget);
      await tester.tap(find.text('Open'));
      await tester.tap(find.text('Interactive card'));
      expect(opened, 2);
    });
  });

  group('GyTextField', () {
    testWidgets('shows label, hint, helper, error, prefix, suffix, counter', (
      tester,
    ) async {
      await tester.pumpWidget(
        gyHarness(
          const SingleChildScrollView(
            child: Column(
              children: [
                GyTextField(label: 'Email', hint: 'you@example.com'),
                GyTextField(
                  label: 'Password',
                  helper: 'Prefix and suffix icons.',
                  obscureText: true,
                  prefix: Icon(Icons.lock_outline),
                  suffix: Icon(Icons.visibility_outlined),
                ),
                GyTextField(
                  label: 'Username',
                  error: "Usernames can't contain spaces.",
                  prefix: Icon(Icons.person_outline),
                  suffix: Icon(Icons.error_outline),
                ),
                GyTextField(
                  label: 'Search',
                  hint: 'Search',
                  shape: GyTextFieldShape.pill,
                  prefix: Icon(Icons.search),
                ),
                GyTextField(
                  label: 'Bio',
                  hint: 'Tell us about yourself',
                  maxLength: 140,
                  showCounter: true,
                ),
              ],
            ),
          ),
        ),
      );
      expect(find.text('Email'), findsOneWidget);
      expect(find.text('you@example.com'), findsOneWidget);
      expect(find.text('Prefix and suffix icons.'), findsOneWidget);
      expect(find.text("Usernames can't contain spaces."), findsOneWidget);
      expect(find.text('0 / 140'), findsOneWidget);
      expect(find.byIcon(Icons.lock_outline), findsOneWidget);
      expect(find.byIcon(Icons.search), findsOneWidget);
    });

    testWidgets('focus ring, typing, and counter update', (tester) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        gyHarness(
          GyTextField(
            label: 'Email',
            helper: "We'll never share your email.",
            controller: controller,
            maxLength: 140,
            showCounter: true,
          ),
        ),
      );
      await tester.tap(find.byType(TextField));
      await tester.pump();
      await tester.enterText(find.byType(TextField), 'devansh@graveyard.dev');
      await tester.pump();
      expect(controller.text, 'devansh@graveyard.dev');
      expect(find.text('21 / 140'), findsOneWidget);
    });
  });

  group('GyBadge', () {
    testWidgets('renders counts, overflow, dots, status, and anchors', (
      tester,
    ) async {
      await tester.pumpWidget(
        gyHarness(
          Wrap(
            spacing: 12,
            children: [
              const GyBadge.count(3),
              const GyBadge.count(12),
              const GyBadge.count(120),
              const GyBadge.count(7, neutral: true),
              const GyBadge.dot(),
              const GyBadge.dot(tone: GyTone.success),
              const GyBadge.dot(tone: GyTone.warning),
              const GyBadge.dot(tone: GyTone.error),
              const GyBadge.status('Active'),
              const GyBadge.status('Pending', tone: GyTone.warning),
              const GyBadge.status('Error', tone: GyTone.error),
              const GyBadge.status('Beta', tone: GyTone.accent),
              GyBadge.wrap(
                count: 3,
                child: GyIconButton(
                  icon: Icons.notifications_none,
                  onPressed: () {},
                ),
              ),
              const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Inbox'),
                  SizedBox(width: 8),
                  GyBadge.count(24, neutral: true),
                ],
              ),
            ],
          ),
        ),
      );
      expect(find.text('3'), findsNWidgets(2));
      expect(find.text('12'), findsOneWidget);
      expect(find.text('99+'), findsOneWidget);
      expect(find.text('7'), findsOneWidget);
      expect(find.text('Active'), findsOneWidget);
      expect(find.text('Pending'), findsOneWidget);
      expect(find.text('Error'), findsOneWidget);
      expect(find.text('Beta'), findsOneWidget);
      expect(find.text('Inbox'), findsOneWidget);
      expect(find.text('24'), findsOneWidget);
    });
  });

  group('GyAvatar', () {
    testWidgets('renders sizes, shapes, fallbacks, status, and group', (
      tester,
    ) async {
      await tester.pumpWidget(
        gyHarness(
          const SingleChildScrollView(
            child: Column(
              children: [
                Wrap(
                  children: [
                    GyAvatar(size: GyAvatarSize.xs, initials: 'XS'),
                    GyAvatar(size: GyAvatarSize.sm, initials: 'SM'),
                    GyAvatar(initials: 'MD'),
                    GyAvatar(size: GyAvatarSize.lg, initials: 'LG'),
                    GyAvatar(size: GyAvatarSize.xl, initials: 'XL'),
                  ],
                ),
                Wrap(
                  children: [
                    GyAvatar(
                      size: GyAvatarSize.lg,
                      shape: GyAvatarShape.squircle,
                      initials: 'GY',
                    ),
                    GyAvatar(size: GyAvatarSize.lg, child: SizedBox.expand()),
                    GyAvatar(size: GyAvatarSize.lg),
                    GyAvatar(
                      size: GyAvatarSize.lg,
                      initials: 'DI',
                      status: GyAvatarStatus.online,
                    ),
                    GyAvatar(
                      size: GyAvatarSize.lg,
                      shape: GyAvatarShape.squircle,
                      initials: 'AW',
                      status: GyAvatarStatus.away,
                    ),
                    GyAvatar(
                      size: GyAvatarSize.lg,
                      initials: 'AB',
                      status: GyAvatarStatus.offline,
                    ),
                  ],
                ),
                GyAvatarGroup(
                  avatars: [
                    GyAvatar(initials: 'A'),
                    GyAvatar(initials: 'B'),
                    GyAvatar(initials: 'C'),
                    GyAvatar(initials: 'D'),
                    GyAvatar(initials: 'E'),
                    GyAvatar(initials: 'F'),
                    GyAvatar(initials: 'G'),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
      expect(find.text('DI'), findsOneWidget);
      expect(find.text('GY'), findsOneWidget);
      expect(find.byIcon(Icons.person_outline), findsOneWidget);
      expect(find.text('+4'), findsOneWidget);
      expect(find.byType(ClipRSuperellipse), findsWidgets);
    });
  });

  group('GyChip', () {
    testWidgets('renders states and handles select/delete', (tester) async {
      var selected = false;
      var deleted = false;
      await tester.pumpWidget(
        gyHarness(
          StatefulBuilder(
            builder: (context, setState) {
              return Wrap(
                spacing: 8,
                children: [
                  GyChip(
                    label: 'Default',
                    selected: selected,
                    onSelected: (value) => setState(() => selected = value),
                  ),
                  const GyChip(label: 'Selected', selected: true),
                  GyChip(label: 'Removable', onDeleted: () => deleted = true),
                  GyChip(label: 'Both', selected: true, onDeleted: () {}),
                  const GyChip(label: 'Disabled', enabled: false),
                  const GyChip(
                    label: 'Nearby',
                    leading: Icon(Icons.place_outlined),
                  ),
                  const GyChip(
                    label: 'Devansh',
                    leading: GyAvatar(extent: 22, initials: 'D'),
                  ),
                ],
              );
            },
          ),
        ),
      );
      expect(find.text('Default'), findsOneWidget);
      expect(find.text('Selected'), findsOneWidget);
      expect(find.text('Disabled'), findsOneWidget);
      expect(find.byIcon(Icons.check), findsNWidgets(2));
      await tester.tap(find.text('Default'));
      await tester.pump();
      expect(selected, isTrue);
      await tester.tap(find.byIcon(Icons.close).first);
      expect(deleted, isTrue);
    });
  });

  group('GyDivider', () {
    testWidgets('renders hairline, labels, icon, and vertical', (tester) async {
      await tester.pumpWidget(
        gyHarness(
          const SizedBox(
            width: 400,
            height: 200,
            child: Column(
              children: [
                GyDivider(),
                GyDivider(label: 'OR'),
                GyDivider(label: 'TODAY'),
                GyDivider(
                  label: 'ACCOUNT',
                  labelAlign: GyDividerLabelAlign.start,
                ),
                GyDivider(
                  label: 'PROJECTS',
                  icon: Icon(Icons.folder_outlined),
                  labelAlign: GyDividerLabelAlign.start,
                  labelColor: Color(0xFFEA7275),
                ),
                SizedBox(
                  height: 44,
                  child: Row(
                    children: [
                      Text('128'),
                      GyDivider.vertical(indent: 12, endIndent: 12),
                      Text('4.2k'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      expect(find.text('OR'), findsOneWidget);
      expect(find.text('TODAY'), findsOneWidget);
      expect(find.text('ACCOUNT'), findsOneWidget);
      expect(find.text('PROJECTS'), findsOneWidget);
      expect(find.byType(GyDivider), findsNWidgets(6));
    });
  });

  group('GyListTile', () {
    testWidgets('renders grouped rows, selection, compact, and destructive', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpWidget(
        gyHarness(
          SingleChildScrollView(
            child: SizedBox(
              width: 560,
              child: Column(
                children: [
                  GyListGroup(
                    children: [
                      GyListTile(
                        leading: const GyAvatar(
                          initials: 'DI',
                          status: GyAvatarStatus.online,
                        ),
                        title: 'Devansh Indoriya',
                        subtitle: 'Lead · Backend and mobile',
                        trailing: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            GyBadge.count(3),
                            Icon(Icons.chevron_right),
                          ],
                        ),
                        onTap: () => taps++,
                      ),
                      const GyListTile(
                        leading: GyAvatar(initials: 'AM'),
                        title: 'Aarav Mehta',
                        subtitle: 'Selected · active row',
                        selected: true,
                        trailing: Icon(Icons.check),
                      ),
                      const GyListTile(
                        leading: GyAvatar(
                          initials: 'MK',
                          shape: GyAvatarShape.squircle,
                        ),
                        title: 'Mira Kapoor',
                        subtitle: 'Design · squircle avatar',
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text('2:14 PM'),
                            Icon(Icons.chevron_right),
                          ],
                        ),
                      ),
                      const GyListTile(
                        leading: GyAvatar(initials: 'RK'),
                        title: 'Rohan Khanna',
                        subtitle: 'Pending invite',
                        trailing: GyBadge.status(
                          'Pending',
                          tone: GyTone.warning,
                        ),
                      ),
                    ],
                  ),
                  GyListGroup(
                    children: [
                      GyListTile(
                        dense: true,
                        leading: const GyListIcon(
                          icon: Icons.notifications_none,
                        ),
                        title: 'Notifications',
                        trailing: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [Text('On'), Icon(Icons.chevron_right)],
                        ),
                        onTap: () => taps++,
                      ),
                      const GyListTile(
                        dense: true,
                        selected: true,
                        leading: GyListIcon(
                          icon: Icons.dark_mode_outlined,
                          selected: true,
                        ),
                        title: 'Appearance',
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [Text('Dark'), Icon(Icons.chevron_right)],
                        ),
                      ),
                      const GyListTile(
                        dense: true,
                        destructive: true,
                        leading: GyListIcon(
                          icon: Icons.delete_outline,
                          color: Color(0xFFE0685C),
                        ),
                        title: 'Delete account',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      expect(find.text('Devansh Indoriya'), findsOneWidget);
      expect(find.text('Aarav Mehta'), findsOneWidget);
      expect(find.text('Appearance'), findsOneWidget);
      expect(find.text('Delete account'), findsOneWidget);
      await tester.tap(find.text('Devansh Indoriya'));
      await tester.tap(find.text('Notifications'));
      expect(taps, 2);
    });
  });
}
