import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/domain/evolution.dart';

void main() {
  EvolutionNode node(int id, int depth) =>
      EvolutionNode(speciesId: id, depth: depth, isBaby: false);

  group('EvolutionChain.parentOf', () {
    // Depth-first, like Oddish -> Gloom -> (Vileplume | Bellossom).
    final chain = EvolutionChain([node(43, 0), node(44, 1), node(45, 2), node(182, 2)]);

    test('the first stage has no parent', () {
      expect(chain.parentOf(43), isNull);
    });

    test('each branch evolves from the stage above it', () {
      expect(chain.parentOf(44)?.speciesId, 43);
      expect(chain.parentOf(45)?.speciesId, 44);
      expect(chain.parentOf(182)?.speciesId, 44);
    });

    test('unknown species have no parent', () {
      expect(chain.parentOf(1), isNull);
    });
  });
}
