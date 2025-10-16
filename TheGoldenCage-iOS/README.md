# TheGoldenCage-iOS App Module

## Propósito

Este módulo representa la capa de presentación de la aplicación The Golden Cage, siguiendo los principios de Clean Architecture. Su función principal es proporcionar una interfaz de usuario SwiftUI que se comunica exclusivamente con el dominio a través del `GameController`.

## Arquitectura

### Clean Architecture Compliance
- **Vistas (Views/)**: Contienen únicamente lógica de presentación y UI
- **Controlador (Controller/)**: `GameController` actúa como el único punto de entrada al dominio
- **Sin lógica de dominio**: Toda la lógica de simulación, fórmulas de mercado y reglas de negocio residen en el paquete `GameDomain`

### Flujo de Datos

```
UI (RootView) ↔ GameController ↔ GameDomain
```

1. **UI → GameController**: Las vistas envían acciones del usuario (avanzar tick, realizar trades)
2. **GameController → GameDomain**: Delega toda la lógica al dominio
3. **GameDomain → GameController**: Retorna el estado actualizado
4. **GameController → UI**: Actualiza las propiedades `@Published` para reactividad

## Estructura de Archivos

```
TheGoldenCage-iOS/
├── Controller/
│   └── GameController.swift          # ObservableObject, orquestador del dominio
├── Views/
│   ├── RootView.swift               # Router principal con RouterView FNAF-style
│   ├── RouterView.swift             # Navegación horizontal con gestos y edge taps
│   └── Scenes/                      # Vistas de las tres escenas del juego
│       ├── SceneLeftView.swift      # Escena Izquierda - Noticias y Fin de Día
│       ├── SceneCenterView.swift    # Escena Central - Trading y SpriteKit
│       ├── SceneRightView.swift     # Escena Derecha - Tienda de Hacks
│       └── SpriteKit/               # Escenas SpriteKit
│           └── TradingScene.swift   # Escena principal de trading (1920x1080)
├── TheGoldenCage_iOSApp.swift       # Entry point de SwiftUI
├── news.json                        # Datos de noticias para el dominio
├── hacks.json                       # Datos de hacks para el dominio
├── GAMEDOMAIN_BIBLE.md              # Documentación completa del dominio
└── README.md                        # Este archivo
```

## Responsabilidades del GameController

### Estado Observable
- `currentPrice`: Precio actual del activo
- `cash`: Dinero disponible del jugador
- `currentTick`: Índice del tick actual
- `isSimulationRunning`: Estado de la simulación

### Métodos Públicos
- `startNewRun(seed:)`: Inicia nueva simulación con configuración por defecto
- `advanceTick()`: Avanza un tick en la simulación
- `performAction(_:)`: Ejecuta una acción de trading
- `stopSimulation()`: Detiene la simulación
- `resetSimulation()`: Reinicia la simulación

### Dependencias del Dominio
- `ContentRepository`: Cargador de archivos locales (news.json, hacks.json)
- `CurveService`: Servicio de curvas de precios
- `SimulationOrchestrator`: Orquestador principal de la simulación
- `SimulationConfig`: Configuración de la simulación

## Configuración por Defecto

```swift
SimulationConfig(
    seed: 12345,
    dayWeek: .day,
    initialCash: 10000.0,
    initialPrice: 100.0,
    tickCount: 1,
    maxStepPct: 0.05
)
```

## Cómo Ejecutar

1. **Abrir el proyecto**: Abrir `TheGoldenCage-iOS.xcodeproj` en Xcode
2. **Verificar dependencias**: El paquete `GameDomain` debe estar configurado como dependencia local
3. **Compilar**: Build and Run en el simulador de iOS
4. **Interactuar**: 
   - La simulación se inicia automáticamente al cargar la app
   - Usar "Advance Tick" para progresar la simulación
   - Observar cambios en precio y cash en tiempo real

## Navegación y Escenas

### Router Principal (RootView + RouterView)
- **FNAF-style Navigation**: Deslizamiento horizontal y taps de borde
- **Gestión de estado**: GameController como StateObject único
- **Inyección de dependencias**: EnvironmentObject para todas las escenas
- **Telemetría**: Tracking básico de cambios de pane

### Escenas Implementadas

#### SceneLeftView - Noticias y Fin de Día
- **Propósito**: Mostrar noticias del día y controles de fin de día
- **Funcionalidad actual**: Lista de noticias mock, botón "End Day" (deshabilitado)
- **Próximas iteraciones**: Integración con noticias reales del GameController

#### SceneCenterView - Trading y Visualización
- **Propósito**: Escena principal de trading con visualización de mercado
- **HUD Superior**: Tick, precio actual, cash disponible
- **SpriteKit Scene**: TradingScene implementada con resolución 1920x1080
- **HUD Inferior**: Reservado para controles de trading futuros
- **Orientación**: Landscape-only (iPhone e iPad)
- **Estética**: Fondo oscuro estilo "terminal" con grid de referencia

#### SceneRightView - Tienda de Hacks
- **Propósito**: Mostrar hacks disponibles y permitir compras
- **Funcionalidad actual**: Lista de hacks mock, botón "Purchase" (deshabilitado)
- **Categorización**: Hacks organizados por árbol (acquisition, filtering, manipulation)
- **Próximas iteraciones**: Integración con hacks reales del GameController

## SpriteKit Integration (Implementado en Tarea 3.3)

### SceneCenterView - TradingScene Implementada
- **TradingScene**: SKScene con resolución lógica 1920x1080
- **scaleMode**: AspectFill para llenar pantalla sin deformar
- **Framerate**: 60 FPS con monitor integrado
- **Contenedores**: backgroundNode, graphNode, hudNode preparados
- **Grid de referencia**: Líneas sutiles para confirmar escala

