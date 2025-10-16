# 🎮 THE GOLDEN CAGE - GAMEDOMAIN BIBLE

**La Biblia Completa del Módulo de Lógica de Juego**

---

## 📖 **ÍNDICE**

1. [**VISIÓN GENERAL**](#-visión-general)
2. [**ARQUITECTURA**](#-arquitectura)
3. [**MODELOS DE DATOS**](#-modelos-de-datos)
4. [**SISTEMAS CENTRALES (CORE)**](#-sistemas-centrales-core)
5. [**SISTEMAS DE JUEGO**](#-sistemas-de-juego)
6. [**CONTENIDO DEL JUEGO**](#-contenido-del-juego)
7. [**FLUJOS DE DATOS**](#-flujos-de-datos)
8. [**API PÚBLICA**](#-api-pública)
9. [**EJEMPLOS DE USO**](#-ejemplos-de-uso)
10. [**TESTING**](#-testing)
11. [**GLOSARIO TÉCNICO**](#-glosario-técnico)
12. [**DECISIONES ARQUITECTÓNICAS**](#-decisiones-arquitectónicas)

---

## 🎯 **VISIÓN GENERAL**

### **¿Qué es GameDomain?**

GameDomain es el **núcleo lógico puro** de **The Golden Cage**, un juego roguelike de trading financiero y hacking para iOS. Este módulo contiene **TODA** la lógica de negocio del juego, diseñado bajo principios de **Clean Architecture**.

### **Características Fundamentales**

- 🔒 **Engine-Agnostic**: Sin dependencias de SpriteKit, SwiftUI o frameworks de Apple
- 🎲 **Determinista**: Completamente reproducible usando seeds
- 📊 **Data-Driven**: Contenido cargado desde JSON con validación estricta
- 🧪 **Testeable**: Diseñado para testing unitario exhaustivo
- 🏗️ **Clean Architecture**: Separación clara de responsabilidades
- 🚀 **Thread-Safe**: Todos los componentes son Sendable

### **Propósito del Juego**

El jugador vive ciclos ("días") donde:
1. **Analiza noticias** que afectan el mercado
2. **Realiza operaciones** (long/short) basadas en información
3. **Compra hacks** que le dan ventajas estratégicas
4. **Evalúa rendimiento** al final de cada día

---

## 🏗️ **ARQUITECTURA**

### **Estructura del Proyecto**

```
Sources/GameDomain/
├── Models/                    # 📊 Entidades de Dominio
│   ├── Enums.swift           # Tipos básicos (Sentiment, HackTree, etc.)
│   ├── NewsEvent.swift       # Eventos de noticias del mercado
│   ├── Hack.swift           # Hacks y ventajas del jugador
│   ├── Position.swift       # Posiciones de trading
│   ├── MarketTick.swift     # Ticks discretos del mercado
│   ├── Objective.swift      # Objetivos del run
│   ├── RunState.swift       # Estado completo del juego
│   └── EffectSpec.swift     # Especificaciones de efectos
├── Core/                     # 🔧 Servicios Centrales
│   ├── RNG/                 # Generador determinista
│   │   └── RNGService.swift # PCG32 implementation
│   ├── Content/             # Carga y validación
│   │   ├── ContentRepository.swift
│   │   └── ContentLoader.swift
│   └── Save/               # Persistencia
│       ├── SaveCodec.swift
│       └── ExampleUsage.swift
├── Systems/                  # ⚙️ Lógica de Negocio
│   ├── TickerModel.swift    # Simulación de mercado
│   ├── TradeSystem.swift    # Operaciones financieras
│   ├── NewsDirector.swift   # Generación de noticias
│   ├── EffectEngine.swift   # Aplicación de hacks
│   ├── CurveService.swift   # Progresión de dificultad
│   ├── MarketTranslator.swift # Traducción noticias→mercado
│   └── SimulationOrchestrator.swift # Orquestador principal
├── Content/                  # 📁 Datos del Juego
│   ├── news.json           # Catálogo de noticias
│   ├── hacks.json          # Catálogo de hacks
│   └── README.md           # Documentación de contenido
└── DOCS/                    # 📚 Documentación
    ├── ARCHITECTURE.md
    ├── DATAFLOW.md
    ├── GLOSSARY.md
    └── DECISIONS.md
```

### **Principios Arquitectónicos**

#### **1. Clean Architecture**
```
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│   External      │    │   Core          │    │   Models        │
│   (JSON, Files) │───►│   (Services)    │───►│   (Entities)    │
└─────────────────┘    └─────────────────┘    └─────────────────┘
```

#### **2. Determinismo por Seed**
- **Mismo seed** = **Mismo resultado** (100% reproducible)
- **Debugging**: Capacidad de reproducir bugs específicos
- **Multiplayer futuro**: Sincronización determinista
- **Testing**: Tests deterministas y confiables

#### **3. Data-Driven Design**
- **Contenido JSON**: Noticias, hacks y configuración en archivos
- **Validación estricta**: Contenido validado en tiempo de carga
- **Extensibilidad**: Nuevo contenido sin cambios de código
- **Modding**: Potencial para contenido de la comunidad

---

## 📊 **MODELOS DE DATOS**

### **Enums Fundamentales**

```swift
public enum Sentiment: String, Codable, Sendable {
    case positive    // Aumenta precio
    case negative    // Disminuye precio
    case neutral     // Sin efecto directo
}

public enum HackTree: String, Codable, Sendable {
    case acquisition    // Hacks de adquisición de información
    case filtering      // Hacks de filtrado de ruido
    case manipulation   // Hacks de manipulación del mercado
}

public enum HackType: String, Codable, Sendable {
    case passive    // Efecto continuo
    case exploit    // Efecto activable
}
```

### **Entidades Principales**

#### **NewsEvent** - Eventos de Noticias
```swift
public struct NewsEvent: Codable, Sendable, Equatable, Hashable {
    public let id: String                    // Identificador único
    public let category: String              // company, sector, macro, blackSwan
    public let sector: String?               // tech, finance, health, energy
    public let sentiment: Sentiment          // positive, negative, neutral
    public let magnitudePct: Double          // -1.0...1.0 (impacto en precio)
    public let durationTicks: Int            // Duración del efecto
    public let volMod: Double                // -1.0...1.0 (modificador volatilidad)
    public let tags: [String]                // Tags para filtrado
    public let contentVersion: Int           // Versión del contenido
}
```

#### **Hack** - Ventajas del Jugador
```swift
public struct Hack: Codable, Sendable, Equatable, Hashable {
    public let id: String                    // Identificador único
    public let tree: HackTree               // acquisition, filtering, manipulation
    public let type: HackType               // passive, exploit
    public let name: String                 // Nombre del hack
    public let description: String          // Descripción del efecto
    public let effects: [EffectSpec]        // Lista de efectos
    public let cost: Int                    // Costo en moneda del juego
    public let contentVersion: Int          // Versión del contenido
}
```

#### **Position** - Posiciones de Trading
```swift
public struct Position: Codable, Sendable, Equatable, Hashable {
    public let symbol: String               // Símbolo del activo (ej: "INDEX")
    public let entry: Double                // Precio de entrada
    public let size: Double                 // Tamaño de la posición
    public let isShort: Bool                // true = short, false = long
}
```

#### **MarketTick** - Tick del Mercado
```swift
public struct MarketTick: Codable, Sendable, Equatable, Hashable {
    public let index: Int                   // Número de tick
    public let price: Double                // Precio actual
    public let delta: Double                // Cambio desde tick anterior
}
```

#### **RunState** - Estado Completo del Juego
```swift
public struct RunState: Codable, Sendable, Equatable, Hashable {
    public let seed: UInt64                 // Seed determinista
    public let day: Int                     // Día actual
    public let week: Int                    // Semana actual
    public let cash: Double                 // Dinero disponible
    public let positions: [Position]        // Posiciones abiertas
    public let activeHacks: [String]        // IDs de hacks activos
    public let objective: Objective         // Objetivo del run
    public let contentVersion: Int          // Versión del contenido
}
```

---

## 🔧 **SISTEMAS CENTRALES (CORE)**

### **RNGService** - Generador Determinista

**Propósito**: Proporcionar números aleatorios reproducibles usando algoritmo PCG32.

```swift
public final class RNGService: @unchecked Sendable {
    // Inicialización
    public init(seed: UInt64)
    
    // Generación de números
    public func nextInt(in range: Range<Int>) -> Int
    public func nextDouble() -> Double
    public func shuffle<T>(_ array: [T]) -> [T]
}
```

**Características**:
- **Algoritmo**: PCG32 (Permuted Congruential Generator)
- **Determinista**: Mismo seed = misma secuencia
- **Thread-safe**: Marcado como @unchecked Sendable
- **Performance**: Optimizado para uso intensivo

### **ContentRepository** - Carga y Validación

**Propósito**: Cargar y validar contenido JSON del juego.

```swift
public final class ContentRepository: @unchecked Sendable {
    // Inicialización
    public init(loader: @escaping (String) throws -> Data)
    
    // Carga de contenido
    public func loadNews() throws -> [NewsEvent]
    public func loadHacks() throws -> [Hack]
}
```

**Validaciones Aplicadas**:
- **IDs únicos**: No duplicados en cada catálogo
- **Rangos válidos**: magnitudePct ∈ [-1.0, 1.0], durationTicks > 0
- **Campos requeridos**: Todos los campos obligatorios presentes
- **Versiones**: contentVersion válida
- **Referencias**: Efectos de hacks válidos

### **SaveCodec** - Persistencia

**Propósito**: Guardar y cargar estado del juego de forma segura.

```swift
public struct SaveCodec {
    public init(storage: StorageAdapter)
    public func save(_ runState: RunState, to url: URL) throws
    public func load(from url: URL) throws -> RunState
}

public protocol StorageAdapter {
    func write(data: Data, to url: URL) throws
    func read(from url: URL) throws -> Data
    func fileExists(at url: URL) -> Bool
}
```

**Características**:
- **Escritura atómica**: Evita corrupción de datos
- **JSON encoding**: Configuración específica para estabilidad
- **Versionado**: Preparado para migraciones futuras
- **Thread-safe**: Operaciones seguras en concurrencia

---

## ⚙️ **SISTEMAS DE JUEGO**

### **TickerModel** - Simulación de Mercado

**Propósito**: Simular el comportamiento del precio del mercado por ticks discretos.

```swift
public struct TickerModel: Sendable {
    public init(initialPrice: Double, seed: UInt64, startTick: Int = 0) throws
    public mutating func advanceTick(
        params: inout TickerParams,
        activeImpacts: inout [ActiveEventImpact]
    ) -> MarketTick
}
```

**Fórmula de Precio**:
```
1. Ruido base: noise = price × baseVolatility × volatilityMultiplier × random(-1,1)
2. Impacto eventos: eventImpact = Σ(price × magnitude × decayFactor × direction)
3. Delta total: rawDelta = noise + eventImpact
4. Clamp: clampedDelta = clamp(rawDelta, -maxStep, +maxStep)
5. Nuevo precio: newPrice = max(0.0001, price + clampedDelta)
```

**Parámetros**:
- **baseVolatility**: Volatilidad base del mercado (ej: 0.005 = 0.5%)
- **volatilityMultiplier**: Multiplicador acumulado de eventos/hacks
- **maxStepPct**: Clamp máximo por tick (ej: 0.02 = ±2%)

### **TradeSystem** - Operaciones Financieras

**Propósito**: Manejar todas las operaciones de trading del jugador.

```swift
public struct TradeSystem: Sendable {
    public init(initialCash: Double, feeRate: Double, rng: RNGService) throws
    
    // Operaciones
    public mutating func goLong(symbol: String, size: Double, price: Double) throws
    public mutating func goShort(symbol: String, size: Double, price: Double) throws
    public mutating func closePosition(symbol: String) throws -> Double
    
    // Cálculos
    public func calculateUnrealizedPnL(currentPrices: [String: Double]) -> Double
    public func calculatePortfolioValue(currentPrices: [String: Double]) -> Double
}
```

**Validaciones**:
- **Fondos suficientes**: Cash >= requiredAmount
- **Tamaño válido**: size > 0
- **Precio válido**: price > 0
- **Sin duplicados**: Una posición por símbolo

**Cálculo P&L**:
- **Long**: P&L = (currentPrice - entryPrice) × size
- **Short**: P&L = (entryPrice - currentPrice) × size
- **Fees**: Se aplican al abrir/cerrar posiciones

### **NewsDirector** - Generación de Noticias

**Propósito**: Generar noticias proceduralmente basadas en el día/semana y parámetros de curva.

```swift
public struct NewsDirector: Sendable {
    public init(seed: UInt64, curve: CurveProviding, catalog: [NewsEvent]) throws
    
    // Generación
    public mutating func generateDailyNews(day: Int, week: Int) throws -> [NewsEvent]
    public func translateToImpacts(_ events: [NewsEvent]) throws -> [ActiveEventImpact]
}
```

**Algoritmo de Generación**:
1. **Parámetros de curva**: Obtiene parámetros para el día/semana
2. **Selección ponderada**: Selecciona eventos por categoría usando pesos
3. **Modulación**: Ajusta magnitudePct y durationTicks según curva
4. **Sectorización**: Asigna sectores aleatorios si no están definidos
5. **Filtrado**: Aplica filtros de hacks activos

### **EffectEngine** - Aplicación de Hacks

**Propósito**: Aplicar efectos de hacks activos al estado del juego.

```swift
public struct EffectEngine {
    public init(activeHacks: [Hack])
    
    // Aplicación de efectos
    public func apply(to params: inout TickerParams)
    public func modifyProfit(baseProfit: Double, position: Position) -> Double
    public func filterEvents(_ events: [NewsEvent], rng: RNGService) -> [NewsEvent]
}
```

**Efectos Implementados**:

#### **ModifyVolatility**
- **Función**: Modifica la volatilidad del mercado
- **Aplicación**: `volatilityMultiplier *= (1.0 + effectValue)`
- **Ejemplo**: value=0.15 → +15% volatilidad

#### **MultiplyPLOnShorts**
- **Función**: Multiplica ganancias en posiciones cortas
- **Aplicación**: Solo en posiciones `isShort = true`
- **Ejemplo**: value=1.5 → +50% ganancias en shorts

#### **IgnoreNegativeEvent**
- **Función**: Filtra eventos negativos probabilísticamente
- **Aplicación**: chance% de ignorar eventos negativos
- **Ejemplo**: chance=0.3 → 30% probabilidad de ignorar

### **CurveService** - Progresión de Dificultad

**Propósito**: Proporcionar parámetros de dificultad que progresan con el tiempo.

```swift
public struct CurveService: CurveProviding {
    public init() {}
    public func getCurveParams(day: Int, week: Int) -> CurveParams
}

public struct CurveParams: Codable, Sendable, Equatable {
    public let baseVolatility: Double
    public let dailyEventCountRange: ClosedRange<Int>
    public let weightsByCategory: [String: Double]
    public let magnitudeMultiplier: Double
    public let durationMultiplier: Double
    public let blackSwanProbability: Double
}
```

**Fórmulas de Progresión**:
- **baseVolatility**: Progresión logarítmica de 0.003 a 0.008
- **magnitudeMultiplier**: Progresión lineal de 1.0 a 1.5
- **blackSwanProbability**: Progresión exponencial de 0.02 a 0.15
- **weightsByCategory**: Transición suave entre pesos iniciales y finales

### **SimulationOrchestrator** - Orquestador Principal

**Propósito**: Coordinar todos los sistemas para ejecutar una simulación completa de un día.

```swift
public struct SimulationOrchestrator {
    public init(repository: ContentRepository, curve: CurveProviding)
    
    public func runDay(
        config: SimulationConfig,
        activeHackIDs: [String]
    ) throws -> SimulationResult
}
```

**Flujo de Simulación**:
1. **Carga contenido**: news.json y hacks.json
2. **Construye parámetros**: Obtiene CurveParams para día/semana
3. **Genera noticias**: NewsDirector crea eventos del día
4. **Aplica hacks**: EffectEngine modifica parámetros
5. **Simula ticks**: TickerModel avanza tick por tick
6. **Ejecuta estrategia**: TradeSystem procesa decisiones
7. **Retorna resultados**: SimulationResult con logs completos

---

## 📁 **CONTENIDO DEL JUEGO**

### **news.json** - Catálogo de Noticias

**Estructura**:
```json
[
  {
    "id": "NEWS_EMP_001",
    "category": "company",
    "sector": "tech",
    "sentiment": "positive",
    "magnitudePct": 0.12,
    "durationTicks": 4,
    "volMod": 0.08,
    "tags": ["earnings"],
    "contentVersion": 1
  }
]
```

**Categorías Disponibles**:
- **company**: Eventos específicos de empresas
- **sector**: Eventos que afectan sectores completos
- **macro**: Eventos macroeconómicos
- **blackSwan**: Eventos raros y extremos

**Sectores**:
- **tech**: Tecnología
- **finance**: Finanzas
- **health**: Salud
- **energy**: Energía

### **hacks.json** - Catálogo de Hacks

**Estructura**:
```json
[
  {
    "id": "HACK_ACQ_001",
    "tree": "acquisition",
    "type": "passive",
    "name": "Market Scanner",
    "description": "Aumenta la volatilidad base del mercado para detectar más oportunidades.",
    "effects": [
      {
        "id": "EFFECT_ACQ_001",
        "kind": "ModifyVolatility",
        "value": 0.15
      }
    ],
    "cost": 80,
    "contentVersion": 1
  }
]
```

**Árboles de Hacks**:
- **acquisition**: Información y detección
- **filtering**: Filtrado de ruido y eventos
- **manipulation**: Manipulación del mercado

---

## 🔄 **FLUJOS DE DATOS**

### **1. Flujo de Carga de Contenido**

```mermaid
sequenceDiagram
    participant App as iOS App
    participant CR as ContentRepository
    participant JSON as JSON Files
    participant Validation as Validation Logic
    
    App->>CR: loadNews() / loadHacks()
    CR->>JSON: read file
    JSON-->>CR: raw JSON data
    CR->>Validation: validate structure
    Validation-->>CR: validation result
    CR-->>App: [NewsEvent] / [Hack]
```

### **2. Flujo de Simulación de Día**

```mermaid
sequenceDiagram
    participant App as iOS App
    participant SO as SimulationOrchestrator
    participant ND as NewsDirector
    participant EE as EffectEngine
    participant TM as TickerModel
    participant TS as TradeSystem
    
    App->>SO: runDay(config, hackIDs)
    SO->>ND: generateDailyNews()
    ND-->>SO: [NewsEvent]
    SO->>EE: apply(hacks)
    EE-->>SO: modified params
    loop For each tick
        SO->>TM: advanceTick()
        TM-->>SO: MarketTick
        SO->>TS: execute strategy
        TS-->>SO: trade result
    end
    SO-->>App: SimulationResult
```

### **3. Flujo de Guardado/Carga**

```mermaid
sequenceDiagram
    participant App as iOS App
    participant SC as SaveCodec
    participant SA as StorageAdapter
    participant File as File System
    
    App->>SC: save(runState, url)
    SC->>SC: encode to JSON
    SC->>SA: write(data, url)
    SA->>File: atomic write
    File-->>SA: success
    SA-->>SC: success
    SC-->>App: success
    
    App->>SC: load(url)
    SC->>SA: read(url)
    SA->>File: read file
    File-->>SA: JSON data
    SA-->>SC: data
    SC->>SC: decode from JSON
    SC-->>App: RunState
```

---

## 🔌 **API PÚBLICA**

### **Punto de Entrada Principal**

```swift
// Configuración de simulación
let config = SimulationConfig(
    seed: 12345,
    day: 1,
    week: 1,
    initialCash: 10000.0,
    initialPrice: 100.0,
    tickCount: 50,
    maxStepPct: 0.02
)

// Orquestador principal
let orchestrator = SimulationOrchestrator(
    repository: contentRepository,
    curve: curveService
)

// Ejecutar simulación
let result = try orchestrator.runDay(
    config: config,
    activeHackIDs: ["HACK_ACQ_001", "HACK_FIL_002"]
)
```

### **APIs por Sistema**

#### **RNGService**
```swift
let rng = RNGService(seed: 12345)
let randomInt = rng.nextInt(in: 0..<100)
let randomDouble = rng.nextDouble()
let shuffled = rng.shuffle([1, 2, 3, 4, 5])
```

#### **ContentRepository**
```swift
let repository = ContentRepository(loader: fileLoader)
let news = try repository.loadNews()
let hacks = try repository.loadHacks()
```

#### **SaveCodec**
```swift
let storage = FileStorageAdapter()
let codec = SaveCodec(storage: storage)
try codec.save(runState, to: saveURL)
let loaded = try codec.load(from: saveURL)
```

#### **TradeSystem**
```swift
var tradeSystem = try TradeSystem(
    initialCash: 10000.0,
    feeRate: 0.001,
    rng: rng
)

try tradeSystem.goLong(symbol: "INDEX", size: 100, price: 100.0)
let pnl = tradeSystem.calculateUnrealizedPnL(currentPrices: ["INDEX": 105.0])
```

---

## 💡 **EJEMPLOS DE USO**

### **Ejemplo 1: Simulación Básica**

```swift
import GameDomain

// Setup inicial
let contentLoader = BundleContentLoader(bundle: .main)
let adapter = ContentLoaderAdapter(loader: contentLoader)
let repository = ContentRepository(loader: adapter.createLoaderFunction())
let curveService = CurveService()
let orchestrator = SimulationOrchestrator(repository: repository, curve: curveService)

// Configuración
let config = try SimulationConfig(
    seed: 12345,
    day: 1,
    week: 1,
    initialCash: 10000.0,
    initialPrice: 100.0,
    tickCount: 10,
    maxStepPct: 0.02
)

// Estrategia simple (no hace trading)
let strategy: Strategy = { tick, tradeSystem in
    return nil // No trading actions
}

// Ejecutar simulación
let result = try orchestrator.runDay(config: config, activeHackIDs: [])

// Resultados
print("Final Price: $\(result.finalPrice)")
print("Final Cash: $\(result.finalCash)")
print("Ticks: \(result.ticks.count)")
```

### **Ejemplo 2: Simulación con Trading Activo**

```swift
// Estrategia de trading
let tradingStrategy: Strategy = { tick, tradeSystem in
    // Comprar en dips grandes
    if tick.price < 95.0 {
        return .goLong(symbol: "INDEX", size: 50)
    }
    
    // Vender en pumps grandes
    if tick.price > 105.0 {
        return .goShort(symbol: "INDEX", size: 50)
    }
    
    // Cerrar posiciones al final
    if tick.index >= 9 {
        return .close(symbol: "INDEX")
    }
    
    return nil
}

let result = try orchestrator.runDay(config: config, activeHackIDs: [])
```

### **Ejemplo 3: Simulación con Hacks Activos**

```swift
// Hacks activos
let activeHackIDs = ["HACK_ACQ_001", "HACK_FIL_002"] // Market Scanner + Event Filter

let result = try orchestrator.runDay(
    config: config,
    activeHackIDs: activeHackIDs
)

// Los hacks afectan:
// - HACK_ACQ_001: +15% volatilidad del mercado
// - HACK_FIL_002: Ignora 30% de eventos negativos
```

---

## 🧪 **TESTING**

### **Estructura de Tests**

```
Tests/GameDomainTests/
├── RNGServiceTests.swift           # Tests de determinismo
├── ContentRepositoryTests.swift    # Tests de carga/validación
├── TickerModelTests.swift          # Tests de simulación
├── TradeSystemTests.swift          # Tests de trading
├── SimulationOrchestratorSimpleTests.swift # Tests de integración
└── Fixtures/
    ├── sample_news.json           # Datos de prueba
    └── sample_hacks.json          # Datos de prueba
```

### **Comandos de Testing**

```bash
# Ejecutar todos los tests
swift test

# Ejecutar tests específicos
swift test --filter RNGServiceTests

# Tests con información detallada
swift test --verbose

# Tests con coverage
swift test --enable-code-coverage
```

### **Tipos de Tests**

#### **Tests de Determinismo**
```swift
func testSameSeedProducesSameSequence() {
    let rng1 = RNGService(seed: 12345)
    let rng2 = RNGService(seed: 12345)
    
    let sequence1 = (0..<10).map { _ in rng1.nextInt(in: 0..<100) }
    let sequence2 = (0..<10).map { _ in rng2.nextInt(in: 0..<100) }
    
    XCTAssertEqual(sequence1, sequence2)
}
```

#### **Tests de Validación**
```swift
func testInvalidContentThrows() {
    let invalidJSON = """
    [
        {
            "id": "test",
            "magnitudePct": 2.0,  // Invalid: > 1.0
            "durationTicks": -1   // Invalid: < 0
        }
    ]
    """.data(using: .utf8)!
    
    XCTAssertThrowsError(try repository.loadNews())
}
```

#### **Tests de Integración**
```swift
func testSimulationProducesReasonableResults() {
    let result = try orchestrator.runDay(config: config, activeHackIDs: [])
    
    XCTAssertGreaterThan(result.finalPrice, 0)
    XCTAssertGreaterThan(result.finalCash, 0)
    XCTAssertEqual(result.ticks.count, config.tickCount)
}
```

---

## 📚 **GLOSARIO TÉCNICO**

### **Términos del Dominio**

| Término | Definición |
|---------|------------|
| **Tick** | Unidad discreta de tiempo en la simulación del mercado |
| **magnitudePct** | Porcentaje de impacto en el precio (-1.0 a 1.0) |
| **volMod** | Modificador de volatilidad (-1.0 a 1.0) |
| **durationTicks** | Número de ticks que dura un efecto |
| **Long Position** | Posición que gana cuando el precio sube |
| **Short Position** | Posición que gana cuando el precio baja |
| **Seed** | Número que determina la secuencia aleatoria |
| **Determinista** | Comportamiento reproducible con mismo input |
| **Content Version** | Versión del esquema de contenido JSON |
| **Black Swan** | Evento raro con impacto extremo |
| **P&L** | Profit & Loss (Ganancias y Pérdidas) |
| **Volatilidad** | Medida de variabilidad del precio |
| **Clamp** | Límite máximo de cambio por tick |

### **Términos Arquitectónicos**

| Término | Definición |
|---------|------------|
| **Clean Architecture** | Patrón de diseño con separación de capas |
| **Domain Layer** | Capa que contiene la lógica de negocio |
| **Data-Driven** | Diseño basado en datos externos (JSON) |
| **Thread-Safe** | Seguro para uso concurrente |
| **Sendable** | Protocolo de Swift para concurrencia |
| **Codable** | Protocolo para serialización JSON |
| **Determinismo** | Propiedad de reproducibilidad |
| **Inyección de Dependencias** | Patrón de diseño para testabilidad |

---

## 🏗️ **DECISIONES ARQUITECTÓNICAS**

### **ADR-001: JSON para Contenido**
- **Fecha**: Octubre 2025
- **Estado**: Aceptado
- **Decisión**: Usar JSON para contenido del juego
- **Justificación**: 
  - Fácil de editar sin recompilar
  - Validación estricta en tiempo de carga
  - Potencial para modding
  - Separación clara de datos y código

### **ADR-002: PCG32 para RNG**
- **Fecha**: Octubre 2025
- **Estado**: Aceptado
- **Decisión**: Implementar algoritmo PCG32
- **Justificación**:
  - Excelente calidad estadística
  - Performance superior a otros PRNGs
  - Fácil implementación en Swift
  - Determinismo garantizado

### **ADR-003: Domain Separado**
- **Fecha**: Octubre 2025
- **Estado**: Aceptado
- **Decisión**: GameDomain como Swift Package independiente
- **Justificación**:
  - Clean Architecture
  - Sin dependencias de Apple frameworks
  - Testeable independientemente
  - Reutilizable en diferentes plataformas

### **ADR-004: Validación Estricta**
- **Fecha**: Octubre 2025
- **Estado**: Aceptado
- **Decisión**: Validación exhaustiva de contenido
- **Justificación**:
  - Fail fast en errores de datos
  - Prevención de bugs en runtime
  - Documentación implícita de reglas
  - Calidad de datos garantizada

### **ADR-005: Thread-Safety**
- **Fecha**: Octubre 2025
- **Estado**: Aceptado
- **Decisión**: Todos los componentes son Sendable
- **Justificación**:
  - Seguridad en concurrencia
  - Compatibilidad con Swift concurrency
  - Prevención de race conditions
  - Mejor performance en multi-threading

---

## 🚀 **ROADMAP Y FUTURO**

### **Sprint 3 - Presentación (En Progreso)**
- ✅ Wiring básico con iOS app
- 🔄 Router de 3 escenas
- 🔄 Integración con SpriteKit
- 🔄 UI avanzada

### **Sprint 4 - Funcionalidades Avanzadas**
- 📋 Múltiples días/semanas
- 📋 Persistencia entre sesiones
- 📋 Estadísticas y métricas
- 📋 Más tipos de hacks

### **Sprint 5 - Polishing**
- 📋 Animaciones y efectos
- 📋 Sonido y música
- 📋 Optimizaciones de performance
- 📋 Testing de integración completo

---

## 📞 **CONTACTO Y SOPORTE**

### **Desarrollador Principal**
- **Carlos Cardona**
- **GitHub**: [theGoldenCage-ios](https://github.com/CarlosCardonaM/theGoldenCage-ios.git)

### **Recursos**
- **Documentación**: `/Sources/GameDomain/DOCS/`
- **Tests**: `/Tests/GameDomainTests/`
- **Ejemplos**: `/Sources/GameDomain/Examples/`

### **Comandos Útiles**
```bash
# Build
swift build

# Test
swift test

# Clean build
swift package clean
swift build

# Generate Xcode project
swift package generate-xcodeproj
```

---

**🎮 ¡Esta es la biblia completa del GameDomain! Úsala como referencia definitiva para entender, mantener y extender el núcleo lógico de The Golden Cage.**

---

*Última actualización: Octubre 16, 2025*  
*Versión del GameDomain: 1.0.0*  
*Swift Tools Version: 5.9*
