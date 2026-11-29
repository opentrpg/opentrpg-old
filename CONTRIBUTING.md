# Cómo contribuir a OpenTRPG

Las reglas del proyecto (privacidad, estructura, convenciones de código) están en `CLAUDE.md`.
Este documento fija cómo llega un cambio a `master`.

## Flujo: issue → rama → PR → fast-forward

1. **Issue primero.** Todo cambio empieza con un issue que describe qué pasa y qué se quiere.
2. **Rama `change/<nombre>`** desde `master`, con un nombre corto en inglés y en kebab-case
   (`change/initiative-dock`). Nada se commitea directo en `master`.
3. **Pull request** de esa rama a `master`:
   - el título tiene el formato de un commit (ver abajo), p. ej. `feat(encounter): dock windows to the side`;
   - el cuerpo sigue la plantilla (`.github/pull_request_template.md`) y lleva `Closes #<issue>`.
4. **A `master` por fast-forward.** Con los checks del PR en verde, `master` avanza a los mismos
   commits de la rama (`git push origin change/<nombre>:master`, sin `--force`). Nunca se usa el
   botón de merge de GitHub (ni merge, ni squash, ni rebase): así los commits que se revisaron son
   los que llegan, con el mismo hash. Si `master` avanzó, se rebasa la rama y se vuelven a correr
   los checks.

## Commits: Conventional Commits en inglés

```
<tipo>(<área opcional>)<! opcional>: <resumen en imperativo>

<cuerpo opcional: el porqué>

<pie opcional: BREAKING CHANGE: ...>
```

Tipos: `feat`, `fix`, `perf`, `docs`, `ci`, `test`, `refactor`, `style`, `chore`, `build`,
`revert`. El área es opcional y nombra la parte que cambia (`encounter`, `maps`, `desktop`,
`server`, `ci`…).

- **Un commit por cosa terminada**: compila, pasa los tests y se puede explicar sola.
- **El tipo sale de lo que cambia para quien usa la app**, no del archivo que se tocó: un arreglo
  visible es `fix` aunque solo cambie la UI; una pantalla nueva es `feat`. Si dudás entre dos, el
  mayor.
- **La versión sale del tipo** (`GitVersion.yml`, ADR 0008):

  | Commit | Versión |
  |---|---|
  | `<tipo>!:` o un pie `BREAKING CHANGE:` | mayor |
  | `feat` | menor |
  | `fix`, `perf` | parche |
  | el resto (`docs`, `ci`, `test`, `refactor`, `style`, `chore`, `build`, `revert`) | ninguna: no se publica release |

  Al llegar a `master`, la CI publica la release `vX.Y.Z` solo si algún commit nuevo subió la
  versión. Nadie edita versiones a mano.

## Sin rastros de IA ni datos personales

En commits, PR e issues no van:

- líneas `Co-Authored-By` de asistentes, "Generated with…", nombres de modelos ni enlaces a sesiones;
- datos personales: rutas locales, nombres de usuario o de máquina, correos, dominios o IPs reales
  (la regla de privacidad completa está en `CLAUDE.md`).

## PR de arreglos (`fix`)

El cuerpo de un PR que arregla algo justifica cuatro puntos:

1. **Por qué es un defecto**: qué hace hoy y qué debería hacer.
2. **Por qué no es una función nueva**: qué comportamiento ya prometido se recupera.
3. **A quién le pasa**: DM, jugador, administrador; en qué pantalla o situación.
4. **Qué mejora de forma comprobable**: el test que lo cubre o los pasos para verlo.