### Configuración de Orientación
- **iPhone**: Landscape-only (Left/Right)
- **iPad**: Landscape-only (Left/Right)
- **Safe Areas**: Respetadas para dispositivos con notch
- **HUD Positioning**: Fuera de safe areas, no cortado por notch

### Estructura del Layout (Landscape)
```
┌─────────────────────────────────────────────────────────────────┐
│                    Trading HUD Overlay                         │ ← Tick, Price, Cash
├─────────────────────────────────────────────────────────────────┤
│                                                                 │
│                                                                 │
│                    SpriteKit Scene (1920x1080)                 │ ← Área principal
│                  TradingScene con grid de referencia           │
│                                                                 │
│                                                                 │
├─────────────────────────────────────────────────────────────────┤
│                 Trading Controls (Futuro)                      │ ← Botones de trading
└─────────────────────────────────────────────────────────────────┘
```

### TradingScene - Características Técnicas
- **Resolución lógica**: 1920x1080 (16:9)
- **Background**: Negro con grid de referencia
- **Framerate monitoring**: Indicador FPS en tiempo real
- **Node containers**: Preparados para contenido futuro
- **Performance**: Optimizada para 60 FPS sin recreaciones

## Navegación FNAF-Style (Tarea 3.3.b)

### RouterView - Patrón de Navegación Inmersivo
- **Deslizamiento horizontal**: Pan gestures para cambiar entre panes
- **Edge tap zones**: Zonas táctiles invisibles en bordes (20pt)
- **Rubber-banding**: Efecto de rebote al arrastrar sin superar umbral
- **Transiciones suaves**: Animaciones spring con parallax

### Umbrales de Navegación
- **Distancia mínima**: 80 puntos para cambio de pane
- **Velocidad mínima**: 800 pts/s para cambio por velocidad
- **Zona de edge tap**: 20 puntos en cada borde lateral
- **Factor rubber-band**: 0.5 para atenuación visual

### Persistencia de TradingScene
- **Scene única**: TradingScene se crea una vez y persiste
- **No recreaciones**: La escena SpriteKit no se destruye al navegar
- **Performance optimizada**: 60 FPS mantenido durante navegación
- **Estado preservado**: GameController mantiene estado único

### Accesibilidad
- **VoiceOver**: Anuncios automáticos de cambio de pane
- **Edge controls**: Botones invisibles etiquetados para accesibilidad
- **Haptic feedback**: Vibración ligera al confirmar cambios

## Ticker Animado y Controles de Trading (Tarea 3.4)

### TradingScene - Ticker Implementado
- **Ventana deslizante**: Últimos 240 ticks (4 minutos) con buffer circular
- **Renderizado incremental**: Actualización de nodos sin recreación masiva
- **Price marker animado**: Círculo que cambia color según delta (+verde, -rojo)
- **Spark effects**: Efectos visuales para cambios de precio significativos
- **Reescalado suave**: Animación de 250ms cuando cambia el rango de precios

### Pipeline de Datos
- **GameController**: Mantiene ventana deslizante de MarketTickData
- **SceneCenter**: Observa cambios y envía deltas a TradingScene
- **TradingScene**: Actualiza gráfico incrementalmente sin recrear nodos
- **Determinismo**: La escena solo dibuja datos ya procesados por Domain

### Controles de Trading
- **Long/Short/Close**: Botones con cooldown de 500ms
- **Estado visual**: Botones habilitados/deshabilitados según posición
- **Feedback inmediato**: Animaciones y efectos visuales
- **HUD actualizado**: Tick, Price, P/L, Cash en tiempo real

### Performance Optimizada
- **60 FPS garantizado**: <400 nodos, actualización incremental
- **Node pooling**: Reutilización de SKShapeNodes existentes
- **Buffer circular**: Mantiene ventana fija sin crecimiento de memoria
- **Persistencia**: TradingScene no se recrea al navegar

## Próximos Pasos (Tarea 3.5)

- ✅ **Tarea 3.3 Completada**: SpriteKit implementado con TradingScene
- ✅ **Tarea 3.3.b Completada**: Router FNAF-style implementado
- ✅ **Tarea 3.4 Completada**: Ticker animado y controles de trading
- **Tarea 3.5**: Integrar trading real con Domain y mejorar feedback visual
- **Tarea 3.6**: Expandir funcionalidad de noticias con datos reales
- **Futuro**: Implementar compra de hacks en SceneRightView

## Convenciones

- **Ninguna lógica de dominio en vistas**: Solo presentación y manejo de eventos
- **Comunicación única vía GameController**: No hay acceso directo de UI a Domain
- **Estado reactivo**: Uso de `@Published` para actualizaciones automáticas de UI
- **Manejo de errores**: Delegado al dominio, UI solo muestra estados

## Notas Técnicas

- El `GameController` está marcado con `@MainActor` para asegurar actualizaciones de UI en el hilo principal
- Las dependencias del dominio se inicializan lazy para optimizar rendimiento
- **Documentación completa**: Consultar `GAMEDOMAIN_BIBLE.md` para detalles completos de la API del dominio
- **Tipos reales**: Utiliza los tipos reales de GameDomain según la documentación oficial

## Referencias

- **GameDomain Bible**: `GAMEDOMAIN_BIBLE.md` - Documentación completa del módulo de dominio
- **Arquitectura**: Clean Architecture con separación clara de responsabilidades
- **API Pública**: Según especificación en GameDomain Bible sección "API PÚBLICA"
