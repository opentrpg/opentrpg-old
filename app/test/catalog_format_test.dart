import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/catalog/domain/catalog_format.dart';

void main() {
  group('format', () {
    test('formatCostCp uses gp, sp and cp', () {
      expect(formatCostCp(100), '1 gp');
      expect(formatCostCp(50), '5 sp');
      expect(formatCostCp(250), '2 gp 5 sp');
      expect(formatCostCp(1), '1 cp');
      expect(formatCostCp(1500 * 100), '1500 gp');
      expect(formatCostCp(0), '0 cp');
      expect(formatCostCp(null), '—');
    });
    test('formatCostCp can use pp and ep', () {
      expect(formatCostCp(1000, allCoins: true), '1 pp');
      expect(formatCostCp(150, allCoins: true), '1 gp 1 ep');
    });
  });
}
