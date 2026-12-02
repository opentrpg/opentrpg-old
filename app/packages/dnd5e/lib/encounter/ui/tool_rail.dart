import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:opentrpg_core/core/theme/app_icon.dart';
import 'package:opentrpg_core/core/theme/icons.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';
import 'package:opentrpg_core/features/maps/ui/workbench/table_islands.dart';

/// The tools of the table, each in its own floating window, with the key
/// that opens it on the map table.
enum TableTool {
  initiative('Iniciativa', AppIcons.sword, 'I', LogicalKeyboardKey.keyI),
  characters('Personajes', AppIcons.users, 'P', LogicalKeyboardKey.keyP),
  documents('Documentos', AppIcons.scroll, 'D', LogicalKeyboardKey.keyD),
  npc('PNJ rápido', AppIcons.hood, 'G', LogicalKeyboardKey.keyG),
  images('Imágenes', AppIcons.screen, 'M', LogicalKeyboardKey.keyM),
  rolls('Tiradas', AppIcons.rune, 'H', LogicalKeyboardKey.keyH);

  const TableTool(this.label, this.icon, this.keyLabel, this.key);

  final String label;
  final AppIcons icon;
  final String keyLabel;
  final LogicalKeyboardKey key;

  static TableTool? ofKey(LogicalKeyboardKey key) {
    for (final tool in values) {
      if (tool.key == key) return tool;
    }
    return null;
  }
}

/// The bar of tools of the table: a narrow island on the left edge of the
/// map with a round button per tool (the open ones with an arcane ring).
/// A click opens the window in front, or closes it when it is already in
/// front ([onPick] decides). The island folds into one button.
class ToolRail extends StatelessWidget {
  const ToolRail({
    super.key,
    required this.tools,
    required this.open,
    required this.onPick,
    required this.folded,
    required this.onFold,
    this.footer,
  });

  final List<TableTool> tools;

  /// The tools whose window is open.
  final Set<TableTool> open;
  final ValueChanged<TableTool> onPick;
  final bool folded;
  final ValueChanged<bool> onFold;

  /// Below the tools (the help of the table).
  final Widget? footer;

  static const buttonSize = 44.0;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    if (folded) {
      return TableIsland(
        key: const Key('tool-rail-folded'),
        padding: const EdgeInsets.all(4),
        child: IconButton(
          key: const Key('tool-rail-unfold'),
          tooltip: 'Mostrar las herramientas',
          onPressed: () => onFold(false),
          icon: Icon(
            Icons.chevron_right,
            color: open.isEmpty ? tokens.bone : tokens.arcaneText,
          ),
        ),
      );
    }
    return TableIsland(
      key: const Key('tool-rail'),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final tool in tools)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: _RailButton(tool: tool, open: open.contains(tool), onTap: () => onPick(tool)),
            ),
          if (footer != null) ...[
            const SizedBox(height: 2),
            SizedBox(width: buttonSize - 12, child: Divider(height: 9, color: tokens.rune)),
            footer!,
          ],
          IconButton(
            key: const Key('tool-rail-fold'),
            tooltip: 'Plegar las herramientas',
            visualDensity: VisualDensity.compact,
            onPressed: () => onFold(true),
            icon: Icon(Icons.chevron_left, size: 20, color: tokens.boneMuted),
          ),
        ],
      ),
    );
  }
}

class _RailButton extends StatelessWidget {
  const _RailButton({required this.tool, required this.open, required this.onTap});

  final TableTool tool;
  final bool open;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Tooltip(
      message: '${tool.label} · ${tool.keyLabel}',
      preferBelow: false,
      child: Semantics(
        button: true,
        toggled: open,
        label: tool.label,
        child: Material(
          color: open ? tokens.arcane.withValues(alpha: 0.25) : tokens.stoneRaised,
          shape: CircleBorder(
            side: BorderSide(color: open ? tokens.arcane : tokens.rune, width: open ? 2 : 1),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            key: Key('tool-rail-${tool.name}'),
            onTap: onTap,
            child: SizedBox.square(
              dimension: ToolRail.buttonSize,
              child: Center(child: AppIcon(tool.icon, size: 22, color: tokens.bone)),
            ),
          ),
        ),
      ),
    );
  }
}

/// A line of the help of a tool: a button (or a key) and what it does.
typedef ToolHelpLine = ({String what, String does});

