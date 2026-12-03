import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/catalog/domain/catalog_format.dart';

void main() {
  group('format', () {
    test('formatCostCp writes prices in gold, with decimals only when needed', () {
      expect(formatCostCp(100), '1 gp');
      expect(formatCostCp(50), '0.5 gp');
      expect(formatCostCp(250), '2.5 gp');
      expect(formatCostCp(1), '0.01 gp');
      expect(formatCostCp(1500 * 100), '1500 gp');
      expect(formatCostCp(0), '0 gp');
      expect(formatCostCp(null), '—');
    });
  });
}
