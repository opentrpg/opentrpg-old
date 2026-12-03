import '../panel/panel_rows.dart';

Map<String, PanelUses> panelUsesByResource(List<PanelRow> rows) => {
  for (final row in rows)
    if (row.resource case final resource?)
      if (switch (row) {
            CounterRow() => row.uses,
            PoolRow() => row.uses,
            DieRow() => row.uses,
            _ => null,
          }
          case final uses?)
        resource: uses,
};