/// The short card of each tool ("?" on its window): what it is for, what
/// each button does and its keys.
({String purpose, List<ToolHelpLine> buttons, List<ToolHelpLine> keys}) toolHelp(TableTool tool) =>
    switch (tool) {
      TableTool.initiative => (
        purpose: 'El orden del combate: quién juega y cuándo, con la vida de cada uno.',
        buttons: [
          (what: 'Siguiente turno', does: 'pasa al que sigue; el primero, si aún no empezó.'),
          (what: 'Tirar iniciativa', does: 'tira la de los monstruos y los PNJ; la de los jugadores se escribe en su fila.'),
          (what: 'Terminar combate', does: 'saca a los monstruos y deja al grupo listo para el próximo.'),
          (what: 'Filtro', does: 'muestra solo a los aliados, los neutrales o los enemigos.'),
          (what: 'Una fila', does: 'abre su hoja a la derecha; Ctrl+clic suma otro y Mayús+clic, un tramo.'),
          (what: '+ Monstruo, + PNJ, + Personaje', does: 'suman combatientes.'),
        ],
        keys: [
          (what: 'I', does: 'abrir o cerrar esta ventana'),
          (what: 'T / Mayús+T', does: 'siguiente turno / turno anterior'),
          (what: 'Mayús+I', does: 'tirar la iniciativa'),
          (what: 'Esc', does: 'cerrar la hoja abierta'),
        ],
      ),
      TableTool.characters => (
        purpose: 'Los personajes de la campaña: primero los jugadores, después los PNJ.',
        buttons: [
          (what: '+', does: 'suma al personaje al combate.'),
          (what: 'En combate', does: 'ya está peleando: no se suma dos veces.'),
        ],
        keys: [(what: 'P', does: 'abrir o cerrar esta ventana')],
      ),
      TableTool.documents => (
        purpose: 'Los PDF de la biblioteca, con los recomendados para la campaña primero.',
        buttons: [
          (what: 'Buscar documento', does: 'filtra la lista por título.'),
          (what: 'Un documento', does: 'lo abre aquí, con sus páginas, el zoom y "Ir a la página".'),
          (what: 'Lupa', does: 'busca palabras dentro del PDF.'),
          (what: 'Volver a la lista', does: 'regresa a los documentos; al cerrar y abrir sigue en el mismo.'),
        ],
        keys: [
          (what: 'D', does: 'abrir o cerrar esta ventana'),
          (what: 'Ctrl+F', does: 'buscar en el PDF abierto'),
        ],
      ),
      TableTool.npc => (
        purpose: 'Un PNJ inventado en un momento: nombre y raza, para cuando los jugadores preguntan.',
        buttons: [
          (what: 'Otro', does: 'inventa otro nombre (y otra raza, si no está fija).'),
          (what: 'Candado', does: 'fija la raza: "Otro" solo cambia el nombre.'),
          (what: 'Guardar', does: 'crea el PNJ en la campaña; la clase y el resto se completan en su hoja.'),
        ],
        keys: [(what: 'G', does: 'abrir o cerrar esta ventana')],
      ),
      TableTool.images => (
        purpose: 'Imágenes de esta compu (retratos, objetos, edificios) para mostrar en el proyector. '
            'La lista se guarda en esta compu para la campaña; no se sube al servidor.',
        buttons: [
          (what: 'Agregar imagen de la compu', does: 'elige un archivo y lo suma a la lista.'),
          (what: 'Una imagen', does: 'la muestra entera en el proyector, que tiene que estar prendido (se prende con "Llevar a la mesa" en el mapa). La que está en la mesa tiene el borde violeta.'),
          (what: 'La imagen en la mesa', does: 'otro toque la quita: vuelve el mapa que había, o la pantalla de espera.'),
          (what: 'X', does: 'la quita de la lista (el archivo no se toca).'),
          (what: 'Llevar a la mesa', does: 'en el mapa, vuelve a poner el mapa en el proyector.'),
        ],
        keys: [(what: 'M', does: 'abrir o cerrar esta ventana')],
      ),
      TableTool.rolls => (
        purpose: 'El historial de las tiradas de los jugadores, en vivo: quién tiró, para qué y cuánto sacó, '
            'con la hora. El servidor recuerda las últimas de la campaña hasta que se reinicia.',
        buttons: [
          (what: 'Número a la derecha', does: 'el total; dorado si fue crítico, rojo si fue pifia.'),
          (what: 'Debajo del nombre', does: 'la hora, la expresión y los dados que salieron.'),
        ],
        keys: [(what: 'H', does: 'abrir o cerrar esta ventana')],
      ),
    };

/// The card of "?" of the window of [tool].
Future<void> showToolHelp(BuildContext context, TableTool tool) {
  final help = toolHelp(tool);
  return showDialog<void>(
    context: context,
    builder: (context) {
      final theme = Theme.of(context);
      final tokens = context.tokens;
      Widget line(ToolHelpLine l, {bool key = false}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: key ? l.what : '${l.what}: ',
                style: theme.textTheme.labelLarge?.copyWith(color: key ? tokens.emberText : tokens.bone),
              ),
              if (key) const TextSpan(text: '  '),
              TextSpan(text: l.does),
            ],
          ),
        ),
      );
      return AlertDialog(
        key: Key('tool-help-${tool.name}'),
        title: Row(
          children: [
            AppIcon(tool.icon, size: 22, color: tokens.boneMuted),
            const SizedBox(width: 10),
            Expanded(child: Text(tool.label)),
          ],
        ),
        content: SizedBox(
          width: 420,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(help.purpose),
                const SizedBox(height: 12),
                for (final b in help.buttons) line(b),
                const SizedBox(height: 4),
                line((
                  what: 'Chinche',
                  does: 'la fija en el panel al costado del mapa, debajo de las que ya están ahí (sin panel, '
                      'se abre del lado más cercano); el mapa se achica una sola vez para dejarle lugar. '
                      'Otra vez, la suelta y vuelve a flotar donde estaba.',
                )),
                line((
                  what: 'La ventana',
                  does: 'se mueve por el título y cambia de tamaño por la esquina; fijada, por los divisores '
                      'del panel. Siempre recuerda dónde quedó, su tamaño y si estaba abierta.',
                )),
                const SizedBox(height: 12),
                Text('Atajos', style: theme.textTheme.titleSmall),
                const SizedBox(height: 4),
                for (final k in help.keys) line(k, key: true),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cerrar')),
        ],
      );
    },
  );
}
