import '../panel/panel_rows.dart';

PanelUses? _usesOf(PanelRow row) => switch (row) {
  CounterRow() => row.uses,
  PoolRow() => row.uses,
  DieRow() => row.uses,
  BoxesRow() => row.uses,
  StoredRollsRow() => row.uses,
  HitPointCastRow() => row.uses,
  _ => null,
};

Map<String, PanelUses> panelUsesByResource(List<PanelRow> rows) => {
  for (final row in rows)
    if ((row.resource, _usesOf(row)) case (final resource?, final uses?)) resource: uses,
};
