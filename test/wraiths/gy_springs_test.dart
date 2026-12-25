import 'package:flutter_test/flutter_test.dart';
import 'package:graveyard/graveyard.dart';

void main() {
  test('spring presets expose distinct physics', () {
    expect(GySprings.snappy.stiffness, greaterThan(GySprings.gentle.stiffness));
    expect(GySprings.stiff.stiffness, greaterThan(GySprings.snappy.stiffness));
    expect(GySprings.bouncy.damping, lessThan(GySprings.snappy.damping));
    expect(GySprings.of(GySpringPreset.gentle), GySprings.gentle);
  });

  test('spring simulation travels from start toward end', () {
    final simulation = GySprings.simulation(
      spring: GySprings.snappy,
      start: 0,
      end: 1,
    );
    expect(simulation.x(0), 0);
    expect(simulation.x(0.08), greaterThan(0));
    expect(simulation.x(0.08), lessThan(1.2));
    expect(simulation.x(1.2), closeTo(1, 0.02));
  });

  test('GySpringCurve starts at 0 and ends at 1', () {
    final curve = GySpringCurve();
    expect(curve.transform(0), 0);
    expect(curve.transform(1), 1);
    expect(curve.transform(0.4), greaterThan(0));
  });
}
