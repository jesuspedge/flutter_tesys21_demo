[English](README.md) · **Español**

# Pokédex

Un Pokédex en Flutter construido sobre [PokeAPI](https://pokeapi.co).
Incluye un listado paginado de Pokémon con búsqueda, *debounce* y
ordenamiento, una pantalla de detalle con estadísticas base, atributos físicos y
movimientos, temas claro y oscuro, localización en inglés y español, e ícono de
aplicación y splash nativo personalizados.

El código está organizado como una arquitectura por capas repartida en cuatro
paquetes locales, de modo que cada capa se pueda probar de forma
aislada.

---

## Requisitos

| | Versión |
|---|---|
| Flutter | `3.44.6` (stable) |
| Dart | `3.12.2` |

Todos los `pubspec.yaml` del repositorio declaran `sdk: ^3.12.2`, y `.metadata`
fija la revisión de Flutter con la que se creó el proyecto (`ee80f08b`).
Verifica la tuya con `flutter --version`.

## Plataformas compatibles

Solo están configurados **Android** e **iOS**.

El proyecto de iOS está integrado con **Swift Package Manager** (referencia
`FlutterGeneratedPluginSwiftPackage`), por lo que compilar para iOS requiere
tener activado el flag de SPM — ver [Cómo ejecutarlo](#cómo-ejecutarlo).

## Cómo ejecutarlo

```sh
flutter config --enable-swift-package-manager   # una vez, global — requerido para iOS
flutter pub get
flutter run
```

`flutter config --enable-swift-package-manager` es un ajuste global de una sola
vez (persiste entre proyectos); el proyecto de iOS depende de Swift Package
Manager para resolver sus plugins. No afecta a Android, así que ejecutarlo es
inofensivo de todos modos.

Fuera de eso, **no hace falta ningún paso de generación de código**, el porqué
está en
[Nota sobre los archivos generados](#nota-sobre-los-archivos-generados).

### Ejecutar en un dispositivo iOS físico

El **simulador** no necesita configuración adicional. Para un **dispositivo
físico**, el repositorio se entrega a propósito con la **firma de equipo vacía**,
así que abre `ios/Runner.xcworkspace` en Xcode y, en **Runner → Signing & Capabilities**, 
selecciona tu propio **Team**. Si el identificador de paquete de
ejemplo `com.example.flutterTesys21Demo` choca con una app existente en tu
cuenta, cámbialo también. La firma ya está en **Automatic**, así que ese es el
único paso.

## Pruebas

132 pruebas entre la app y los cuatro paquetes, todas en verde:

```sh
flutter test                                      # app                — 43 pruebas
(cd packages/app_core           && dart test)     # app_core           — 15 pruebas
(cd packages/pokemon_api_client && dart test)     # cliente de API     — 28 pruebas
(cd packages/pokemon_repository && dart test)     # repositorio        — 38 pruebas
(cd packages/app_ui             && flutter test)  # sistema de diseño  —  8 pruebas
```

Y el linter:

```sh
flutter analyze                                   # 0 problemas
```

Nota la diferencia entre `dart test` y `flutter test`: `app_core`,
`pokemon_api_client` y `pokemon_repository` son **Dart puro** y no dependen de
Flutter, así que corren sobre la VM de Dart (lo cual es más rápido y además es
una garantía estructural de que nada relacionado a UI se filtró a la capa
de dominio o de datos). Solo `app_ui` (y la app misma) necesita `flutter test`.

La cobertura abarca la serialización de los modelos, el mapeo de errores del
cliente de API, las reglas de negocio del repositorio, todos los bloc/cubit
(mediante `bloc_test`), el `BlocObserver` y los widgets principales.

## Nota sobre los archivos generados

⚠️ **Los archivos `*.g.dart` están versionados en este repositorio a propósito,
y esa *no* es la práctica habitual.**

En un repositorio de equipo normal, la salida de `build_runner` se trata como un
artefacto de compilación: se ignora en git y se regenera en CI antes de analizar
y probar. Aquí están versionados por una sola razón, que tú,
puedas clonar el repositorio y ejecutarlo de inmediato, sin ningún paso de
generación de código ni un muro de subrayados rojos en el IDE mientras
`build_runner` arranca. Hacerlo de la forma correcta habría implicado ejecutar
el generador en dos lugares distintos (la raíz y `packages/pokemon_api_client`),
porque el proyecto no tiene una herramienta de monorepo que lo propague.

Los archivos generados son:

- `packages/pokemon_api_client/lib/src/models/*.g.dart` — códecs JSON de
  `json_serializable` para los DTO de la API.
- `lib/router/app_router.g.dart` — rutas con tipado seguro de
  `go_router_builder`.

Están excluidos del análisis en `analysis_options.yaml`, así que no aportan
ruido al linter. Para regenerarlos:

```sh
dart run build_runner build --delete-conflicting-outputs
(cd packages/pokemon_api_client && dart run build_runner build --delete-conflicting-outputs)
```

Las localizaciones bajo `lib/l10n/gen/` sí siguen la convención: **están**
ignoradas en git, porque `pubspec.yaml` define `generate: true`, lo que hace que
`flutter pub get` las regenere automáticamente. También puedes forzarlo con
`flutter gen-l10n`.

---

## Arquitectura

Cuatro capas, con dependencias que apuntan en una sola dirección. Cada capa es
un paquete aparte (o, para las dos capas del lado de la app, una parte separada
de `lib/`), de modo que una dependencia ilegal es un error de compilación y no
un comentario en la revisión de código.


| Paquete | Capa | Responsabilidad | Puede depender de |
|---|---|---|---|
| [`pokemon_api_client`](packages/pokemon_api_client) | Datos | Realiza las peticiones HTTP con Dio y decodifica las respuestas en DTO tipados. Traduce los fallos de transporte a `PokemonApiException` / `NetworkException`. **No** contiene lógica de negocio. | Dio, `json_annotation` |
| [`pokemon_repository`](packages/pokemon_repository) | Dominio | La frontera del producto. Posee las reglas de negocio y traduce los DTO a modelos de dominio (`Pokemon`, `PokemonSummary`, `PokemonPage`, `PokemonType`, `PokemonSort`). | `pokemon_api_client`, `app_core` |
| `lib/` | Lógica de negocio + presentación | Blocs/cubits y widgets. | `pokemon_repository`, `app_ui`, `app_core` |
| [`app_ui`](packages/app_ui) | Sistema de diseño | Colores, espaciados, radios, tipografía, tema y widgets *genéricos*. Sin widgets específicos del producto. | Solo Flutter |
| [`app_core`](packages/app_core) | Compartido | Extensiones de Dart agnósticas del framework. Deliberadamente libre de Flutter para que la capa de dominio también pueda usarlo. | Solo Dart |

### Composición

`lib/app/app.dart` es el **único** archivo de `lib/` que importa la capa de
datos, y el único lugar donde se conecta el grafo de dependencias:

```dart
RepositoryProvider(
  create: (_) => PokemonRepository(apiClient: PokemonApiClient()),
  ...
)
```

Todos los widgets y blocs por debajo reciben el `PokemonRepository` mediante
`context.read<PokemonRepository>()` y nunca ven `PokemonApiClient`, `Dio` ni un
solo DTO de la API. Cambiar la fuente de datos (otra API, una caché local, un
mock) significa cambiar una línea en un archivo.

### Gestión de estado

| Clase | Tipo | Propósito |
|---|---|---|
| `PokemonListBloc` (`lib/pokemon_list/bloc/`) | Bloc | Listado paginado, buscable y ordenable |
| `PokemonDetailCubit` (`lib/pokemon_detail/cubit/`) | Cubit | Carga un Pokémon; avanza al anterior/siguiente en el mismo lugar |
| `AppSettingsCubit` (`lib/app/cubit/`) | Cubit | Preferencias de tema e idioma |

El listado es un **Bloc** y no un Cubit porque sus entradas son eventos
realmente discretos que necesitan comportamientos de concurrencia distintos,
expresados con los transformadores de `bloc_concurrency`:

- `PokemonListSearchChanged` → `restartable()`. Cada pulsación cancela el
  manejador en curso, así que la espera de 300 ms al inicio del manejador se
  convierte gratis en un *debounce*.
- `PokemonListNextPageRequested` → `droppable()`. Los eventos de scroll se
  disparan mucho más rápido de lo que carga una página; las peticiones
  sobrantes se descartan en vez de encolarse, de modo que un scroll rápido nunca
  puede pedir la misma página dos veces.

Ambas funcionalidades usan un estado con enum de status (`status`, más los datos
acumulados) en lugar de un estado sellado, porque la paginación tiene que
mantener vivos los Pokémon ya cargados, el orden activo y la búsqueda actual
*a través* de las transiciones de carga: la lista debe seguir en pantalla
mientras se carga la página siguiente.

Todos los blocs y cubits son observados por `AppBlocObserver`
(`lib/app/observer/`), registrado desde `bootstrap.dart` antes de `runApp`. Los
handlers que fallan llaman a `addError(error, stackTrace)` antes de emitir su
estado de error, así que el fallo actualiza la UI *y* llega al observer: el
punto donde se conectaría un servicio de reporte de errores. Las líneas de
create/change/transition/close solo se registran en builds de debug; los errores
siempre. `bootstrap` también instala `FlutterError.onError` y un handler de
`runZonedGuarded`, de modo que los errores del framework y los asíncronos no
capturados terminan en el mismo sitio.

### Ruteo

`go_router` con `go_router_builder` para rutas con tipado seguro
(`lib/router/app_router.dart`):

| Ruta | Path | Pantalla |
|---|---|---|
| `PokedexRoute` | `/` | Listado de Pokémon |
| `PokemonDetailRoute` | `/pokemon/:number` | Detalle de Pokémon |

La navegación es tipada, así que un parámetro de ruta no se puede escribir mal
ni olvidar: `PokemonDetailRoute(number: 25).go(context)`.

### Localización y temas

Los textos viven en archivos ARB bajo `lib/l10n/arb/` (`app_en.arb`,
`app_es.arb`) y se acceden mediante una extensión de `BuildContext` en
`lib/l10n/l10n.dart`:

```dart
Text(context.l10n.searchHint)
```

**Para agregar un texto:** añade la clave y su descripción `@clave` en
`app_en.arb`, tradúcela en `app_es.arb` y ejecuta `flutter pub get` (o
`flutter gen-l10n`).

**Para agregar un idioma:** coloca un `app_<código>.arb` junto a los demás y
añade el locale a `supportedLocales`; `flutter_localizations` hace el resto.

Tanto el tema como el idioma **siguen al dispositivo por defecto** y se pueden
sobrescribir dentro de la app desde la barra superior
(`lib/pokemon_list/widgets/app_settings_actions.dart`). Los temas provienen de
`AppTheme.light` / `AppTheme.dark` en `app_ui`, construidos a partir de los
tokens de diseño y no de colores escritos en línea.

---

## Decisiones de diseño clave

**El repositorio descarga el índice completo de Pokémon una vez y lo cachea.**
El endpoint de listado de PokeAPI no admite ni búsqueda ni ordenamiento: solo
recibe `limit` y `offset`. Ordenar por nombre o buscar en toda la Pokédex es,
por tanto, imposible únicamente con paginación del lado del servidor. En su
lugar, el repositorio descarga el índice completo de nombres y números en el
primer uso (~12 KB comprimidos, servidos desde CDN, menos que *una sola*
petición de detalle, y mucho más barato que las ~45 idas y vueltas paginadas) 
y luego busca, ordena y pagina en memoria.
`getPokemonSummaries()` está expresado por intención (`sort`, `query`, `page`,
`pageSize`), así que si algún día la API incorpora búsqueda del lado del
servidor, la implementación puede cambiar sin tocar a ningún llamador.

**Las formas alternativas se excluyen del índice.** PokeAPI asigna ids ≥ 10000 a
megaevoluciones y variantes regionales en lugar de números de la Pokédex
nacional. El resto de la app trata el número de un Pokémon como su número de
Pokédex (para el ruteo, las URL de las ilustraciones y el paso al
anterior/siguiente), así que esas entradas se filtran en la frontera del
repositorio en vez de dejar que un segundo significado de «número» se filtre a
la UI.

**Los datos se recortan en la frontera del dominio, no en los widgets.** Una
respuesta de detalle trae ~100 movimientos y descripciones en decenas de
idiomas. El repositorio conserva 3 movimientos y solo las descripciones en
`en`/`es`, convierte hectogramos y decímetros a kg y m, y colapsa los saltos de
línea y saltos de página que PokeAPI incrusta en las descripciones. La UI recibe
exactamente lo que muestra y nunca tiene que filtrar, convertir ni sanear.

**Las URL de las ilustraciones se derivan, no se piden.**
`pokemonArtworkUrl(number)` construye la URL del sprite de forma determinista a
partir del número de Pokédex, así que la pantalla de detalle puede mostrar la
imagen *antes* de que se resuelva la petición de detalle (que es justamente lo
que hace que la transición Hero desde el listado sea fluida).

**Las preferencias de la app son intencionalmente solo en memoria.** El tema y
el idioma se reinician al cerrar la app, momento en el que vuelven a mandar las
preferencias del dispositivo. Persistirlas habría implicado añadir una
dependencia de almacenamiento para un comportamiento que no forma parte de lo
que este proyecto busca demostrar.

**Esqueletos, no spinners.** Los estados de carga usan `AppShimmer` con widgets
esqueleto que tienen la forma del contenido real
(`pokemon_card_skeleton.dart`, `pokemon_detail_skeleton.dart`), para que el
layout no salte cuando llegan los datos.

**`#dc0a2d` está duplicado en los YAML del ícono y del splash.**
`AppColors.primary` es la fuente de verdad, pero Gradle y Xcode no pueden
resolver una constante de Dart, así que `flutter_launcher_icons.yaml` y
`flutter_native_splash.yaml` repiten el mismo rojo. Ambos archivos llevan un
comentario que lo advierte: si cambia el color de marca, hay que actualizar los
tres.

---

## Recursos de marca

Las ilustraciones del ícono y el splash están en `assets/branding/`. Son
archivos *fuente* de diseño, no recursos de tiempo de ejecución (nada los carga
en ejecución, por eso están deliberadamente fuera de la lista
`flutter: assets:`). [`assets/branding/README.md`](assets/branding/README.md)
documenta los tamaños de lienzo y zonas seguras exigidos, y por qué cada uno es
como es (iOS elimina el canal alfa de los íconos; Android solo muestra el 66%
interior de un *foreground* adaptativo; etc.).

Después de reemplazar cualquiera de ellos:

```sh
dart run flutter_launcher_icons
dart run flutter_native_splash:create
```

El logo que la app usa en ejecución está aparte, en
`packages/app_ui/assets/logo_white.png`.

---

## Estructura del proyecto

```
lib/
├── app/                     # Composición + cubit de preferencias
│   ├── cubit/
│   └── observer/            # BlocObserver de todos los blocs/cubits
├── l10n/                    # Archivos ARB, salida generada, context.l10n
├── pokemon_list/            # Funcionalidad: listado
│   ├── bloc/
│   ├── view/                # Page (cableado) + View (UI)
│   └── widgets/
├── pokemon_detail/          # Funcionalidad: detalle
│   ├── cubit/
│   ├── view/
│   └── widgets/
├── router/                  # Configuración de go_router
├── theme/                   # Mapeo tipo de Pokémon → color
├── bootstrap.dart           # Hooks de error + Bloc.observer, luego runApp
└── main.dart

packages/
├── app_core/                # Extensiones de Dart puro
├── app_ui/                  # Sistema de diseño
├── pokemon_api_client/      # Capa de datos
└── pokemon_repository/      # Capa de dominio
```

## Convenciones

- **Lints:** [`very_good_analysis`](https://pub.dev/packages/very_good_analysis)
  `^10.3.0`, un conjunto estricto de reglas, aplicado a la app y a cada paquete.
- **Separación Page / View:** cada pantalla tiene un `Page` que provee el bloc y
  un `View` que solo renderiza estado. El View se puede probar con widget tests
  contra un bloc simulado sin tocar el repositorio.
- **Barrel files:** cada funcionalidad y paquete expone un único punto de
  entrada, de modo que los imports nunca alcanzan `src/`.
- **Documentación:** las APIs públicas usan comentarios `{@template}` /
  `{@macro}`, así la explicación vive una sola vez junto a la declaración y se
  reutiliza en cada punto de uso.
