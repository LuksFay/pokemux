# Pokemux

Pokemux es un juego de Pokémon por terminal para Termux, escrito completamente en Bash. Actualmente es un prototipo que permite seleccionar dos Pokémon al azar y simular un combate automático entre ellos usando datos de la [PokeAPI](https://pokeapi.co/).

## Requisitos previos

Pokemux depende de las siguientes herramientas externas:

| Herramienta | Por qué se necesita | Instalación en Termux |
|-------------|-------------------|----------------------|
| **krabby** | Genera sprites ASCII de Pokémon aleatorios (`krabby random`) | `pkg install rust && cargo install krabby` |
| **curl** | Consulta la PokeAPI para obtener stats, tipos y movimientos | `pkg install curl` |
| **jq** | Procesa las respuestas JSON de la PokeAPI | `pkg install jq` |
| **bash** | El juego entero está escrito en Bash (v4+) | ya viene instalado |

### Instalación de krabby

krabby es la dependencia principal: sin ella no se pueden generar los Pokémon para el combate. Se instala vía Cargo (el gestor de paquetes de Rust):

```bash
pkg install rust
cargo install krabby
```

Asegurate de que `~/.cargo/bin` esté en tu `PATH`. Podés agregar esta línea a tu `~/.zshrc` o `~/.bashrc`:

```bash
export PATH="$HOME/.cargo/bin:$PATH"
```

Verificá que quedó bien instalado:

```bash
krabby --help
```

### Instalación de curl y jq

```bash
pkg install curl jq
```

## Cómo jugar

```bash
cd ~/Pokemux
bash pokemon_select.sh
```

El flujo del juego es:

1. **Banner animado** — logo de Pokémon aparece centrado y sube hacia arriba.
2. **Intro del Prof. Oak** — diálogo con arte ASCII y opción de aceptar/rechazar la misión.
3. **Selección de Pokémon** — se generan dos Pokémon aleatorios (vía `krabby random`).
4. **Menú** — elegís entre *Batallar* o *Huir*.
5. **Combate automático** — los Pokémon pelean usando stats reales, tipos y movimientos obtenidos de la PokeAPI. El que tenga mayor velocidad ataca primero. Hay daño STAB, golpes críticos y probabilidad de fallo.

## Estructura del proyecto

| Archivo | Descripción |
|---------|-------------|
| `pokemon_banner.sh` | Muestra el banner animado de Pokémon |
| `pokemon_oak_intro.sh` | Escena del Profesor Oak con selector de misión |
| `pokemon_select.sh` | **Entrypoint** — orquesta todo: banner, intro, selección de Pokémon y combate |
| `pokemon_battle.sh` | Motor de combate automático 1vs1 con stats reales |

## Roadmap / ideas futuras

- [ ] Empacar Pokemux como un paquete instalable (`.deb`, AUR, etc.)
- [ ] Menú de selección manual de Pokémon (elegir entre varios generados)
- [ ] Sistema de tipos con tabla de efectividad real
- [ ] Animaciones de combate más vistosas (sprites animados)
- [ ] Guardado de progreso / historial de combates
- [ ] Traducción a otros idiomas
