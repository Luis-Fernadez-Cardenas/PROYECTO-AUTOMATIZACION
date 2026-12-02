# Línea de Jugos — Documentación técnica

**Proyecto:** `Linea-Jugos` · **Simulador:** Open Industry Project (OIP) · **Control:** PLC interno de OIP, programa `Main` en **Ladder** (IEC 61131-3 LD), scan de 10 ms
**Carpeta del proyecto:** `D:\SERIE --- 500\AUTOMATIZACION-II` · **Autor:** Luis Fernández · **Fecha:** 2 de diciembre de 2026

> Los gráficos de este documento están escritos en **Mermaid**. Se ven dibujados en GitHub, VS Code (con una extensión de Mermaid), Obsidian, Typora o pegando el código en <https://mermaid.live>. Cada gráfico también está suelto en la carpeta `diagramas/` como archivo `.mmd`. La sección 12 explica cómo abrirlos.

---

## Índice

1. [Descripción del proceso](#1-descripción-del-proceso)
2. [Tramos de la línea](#2-tramos-de-la-línea)
3. [Detalle de cada tramo](#3-detalle-de-cada-tramo)
4. [Arquitectura de control](#4-arquitectura-de-control)
5. [Lista de entradas y salidas](#5-lista-de-entradas-y-salidas)
6. [Programa del PLC en Ladder](#6-programa-del-plc-en-ladder)
7. [GRAFCET del proceso](#7-grafcet-del-proceso)
8. [Diagramas de secuencia](#8-diagramas-de-secuencia)
9. [Cronograma de un lote](#9-cronograma-de-un-lote)
10. [Pruebas y validación](#10-pruebas-y-validación)
11. [Operación](#11-operación)
12. [Cómo ver los gráficos](#12-cómo-ver-los-gráficos)

---

## 1. Descripción del proceso

La línea fabrica jugos con **base de leche** o **base de agua**, los embotella, los etiqueta según su tipo, los encajona, envuelve cada caja con film, la paletiza con un robot y la despacha en palé hacia el muelle.

Un lote se define en el panel con cuatro datos:

| Dato | Variable | Valor por defecto | Significado |
|---|---|---|---|
| Frutas | `frutas_seleccionadas` | 3 | Bits: 1 fresa, 2 mango, 4 piña (3 = fresa + mango) |
| Suplementos | `suplementos_seleccionados` | 1 | Bits: 1 proteína, 2 vitaminas |
| Botellas de leche | `lote_jugos_leche` | 4 | Botellas con base de leche |
| Botellas de agua | `lote_jugos_agua` | 6 | Botellas con base de agua |

Reglas del proceso:

- Primero se prepara la base de leche y luego la de agua. Cada base se **dosifica** (base, 20 % frutas, 10 % suplementos), se **mezcla** 6 s y se **embotella** a 0.5 L por botella.
- Cada botella lleva un **código de producto**: `base × 100 + frutas × 10 + suplementos`. Por ejemplo, 131 es leche con fresa + mango y proteína.
- La botella llena toma el **color del jugo** (crema la de leche, naranja la de agua). La etiquetadora le pone una **banda azul** (leche) o **roja** (agua).
- Una caja sale **solo llena**: **4 botellas** la de leche y **6** la de agua. Si sobran botellas, esperan en una caja nueva sin liberarse.
- Cada caja se envuelve con film, se cuenta por su color y el robot la pone en un palé. Un palé lleva **2 cajas**, o menos si es la última del lote, y sale al muelle.

---

## 2. Tramos de la línea

*Archivo: `diagramas/01_tramos_flujo.mmd`*

```mermaid
flowchart LR
  classDef tramo fill:#eef4fb,stroke:#3a6ea5,stroke-width:2px,color:#0b2545
  classDef ent fill:#fff4e0,stroke:#c77700,color:#3d2600
  classDef sal fill:#e9f7ef,stroke:#2e8b57,stroke-width:2px,color:#123d26
  classDef mando fill:#f3e8fd,stroke:#7b3fb3,color:#2b0a4a

  T0["<b>T0 · Mando</b><br/>Pulsador · Panel HMI · Baliza"]:::mando
  I1(["Ingredientes<br/>agua · leche · fresa · mango<br/>piña · proteína · vitaminas"]):::ent
  I2(["Botellas vacías"]):::ent
  I3(["Cajas vacías<br/>leche 400×300 · agua 600×400"]):::ent
  I4(["Palés vacíos<br/>1219×1016"]):::ent

  T1["<b>T1 · Dosificación y mezcla</b><br/>T-101 … T-107 → T-201"]:::tramo
  T2["<b>T2 · Embotellado</b><br/>C-101 · LL-101<br/>FT-101 · PT-101"]:::tramo
  T3["<b>T3 · Lectura y etiquetado</b><br/>Lector · ET-101"]:::tramo
  T4["<b>T4 · Clasificación y encajonado</b><br/>EL-101 · C-201 · C-301"]:::tramo
  T5["<b>T5 · Envoltura y conteo</b><br/>C-401 · sensor de color · EM-501"]:::tramo
  T6["<b>T6 · Paletizado</b><br/>R-601 · D-601"]:::tramo
  T7["<b>T7 · Transporte y despacho</b><br/>C-601 → muelle"]:::tramo
  O1(["Palé despachado<br/>1 caja de leche + 1 caja de agua<br/>envueltas"]):::sal

  I1 --> T1
  T1 -->|"jugo por tubería"| T2
  I2 --> T2
  T2 -->|"botella llena<br/>color del jugo"| T3
  T3 -->|"botella etiquetada<br/>banda azul o roja"| T4
  I3 --> T4
  T4 -->|"caja llena<br/>4 o 6 botellas"| T5
  T5 -->|"caja envuelta"| T6
  I4 --> T6
  T6 -->|"palé cargado"| T7
  T7 --> O1
  T0 -.->|"arranque · receta"| T1
```

| Tramo | Función | Equipos principales | Zona en planta (x, z en m) |
|---|---|---|---|
| **T0** Mando | Arranque, estado y receta | Panel HMI, pulsador de inicio, baliza | x 3 a 4.2, z 0 |
| **T1** Dosificación y mezcla | Preparar el jugo | Tanques T-101…T-107, mezclador T-201, tuberías | x −5 a 5.6, z −3 |
| **T2** Embotellado | Llenar botellas | Cinta C-101, alimentador, llenadora LL-101, FT-101, PT-101 | x 6 a 9, z 0 |
| **T3** Lectura y etiquetado | Leer el código y etiquetar | Lector de producto, etiquetadora ET-101 | x 11 a 12.6, z 0 |
| **T4** Clasificación y encajonado | Poner cada botella en la caja de su tipo | Encajonadora EL-101, cintas C-201 y C-301, dispensadores de cajas | x 14 a 16.6, z −1.1 a 1.2 |
| **T5** Envoltura y conteo | Envolver y contar cajas | Colector C-401, sensor de color, envolvedora EM-501 | x 14.2 a 20.5, z −2.6 |
| **T6** Paletizado | Pasar cada caja al palé | Robot R-601, tope y sensores de recogida, dispensador de palés D-601 | x 20 a 23.9, z −2.6 a −6.1 |
| **T7** Transporte y despacho | Llevar el palé al muelle | Línea de rodillos C-601, zona de despacho | x 12.7 a 23.4, z −6.1 |
| Auxiliar | Mesa de muestras | 2 cajas y 3 botellas de muestra (necesarias, ver T4) | x 3, z 2.2 |

---

## 3. Detalle de cada tramo

### T0 · Mando

- **Pulsador de inicio** (`BotonInicio`): arranca el lote con un flanco de subida. También arranca por software con `btn_iniciar`.
- **Panel HMI**: muestra el estado, los niveles, el caudal, las botellas llenas y las cajas completadas.
- **Baliza** (`Baliza`): 1 verde (línea en marcha), 2 ámbar (fin de lote), 4 roja (error: lote vacío).
- La señal interna **`linea`** vale 1 cuando el estado no es reposo ni error. Habilita todas las cintas y máquinas.

### T1 · Dosificación y mezcla

- 7 tanques con válvula: T-101 agua, T-102 leche, T-103 fresa, T-104 mango, T-105 piña, T-106 proteína, T-107 vitaminas. Cada uno publica su nivel (`Nivel…`, en %).
- Caudales cada 100 ms: base 0.4 L, cada fruta 0.1 L, cada suplemento 0.05 L. El tanque de base tiene 60 L y cada tolva 15 L.
- El mezclador T-201 (20 L) tiene `Agitador` y válvula de salida `V_Salida`, que se abre mientras la llenadora llena.
- El producto sube por la "Subida de producto", recorre la "Línea de producto" y baja a la llenadora por la **"Bajada a llenadora"**.

### T2 · Embotellado

- El **alimentador** suelta una botella vacía cada 6 s mientras falten botellas del lote y quepan en la caja en curso (`AlimentarBotella` / `BotellasDispensadas`).
- **Llenadora LL-101**: con la botella asentada 0.4 s en el tope (`SensorLlenado`), recibe `LL_Tipo` y `LL_Codigo` y llena 2.5 s (`LL_Llenar` → `LL_Lleno`).
- **FT-101** mide el caudal (12 L/min mientras llena) y **PT-101** la presión (0.2 a 1.7 bar, según el nivel del mezclador).

### T3 · Lectura y etiquetado

- El **lector de producto** lee el código de cada botella (`Lector_Lectura`, `Lector_Codigo` → `ultimo_codigo_leido`).
- **Etiquetadora ET-101**: con la botella asentada 0.4 s (`SensorEtiqueta`) etiqueta según el tipo (`ET_Etiquetar` → `ET_Hecho`, `ET_Tipo`).
- El tipo de cada botella entra en una **cola de 16 posiciones** y viaja con ella hasta la clasificación.

### T4 · Clasificación y encajonado

- La botella llega al **tope de clasificación** (`SensorClasif`, 3.5 s para asentarse).
- **Encajonadora EL-101** (pick-and-place cartesiano): recibe `EL_Destino` (1 leche, 2 agua) y `EL_Slot` (hueco en la caja). Con `EL_Tomar` la toma, la lleva y la **deja de pie** en su hueco, y responde con `EL_Hecho` y `EL_Listo`.
- **Cajas de leche** (C-201, 400×300, 2×2 huecos) y **cajas de agua** (C-301, 600×400, 2×3 huecos). Un dispensador suelta la caja, un tope la retiene y un sensor confirma la posición. Llena, el tope baja y la caja sale hacia C-401.
- *Decisión de diseño:* una botella que cae de la cinta a la caja se vuelca. Por eso existe la encajonadora en lugar de un desviador.
- *Mesa de muestras:* OIP tiene un fallo que hace desaparecer la siguiente botella cuando se destruye el último cuerpo de un tipo. Mantener un cuerpo vivo de cada tipo en la mesa lo evita.

### T5 · Envoltura y conteo

- **Colector C-401** (`CC_Marcha`): lleva las cajas llenas por la envolvedora hasta el tope de recogida.
- **Sensor de color** (`ColorCaja`): cuenta cada caja una sola vez según su color (crema = leche, azul = agua). Para volver a contar debe ver vacío 0.5 s.
- **Envolvedora EM-501**: con la caja en la estación (`CajaEnEnvolvedora`) detiene el colector, envuelve (`Envolver` → `Envuelto`) y la deja seguir.

### T6 · Paletizado

- La caja envuelta se detiene en el **tope de recogida** (`TopeRecogida`). El **sensor de presencia** (`CajaEnRecogida`) y el **sensor de color** (`ColorRecogida`) dicen que hay caja y de qué tipo.
- **Robot R-601** (seis ejes, ventosa de 0.6 × 0.5 m). Tiene 9 posiciones enseñadas y **4 jobs**: `RB_Job = (color − 1) × 2 + hueco`. Los jobs 1 y 2 son la caja de leche al hueco 1 o 2, los jobs 3 y 4 la caja de agua.
  - Cada tipo se toma **centrado bajo la ventosa**: la caja de agua llega pegada a la guarda (z −2.34) y la de leche a z −2.59.
  - Así cada caja queda centrada en su mitad del palé, a ±0.305 m del centro.
- **Dispensador de palés D-601**: almacén de 10 palés que se repone solo. Baja un palé con `PL_Dispensar` y responde con `PL_Ocupado` y `PL_EnBahia`.

### T7 · Transporte y despacho

- **Línea de rodillos C-601** (`CP_Marcha`, 0.3 m/s, avanza hacia −x): lleva el palé vacío del dispensador al puesto de carga (`PaletEnCarga`) y, ya cargado, al muelle.
- El palé sale con 2 cajas, o con la última caja del lote. Ejemplo: un lote de 5 de leche despacha una caja de 4 sola en su palé.
- **Zona de despacho (muelle)**: retira el palé y cuenta solo las cajas (`CajasDespachadas`). El PLC cuenta `cajas_paletizadas` y `palets_despachados`.

---

## 4. Arquitectura de control

*Archivo: `diagramas/02_arquitectura_control.mmd`*

```mermaid
flowchart LR
  classDef plc fill:#1f3b63,stroke:#0e2240,stroke-width:2px,color:#ffffff
  classDef tramo fill:#eef4fb,stroke:#3a6ea5,color:#0b2545

  PLC["<b>PLC · programa Main</b><br/>Ladder IEC 61131-3 · scan 10 ms<br/>GRAFCET G0 … G8"]:::plc
  T0["<b>T0 Mando</b><br/>Pulsador · Panel HMI · Baliza"]:::tramo
  T1["<b>T1 Dosificación y mezcla</b><br/>7 tanques · mezclador"]:::tramo
  T2["<b>T2 Embotellado</b><br/>alimentador · llenadora · medidores"]:::tramo
  T3["<b>T3 Lectura y etiquetado</b><br/>lector · etiquetadora"]:::tramo
  T4["<b>T4 Encajonado</b><br/>encajonadora · cajas leche y agua"]:::tramo
  T5["<b>T5 Envoltura</b><br/>colector · color · envolvedora"]:::tramo
  T6["<b>T6 Paletizado</b><br/>robot · recogida · palés"]:::tramo
  T7["<b>T7 Despacho</b><br/>línea de palés · muelle"]:::tramo

  T0 -->|"BotonInicio"| PLC
  PLC -->|"Baliza · estado · contadores"| T0
  PLC -->|"V_Agua … V_Vitaminas · Agitador<br/>V_Salida · Nivel…"| T1
  T2 -->|"SensorLlenado · LL_Lleno · LL_Llenando<br/>BotellasDispensadas"| PLC
  PLC -->|"C101_Marcha · AlimentarBotella · TopeLlenado<br/>LL_Llenar · LL_Tipo · LL_Codigo · FT101 · PT101"| T2
  T3 -->|"Lector_Lectura · Lector_Codigo<br/>SensorEtiqueta · ET_Hecho · ET_Tipo"| PLC
  PLC -->|"TopeEtiqueta · ET_Etiquetar"| T3
  T4 -->|"SensorClasif · EL_Listo · EL_Hecho<br/>CajaLecheEnPosicion · CajaAguaEnPosicion<br/>Cajas…Dispensadas"| PLC
  PLC -->|"TopeClasif · EL_Tomar · EL_Destino · EL_Slot<br/>CL_Marcha · CA_Marcha · AlimentarCaja… · TopeCaja…"| T4
  T5 -->|"CajaEnEnvolvedora · Envuelto · ColorCaja"| PLC
  PLC -->|"CC_Marcha · Envolver<br/>EnvolvedoraHabilitada"| T5
  T6 -->|"CajaEnRecogida · ColorRecogida · RB_Listo<br/>PL_Ocupado · PL_EnBahia"| PLC
  PLC -->|"TopeRecogida · RB_Job · RB_Ejecutar<br/>RB_Habilitar · PL_Dispensar"| T6
  T7 -->|"PaletEnCarga · CajasDespachadas"| PLC
  PLC -->|"CP_Marcha"| T7
```

---

## 5. Lista de entradas y salidas

"Entrada" es lo que el PLC lee de un equipo y "Salida" lo que el PLC le escribe. La lista sale del cableado real de la escena.

En total hay **89 conexiones** de equipos: **31 entradas** y **56 salidas** distintas.

### T0 · Mando

| Señal | E/S del PLC | Tipo | Equipo | Uso |
|---|---|---|---|---|
| `BotonInicio` | Entrada | BOOL | Pulsador de inicio (`pt_55`) | lógica |
| `cajas_agua_completadas` | Salida | INT | Panel HMI (`pt_52`) | lógica |
| `cajas_leche_completadas` | Salida | INT | Panel HMI (`pt_52`) | lógica |
| `estado` | Salida | INT | Panel HMI (`pt_52`) | lógica |
| `FT101_Caudal` | Salida | REAL | Panel HMI (`pt_52`) | lógica |
| `llenas_agua` | Salida | INT | Panel HMI (`pt_52`) | lógica |
| `llenas_leche` | Salida | INT | Panel HMI (`pt_52`) | lógica |
| `NivelMezclador` | Salida | REAL | Panel HMI (`pt_52`) | lógica |
| `panel_frutas` | Salida | INT | Panel HMI (`pt_52`) | lógica |
| `panel_lote_agua` | Salida | INT | Panel HMI (`pt_52`) | lógica |
| `panel_lote_leche` | Salida | INT | Panel HMI (`pt_52`) | lógica |
| `panel_suplementos` | Salida | INT | Panel HMI (`pt_52`) | lógica |
| `Baliza` | Salida | INT | Baliza de estado (`pt_53`) | lógica |

### T1 · Dosificación y mezcla

| Señal | E/S del PLC | Tipo | Equipo | Uso |
|---|---|---|---|---|
| `NivelAgua` | Salida | REAL | T-101 AGUA (`pt_29`) | lógica |
| `V_Agua` | Salida | BOOL | T-101 AGUA (`pt_29`) | lógica |
| `NivelLeche` | Salida | REAL | T-102 LECHE (`pt_31`) | lógica |
| `V_Leche` | Salida | BOOL | T-102 LECHE (`pt_31`) | lógica |
| `NivelFresa` | Salida | REAL | T-103 FRESA (`pt_33`) | lógica |
| `V_Fresa` | Salida | BOOL | T-103 FRESA (`pt_33`) | lógica |
| `NivelMango` | Salida | REAL | T-104 MANGO (`pt_35`) | lógica |
| `V_Mango` | Salida | BOOL | T-104 MANGO (`pt_35`) | lógica |
| `NivelPina` | Salida | REAL | T-105 PINA (`pt_37`) | lógica |
| `V_Pina` | Salida | BOOL | T-105 PINA (`pt_37`) | lógica |
| `NivelProteina` | Salida | REAL | T-106 PROTEINA (`pt_39`) | lógica |
| `V_Proteina` | Salida | BOOL | T-106 PROTEINA (`pt_39`) | lógica |
| `NivelVitaminas` | Salida | REAL | T-107 VITAMINAS (`pt_41`) | lógica |
| `V_Vitaminas` | Salida | BOOL | T-107 VITAMINAS (`pt_41`) | lógica |
| `Agitador` | Salida | BOOL | T-201 Mezclador (`pt_45`) | lógica |
| `NivelMezclador` | Salida | REAL | T-201 Mezclador (`pt_45`) | lógica |
| `V_Salida` | Salida | BOOL | T-201 Mezclador (`pt_45`) | lógica |

### T2 · Embotellado

| Señal | E/S del PLC | Tipo | Equipo | Uso |
|---|---|---|---|---|
| `C101_Marcha` | Salida | BOOL | C-101 Cinta de botellas (`pt_1`) | lógica |
| `BotellasDispensadas` | Entrada | DINT | Alimentador de botellas vacias (`pt_2`) | lógica |
| `AlimentarBotella` | Salida | BOOL | Alimentador de botellas vacias (`pt_2`) | lógica |
| `SensorLlenado` | Entrada | BOOL | Sensor presencia llenado (`pt_4`) | lógica |
| `TopeLlenado` | Salida | BOOL | Tope llenado (`pt_3`) | lógica |
| `LL_Llenando` | Entrada | BOOL | LL-101 Llenadora (`pt_5`) | lógica |
| `LL_Lleno` | Entrada | BOOL | LL-101 Llenadora (`pt_5`) | lógica |
| `LL_Codigo` | Salida | INT | LL-101 Llenadora (`pt_5`) | lógica |
| `LL_Llenar` | Salida | BOOL | LL-101 Llenadora (`pt_5`) | lógica |
| `LL_Tipo` | Salida | INT | LL-101 Llenadora (`pt_5`) | lógica |
| `FT101_Caudal` | Salida | REAL | FT-101 Caudalimetro (`pt_50`) | lógica |
| `PT101_Presion` | Salida | REAL | PT-101 Presion (`pt_51`) | lógica |

### T3 · Lectura y etiquetado

| Señal | E/S del PLC | Tipo | Equipo | Uso |
|---|---|---|---|---|
| `Lector_Codigo` | Entrada | DINT | Lector de producto (`pt_6`) | lógica |
| `Lector_Lectura` | Entrada | BOOL | Lector de producto (`pt_6`) | lógica |
| `SensorEtiqueta` | Entrada | BOOL | Sensor presencia etiquetado (`pt_8`) | lógica |
| `TopeEtiqueta` | Salida | BOOL | Tope etiquetado (`pt_7`) | lógica |
| `ET_Hecho` | Entrada | BOOL | ET-101 Etiquetadora (`pt_9`) | lógica |
| `ET_Tipo` | Entrada | INT | ET-101 Etiquetadora (`pt_9`) | lógica |
| `ET_Etiquetar` | Salida | BOOL | ET-101 Etiquetadora (`pt_9`) | lógica |

### T4 · Clasificación y encajonado

| Señal | E/S del PLC | Tipo | Equipo | Uso |
|---|---|---|---|---|
| `SensorClasif` | Entrada | BOOL | Sensor entrada clasificacion (`pt_11`) | lógica |
| `TopeClasif` | Salida | BOOL | Tope clasificacion (`pt_12`) | lógica |
| `EL_Fallo` | Entrada | BOOL | EL-101 Encajonadora (`pt_62`) | solo monitoreo |
| `EL_Hecho` | Entrada | BOOL | EL-101 Encajonadora (`pt_62`) | lógica |
| `EL_Listo` | Entrada | BOOL | EL-101 Encajonadora (`pt_62`) | lógica |
| `EL_Destino` | Salida | INT | EL-101 Encajonadora (`pt_62`) | lógica |
| `EL_Slot` | Salida | INT | EL-101 Encajonadora (`pt_62`) | lógica |
| `EL_Tomar` | Salida | BOOL | EL-101 Encajonadora (`pt_62`) | lógica |
| `CL_Marcha` | Salida | BOOL | C-201 Cajas leche (`pt_13`) | lógica |
| `CajasLecheDispensadas` | Entrada | DINT | Dispensador cajas leche (`pt_14`) | lógica |
| `AlimentarCajaLeche` | Salida | BOOL | Dispensador cajas leche (`pt_14`) | lógica |
| `TopeCajaLeche` | Salida | BOOL | Tope caja leche (`pt_15`) | lógica |
| `CajaLecheEnPosicion` | Entrada | BOOL | Sensor caja leche (`pt_16`) | lógica |
| `CA_Marcha` | Salida | BOOL | C-301 Cajas agua (`pt_18`) | lógica |
| `CajasAguaDispensadas` | Entrada | DINT | Dispensador cajas agua (`pt_19`) | lógica |
| `AlimentarCajaAgua` | Salida | BOOL | Dispensador cajas agua (`pt_19`) | lógica |
| `TopeCajaAgua` | Salida | BOOL | Tope caja agua (`pt_20`) | lógica |
| `CajaAguaEnPosicion` | Entrada | BOOL | Sensor caja agua (`pt_21`) | lógica |
| `SensorFinLinea` | Entrada | BOOL | Sensor fin de linea (`pt_27`) | solo monitoreo |

### T5 · Envoltura y conteo

| Señal | E/S del PLC | Tipo | Equipo | Uso |
|---|---|---|---|---|
| `CC_Marcha` | Salida | BOOL | C-401 Colector de cajas (`pt_22`) | lógica |
| `ColorCaja` | Entrada | INT | Sensor tipo de caja (`pt_25`) | lógica |
| `Envolviendo` | Entrada | BOOL | EM-501 Envolvedora (`pt_24`) | solo monitoreo |
| `Envuelto` | Entrada | BOOL | EM-501 Envolvedora (`pt_24`) | lógica |
| `EnvolvedoraHabilitada` | Salida | BOOL | EM-501 Envolvedora (`pt_24`) | lógica |
| `Envolver` | Salida | BOOL | EM-501 Envolvedora (`pt_24`) | lógica |
| `CajaEnEnvolvedora` | Entrada | BOOL | Sensor caja en envolvedora (`pt_28`) | lógica |

### T6 · Paletizado

| Señal | E/S del PLC | Tipo | Equipo | Uso |
|---|---|---|---|---|
| `TopeRecogida` | Salida | BOOL | Tope recogida (`pt_64`) | lógica |
| `CajaEnRecogida` | Entrada | BOOL | Sensor caja en recogida (`pt_65`) | lógica |
| `ColorRecogida` | Entrada | INT | Sensor tipo en recogida (`pt_70`) | lógica |
| `RB_Listo` | Entrada | BOOL | R-601 Robot paletizador (`pt_69`) | lógica |
| `RB_Ejecutar` | Salida | BOOL | R-601 Robot paletizador (`pt_69`) | lógica |
| `RB_Habilitar` | Salida | BOOL | R-601 Robot paletizador (`pt_69`) | lógica |
| `RB_Job` | Salida | INT | R-601 Robot paletizador (`pt_69`) | lógica |
| `PalletsDispensados` | Entrada | DINT | D-601 Dispensador de palets (`pt_67`) | solo monitoreo |
| `PL_EnBahia` | Entrada | BOOL | D-601 Dispensador de palets (`pt_67`) | lógica |
| `PL_Ocupado` | Entrada | BOOL | D-601 Dispensador de palets (`pt_67`) | lógica |
| `PL_Dispensar` | Salida | BOOL | D-601 Dispensador de palets (`pt_67`) | lógica |

### T7 · Transporte y despacho

| Señal | E/S del PLC | Tipo | Equipo | Uso |
|---|---|---|---|---|
| `CP_Marcha` | Salida | BOOL | C-601 Linea de palets (`pt_66`) | lógica |
| `PaletEnCarga` | Entrada | BOOL | Sensor palet en carga (`pt_68`) | lógica |
| `CajasDespachadas` | Entrada | INT | Zona de despacho (muelle) (`pt_26`) | solo monitoreo |

**Parámetros del lote** (entradas del programa sin equipo asociado, se fijan desde el panel PLC / Watch): `frutas_seleccionadas`, `suplementos_seleccionados`, `lote_jugos_leche`, `lote_jugos_agua`, `btn_iniciar`.

**Constantes del programa:** `CAP_LECHE = 4`, `CAP_AGUA = 6`, `CAP_PALET = 2`, `VOL_BOTELLA = 0.5 L`, `T_LLENADO = 2.5 s`, `CAP_TANQUE = 60 L`, `CAP_TOLVA = 15 L`, `CAP_MEZCLADOR = 20 L`.

---

## 6. Programa del PLC en Ladder

El programa `Main` (archivo `plc/Main.ld`) es un POU todo en Ladder: **271 renglones** en 8 secciones. La versión en texto estructurado con la misma lógica está en `respaldo/Main_texto_estructurado.st`.

*Archivo: `diagramas/15_ladder_estructura.mmd`*

```mermaid
flowchart TB
  classDef sec fill:#eef4fb,stroke:#3a6ea5,stroke-width:2px,color:#0b2545
  classDef pat fill:#fff8dc,stroke:#8a6d00,color:#000000

  S1["<b>Base de tiempo</b> · 2 renglones<br/>pulso de 100 ms → tick"]:::sec
  S2["<b>Panel HMI y receta</b> · 21 renglones<br/>copias al panel · bits de frutas y suplementos"]:::sec
  S3["<b>G0 · Máquina de estados del proceso</b> · 62 renglones<br/>reposo · preparar · dosificar · mezclar · embotellar · vaciar"]:::sec
  S4["<b>Fase 2 · Medición, alimentador y llenado (G1)</b> · 44 renglones<br/>FT-101 · PT-101 · baliza · línea"]:::sec
  S5["<b>Fase 3 · Lectura y etiquetado (G2)</b> · 20 renglones"]:::sec
  S6["<b>Fase 4 · Encajonado y cajas (G3 · G4 · G5)</b> · 61 renglones"]:::sec
  S7["<b>Fase 5 · Envoltura y conteo (G6)</b> · 21 renglones"]:::sec
  S8["<b>Fase 6 · Palés y robot (G7 · G8)</b> · 40 renglones"]:::sec
  S1 --> S2 --> S3 --> S4 --> S5 --> S6 --> S7 --> S8

  P1["<b>Patrón de cada máquina de estados</b><br/>1 · MOVE paso → copia, una vez por scan<br/>2 · EQ copia = n → bit de etapa<br/>3 · comparaciones → bits c_…<br/>4 · bit de etapa · bits c_… → acciones S / R / MOVE<br/>5 · bit de etapa · receptividad → MOVE n+1 → paso"]:::pat
  S3 -.- P1
```

### Convenciones del Ladder

| Convención | Ejemplo | Para qué |
|---|---|---|
| **Copia del paso** | `MOVE(IN := st_wr, OUT => wr_ahora)` | Cada máquina de estados lee su paso **una vez por scan**, como un `CASE`. Así un renglón que cambia el paso no deja actuar al siguiente estado en el mismo scan. |
| **Bit de etapa** | `EQ(IN1 := wr_ahora, IN2 := 1, OUT) (wr_envuelve)` | Un bit por etapa del GRAFCET (prefijos `e_`, `ll_`, `et_`, `dv_`, `cl_`, `ca_`, `wr_`, `pl_`, `rb_`). |
| **Bit de condición** | `GE(IN1 := dos_base, IN2 := obj_base, OUT) (c_ok_base)` | En OIP un comparador solo puede ir al inicio del renglón. Su resultado se guarda en un bit `c_…` que luego se usa como contacto. |
| **Set / Reset** | `(S Envolver)` · `(R Envolver)` | Acciones memorizadas de cada etapa. |
| **Cajas aritméticas** | `ADD`, `SUB`, `MUL`, `DIV`, `MOD`, `MOVE` | Contadores, niveles y cálculos con temporales `i_tmp`, `r_tmp`. |
| **Temporizadores y flancos** | `TON`, `R_TRIG`, `F_TRIG` | Asentamiento de botellas, mezcla de 6 s, flanco del pulsador. |

### Ejemplo: G6 envoltura en Ladder

```text
(* ===== FASE 5: ENVOLTURA, CONTEO Y DESPACHO ===== *)
|linea| (EnvolvedoraHabilitada);
MOVE(IN := st_wr, OUT => wr_ahora);
EQ(IN1 := wr_ahora, IN2 := 0, OUT) (wr_espera);
EQ(IN1 := wr_ahora, IN2 := 1, OUT) (wr_envuelve);
EQ(IN1 := wr_ahora, IN2 := 2, OUT) (wr_sale);
(* El colector corre hasta que una caja corta el haz de la estacion *)
|wr_espera| [MOVE(IN := linea, OUT => CC_Marcha), (R Envolver)];
|wr_espera| |CajaEnEnvolvedora| MOVE(IN := 1, OUT => st_wr);
(* Caja centrada bajo el brazo: envolver con film *)
|wr_envuelve| [(R CC_Marcha), (S Envolver)];
|wr_envuelve| |Envuelto| [(R Envolver), MOVE(IN := 2, OUT => st_wr)];
(* Envuelta: sigue hacia la recogida del robot *)
|wr_sale| MOVE(IN := linea, OUT => CC_Marcha);
|wr_sale| |/CajaEnEnvolvedora| MOVE(IN := 0, OUT => st_wr);
```

---

## 7. GRAFCET del proceso

El control se organiza en **9 GRAFCET** que evolucionan en paralelo y se sincronizan por variables. **G0** conduce el proceso. **G1 a G8** son las estaciones, y cada una repite su ciclo por cada botella, caja o palé.

**Notación usada en los gráficos:**

- **Etapa:** caja blanca con su número, nombre y acciones. La **etapa inicial** lleva borde grueso.
- **Transición:** barra negra con su **receptividad**.
  - `·` es Y lógica, `+` es O lógica y `/X` es la negación de X.
  - `↑` es un flanco de subida.
  - `t s/X` es un temporizador: la condición X se cumple sin cortes durante t segundos.
- Las líneas sin flecha bajan. La flecha indica un retorno hacia arriba.
- En las acciones, `S` / `R` memorizan (set / reset), y "al entrar" / "al salir" son acciones en la activación o desactivación de la etapa.
- **X*n* de G*k*** significa que la etapa *n* del GRAFCET *k* está activa.

### 7.1 Vista general: cómo se coordinan

*Archivo: `diagramas/03_grafcet_vista_general.mmd`*

```mermaid
flowchart TB
  classDef g0 fill:#1f3b63,stroke:#0e2240,stroke-width:2px,color:#ffffff
  classDef g fill:#eef4fb,stroke:#3a6ea5,stroke-width:2px,color:#0b2545

  G0["<b>G0 · Proceso principal</b><br/>reposo → preparar → dosificar → mezclar<br/>→ embotellar → vaciar → fin"]:::g0
  G1["<b>G1 · Alimentador y llenadora</b><br/>una botella por ciclo"]:::g
  G2["<b>G2 · Lectura y etiquetado</b><br/>una botella por ciclo"]:::g
  G3["<b>G3 · Encajonadora</b><br/>una botella por ciclo"]:::g
  G4["<b>G4 · Caja de leche</b><br/>una caja de 4 por ciclo"]:::g
  G5["<b>G5 · Caja de agua</b><br/>una caja de 6 por ciclo"]:::g
  G6["<b>G6 · Envoltura y conteo</b><br/>una caja por ciclo"]:::g
  G7["<b>G7 · Línea de palés</b><br/>un palé por ciclo"]:::g
  G8["<b>G8 · Robot paletizador</b><br/>una caja por ciclo"]:::g

  G0 -->|"X3 · embotellar habilita el llenado"| G1
  G1 -->|"llenas_lote · fin de embotellado"| G0
  G1 -->|"botella llena por la cinta"| G2
  G2 -->|"cola de tipos 1 leche / 2 agua"| G3
  G3 -->|"botellas_caja_leche"| G4
  G4 -->|"X2 · caja de leche lista para recibir"| G3
  G3 -->|"botellas_caja_agua"| G5
  G5 -->|"X2 · caja de agua lista para recibir"| G3
  G4 -->|"caja llena por C-401 · lib_leche"| G6
  G5 -->|"caja llena por C-401 · lib_agua"| G6
  G6 -->|"caja envuelta en recogida"| G8
  G7 -->|"X2 · palé en carga"| G8
  G8 -->|"X0 · cajas_en_palet"| G7
  G0 -.->|"linea = estado distinto de 0 y 6<br/>habilita cintas y máquinas"| G7
```

### 7.2 G0 · Proceso principal (`estado`)

*Archivo: `diagramas/04_grafcet_G0_proceso.mmd`*

```mermaid
flowchart TB
  classDef ini fill:#ffffff,stroke:#000000,stroke-width:5px,color:#000000
  classDef et fill:#ffffff,stroke:#000000,stroke-width:2px,color:#000000
  classDef tr fill:#1b1b1b,stroke:#1b1b1b,color:#ffffff
  classDef nota fill:#fff8dc,stroke:#8a6d00,color:#000000,stroke-dasharray:4 3

  E0["<b>0 · REPOSO</b><br/>Baliza = 0 · línea parada"]:::ini
  T0a["t0 ┃ arranque↑ · lote_leche + lote_agua ≥ 1"]:::tr
  T0b["t0' ┃ arranque↑ · lote_leche + lote_agua = 0"]:::tr
  E10["<b>10 · PREPARAR LOTE</b><br/>base = leche si queda leche, si no agua<br/>vol = lote × 0.5 L<br/>objetivos: fruta 20 % · suplementos 10 % · base el resto<br/>al entrar desde 0, 5 o 6: contadores del lote a cero"]:::et
  T10["t10 ┃ = 1"]:::tr
  E1["<b>1 · DOSIFICAR</b><br/>V_Leche o V_Agua mientras falte base<br/>V_Fresa · V_Mango · V_Pina si elegidas y falta fruta<br/>V_Proteina · V_Vitaminas si elegidas y falta suplemento<br/>cada 100 ms: suma el caudal y baja el nivel del tanque"]:::et
  T1["t1 ┃ dos_base ≥ obj_base · dos_fruta ≥ obj_fruta · dos_supl ≥ obj_supl"]:::tr
  E2["<b>2 · MEZCLAR</b><br/>Agitador"]:::et
  T2["t2 ┃ 6 s/X2"]:::tr
  E3["<b>3 · EMBOTELLAR</b><br/>habilita alimentador y llenadora, ver G1"]:::et
  T3["t3 ┃ llenas_lote ≥ lote_actual"]:::tr
  E4["<b>4 · VACIAR</b><br/>vol_mezclador := 0"]:::et
  T4a["t4 ┃ pend_leche + pend_agua"]:::tr
  T4b["t4' ┃ /pend_leche · /pend_agua"]:::tr
  E5["<b>5 · FIN DE LOTE</b><br/>Baliza = 2 ámbar<br/>las estaciones terminan cajas y palés"]:::et
  T5a["t5 ┃ arranque↑ · lote ≥ 1"]:::tr
  T5b["t5' ┃ arranque↑ · lote = 0"]:::tr
  E6["<b>6 · ERROR · LOTE VACÍO</b><br/>Baliza = 4 roja · línea parada"]:::et
  T6["t6 ┃ arranque↑ · lote ≥ 1"]:::tr

  E0 --- T0a --- E10
  E0 --- T0b --- E6
  E10 --- T10 --- E1 --- T1 --- E2 --- T2 --- E3 --- T3 --- E4
  E4 --- T4a --> E10
  E4 --- T4b --- E5
  E5 --- T5a --> E10
  E5 --- T5b --> E6
  E6 --- T6 --> E10

  N0["Baliza = 1 verde mientras la línea marcha: etapas 10, 1, 2, 3 y 4<br/>arranque = flanco de BotonInicio + btn_iniciar"]:::nota
```

| Etapa | Nombre | Acciones | Sale por |
|---|---|---|---|
| 0 | Reposo | Baliza apagada, línea parada | Arranque con lote ≥ 1 → 10. Arranque con lote vacío → 6 |
| 10 | Preparar lote | Elige la base, calcula objetivos y pone a cero lo dosificado | Siguiente scan → 1 |
| 1 | Dosificar | Válvulas de base, frutas y suplementos. Integra caudales y baja los niveles | Todo dosificado → 2 |
| 2 | Mezclar | Agitador | 6 s → 3 |
| 3 | Embotellar | Habilita el alimentador y la llenadora (G1) | Lote lleno → 4 |
| 4 | Vaciar | Mezclador a cero | Queda otra base → 10. Si no → 5 |
| 5 | Fin de lote | Baliza ámbar. Las estaciones terminan de trabajar | Arranque → 10 (o 6) |
| 6 | Error | Baliza roja, línea parada | Arranque con lote ≥ 1 → 10 |

### 7.3 G1 · Alimentador y llenadora (`st_ll`)

*Archivo: `diagramas/05_grafcet_G1_llenado.mmd`*

```mermaid
flowchart TB
  classDef ini fill:#ffffff,stroke:#000000,stroke-width:5px,color:#000000
  classDef et fill:#ffffff,stroke:#000000,stroke-width:2px,color:#000000
  classDef tr fill:#1b1b1b,stroke:#1b1b1b,color:#ffffff
  classDef nota fill:#fff8dc,stroke:#8a6d00,color:#000000,stroke-dasharray:4 3

  subgraph G1A["G1a · ALIMENTADOR DE BOTELLAS"]
    F0["<b>0 · ESPERA</b>"]:::ini
    FT0["┃ 6 s/(X3 de G0 · faltan botellas del lote · la botella cabe en la caja en curso)"]:::tr
    F1["<b>1 · ALIMENTAR</b><br/>S AlimentarBotella<br/>al entrar: guarda BotellasDispensadas"]:::et
    FT1["┃ BotellasDispensadas aumentó"]:::tr
    F0 --- FT0 --- F1 --- FT1 --> F0
    NF["al salir de 1: R AlimentarBotella · dispensadas_lote + 1"]:::nota
  end

  subgraph G1B["G1 · LLENADORA LL-101 · st_ll"]
    L0["<b>0 · ESPERA</b><br/>S TopeLlenado · R LL_Llenar"]:::ini
    LT0["┃ 0.4 s/SensorLlenado · X3 de G0"]:::tr
    L1["<b>1 · LLENAR</b><br/>S LL_Llenar<br/>al entrar: LL_Tipo := base<br/>LL_Codigo := base × 100 + frutas × 10 + suplementos"]:::et
    LT1["┃ LL_Lleno"]:::tr
    L2["<b>2 · LIBERAR</b><br/>R LL_Llenar · R TopeLlenado<br/>al entrar: llenas_lote + 1 · llenas_leche o llenas_agua + 1"]:::et
    LT2["┃ 0.3 s/(/SensorLlenado)"]:::tr
    L0 --- LT0 --- L1 --- LT1 --- L2 --- LT2 --> L0
  end
```

### 7.4 G2 · Lectura y etiquetado (`st_et`)

*Archivo: `diagramas/06_grafcet_G2_etiquetado.mmd`*

```mermaid
flowchart TB
  classDef ini fill:#ffffff,stroke:#000000,stroke-width:5px,color:#000000
  classDef et fill:#ffffff,stroke:#000000,stroke-width:2px,color:#000000
  classDef tr fill:#1b1b1b,stroke:#1b1b1b,color:#ffffff
  classDef nota fill:#fff8dc,stroke:#8a6d00,color:#000000,stroke-dasharray:4 3

  E0["<b>0 · ESPERA</b><br/>S TopeEtiqueta · R ET_Etiquetar"]:::ini
  T0["┃ 0.4 s/SensorEtiqueta"]:::tr
  E1["<b>1 · ETIQUETAR</b><br/>S ET_Etiquetar<br/>banda azul si es leche, roja si es agua"]:::et
  T1["┃ ET_Hecho"]:::tr
  E2["<b>2 · LIBERAR</b><br/>R ET_Etiquetar · R TopeEtiqueta<br/>al entrar: etiquetadas_leche o etiquetadas_agua + 1<br/>cola[cola_in] := ET_Tipo · cola_in + 1 módulo 16"]:::et
  T2["┃ 0.3 s/(/SensorEtiqueta)"]:::tr
  E0 --- T0 --- E1 --- T1 --- E2 --- T2 --> E0

  N1["Lectura continua, fuera de las etapas:<br/>Lector_Lectura↑ → ultimo_codigo_leido := Lector_Codigo"]:::nota
```

### 7.5 G3 · Encajonadora (`st_dv`)

*Archivo: `diagramas/07_grafcet_G3_encajonado.mmd`*

```mermaid
flowchart TB
  classDef ini fill:#ffffff,stroke:#000000,stroke-width:5px,color:#000000
  classDef et fill:#ffffff,stroke:#000000,stroke-width:2px,color:#000000
  classDef tr fill:#1b1b1b,stroke:#1b1b1b,color:#ffffff
  classDef nota fill:#fff8dc,stroke:#8a6d00,color:#000000,stroke-dasharray:4 3

  E0["<b>0 · ESPERA</b><br/>S TopeClasif · R EL_Tomar"]:::ini
  T0a["┃ 3.5 s/botella en el tope · cola con datos · EL_Listo<br/>· tipo = leche · X2 de G4 · botellas_caja_leche ≤ 3"]:::tr
  T0b["┃ 3.5 s/botella en el tope · cola con datos · EL_Listo<br/>· tipo = agua · X2 de G5 · botellas_caja_agua ≤ 5"]:::tr
  E1["<b>1 · ENCAJONAR</b><br/>S EL_Tomar<br/>al entrar: EL_Destino := 1 leche o 2 agua<br/>EL_Slot := botellas ya en esa caja"]:::et
  T1["┃ EL_Hecho"]:::tr
  E0 --- T0a --- E1
  E0 --- T0b --- E1
  E1 --- T1 --> E0

  N1["al salir de 1: R EL_Tomar · botellas_caja_leche o _agua + 1<br/>cola_out + 1 · pend_dv − 1"]:::nota
  N2["botella en el tope = pend_dv ≥ 1<br/>pend_dv + 1 en cada flanco de bajada de SensorClasif"]:::nota
```

### 7.6 G4 y G5 · Cajas de leche y de agua (`st_cl`, `st_ca`)

*Archivo: `diagramas/08_grafcet_G4_G5_cajas.mmd`*

```mermaid
flowchart TB
  classDef ini fill:#ffffff,stroke:#000000,stroke-width:5px,color:#000000
  classDef et fill:#ffffff,stroke:#000000,stroke-width:2px,color:#000000
  classDef tr fill:#1b1b1b,stroke:#1b1b1b,color:#ffffff
  classDef nota fill:#fff8dc,stroke:#8a6d00,color:#000000,stroke-dasharray:4 3

  subgraph G4["G4 · CAJA DE LECHE · st_cl · 4 botellas"]
    L0["<b>0 · SIN CAJA</b><br/>S TopeCajaLeche · R AlimentarCajaLeche"]:::ini
    LT0["┃ linea · quedan botellas de leche por encajonar"]:::tr
    L1["<b>1 · PEDIR CAJA</b><br/>S AlimentarCajaLeche<br/>al entrar: guarda CajasLecheDispensadas"]:::et
    LT1["┃ CajasLecheDispensadas aumentó"]:::tr
    L3["<b>3 · VIAJA AL TOPE</b><br/>R AlimentarCajaLeche"]:::et
    LT3["┃ 1.5 s/CajaLecheEnPosicion"]:::tr
    L2["<b>2 · RECIBE BOTELLAS</b><br/>la encajonadora la llena, ver G3"]:::et
    LT2["┃ botellas_caja_leche ≥ 4"]:::tr
    L4["<b>4 · SALE</b><br/>R TopeCajaLeche"]:::et
    LT4["┃ 3.5 s/(/CajaLecheEnPosicion)"]:::tr
    L0 --- LT0 --- L1 --- LT1 --- L3 --- LT3 --- L2 --- LT2 --- L4 --- LT4 --> L0
  end

  subgraph G5["G5 · CAJA DE AGUA · st_ca · 6 botellas"]
    A0["<b>0 · SIN CAJA</b><br/>S TopeCajaAgua · R AlimentarCajaAgua"]:::ini
    AT0["┃ linea · quedan botellas de agua por encajonar"]:::tr
    A1["<b>1 · PEDIR CAJA</b><br/>S AlimentarCajaAgua<br/>al entrar: guarda CajasAguaDispensadas"]:::et
    AT1["┃ CajasAguaDispensadas aumentó"]:::tr
    A3["<b>3 · VIAJA AL TOPE</b><br/>R AlimentarCajaAgua"]:::et
    AT3["┃ 1.5 s/CajaAguaEnPosicion"]:::tr
    A2["<b>2 · RECIBE BOTELLAS</b><br/>la encajonadora la llena, ver G3"]:::et
    AT2["┃ botellas_caja_agua ≥ 6"]:::tr
    A4["<b>4 · SALE</b><br/>R TopeCajaAgua"]:::et
    AT4["┃ 3.5 s/(/CajaAguaEnPosicion)"]:::tr
    A0 --- AT0 --- A1 --- AT1 --- A3 --- AT3 --- A2 --- AT2 --- A4 --- AT4 --> A0
  end

  N1["al salir de 4: S Tope · botellas de la caja := 0 · lib_leche o lib_agua + 1"]:::nota
```

### 7.7 G6 · Envoltura y conteo (`st_wr`)

*Archivo: `diagramas/09_grafcet_G6_envoltura.mmd`*

```mermaid
flowchart TB
  classDef ini fill:#ffffff,stroke:#000000,stroke-width:5px,color:#000000
  classDef et fill:#ffffff,stroke:#000000,stroke-width:2px,color:#000000
  classDef tr fill:#1b1b1b,stroke:#1b1b1b,color:#ffffff
  classDef nota fill:#fff8dc,stroke:#8a6d00,color:#000000,stroke-dasharray:4 3

  E0["<b>0 · ESPERA</b><br/>CC_Marcha := linea · R Envolver"]:::ini
  T0["┃ CajaEnEnvolvedora"]:::tr
  E1["<b>1 · ENVOLVER</b><br/>R CC_Marcha · S Envolver"]:::et
  T1["┃ Envuelto"]:::tr
  E2["<b>2 · SALE HACIA RECOGIDA</b><br/>R Envolver · CC_Marcha := linea"]:::et
  T2["┃ /CajaEnEnvolvedora"]:::tr
  E0 --- T0 --- E1 --- T1 --- E2 --- T2 --> E0

  N1["Conteo por color, fuera de las etapas:<br/>0.5 s/ColorCaja = 0 → S color_armado<br/>color_armado · ColorCaja = 1 · cajas_leche_completadas ≤ lib_leche − 1 → cajas_leche_completadas + 1<br/>color_armado · ColorCaja = 2 · cajas_agua_completadas ≤ lib_agua − 1 → cajas_agua_completadas + 1<br/>después: R color_armado"]:::nota
```

### 7.8 G7 · Línea de palés (`st_pl`)

*Archivo: `diagramas/10_grafcet_G7_palets.mmd`*

```mermaid
flowchart TB
  classDef ini fill:#ffffff,stroke:#000000,stroke-width:5px,color:#000000
  classDef et fill:#ffffff,stroke:#000000,stroke-width:2px,color:#000000
  classDef tr fill:#1b1b1b,stroke:#1b1b1b,color:#ffffff
  classDef nota fill:#fff8dc,stroke:#8a6d00,color:#000000,stroke-dasharray:4 3

  E0["<b>0 · SIN PALÉ EN CARGA</b><br/>CP_Marcha := linea · R PL_Dispensar"]:::ini
  T0a["┃ linea · quedan cajas del lote por paletizar · PaletEnCarga"]:::tr
  T0b["┃ linea · quedan cajas del lote por paletizar · /PaletEnCarga · /PL_Ocupado"]:::tr
  E1["<b>1 · LLEGA UN PALÉ</b><br/>al entrar: S PL_Dispensar si /PL_EnBahia<br/>R PL_Dispensar cuando PL_Ocupado<br/>CP_Marcha := linea · /PL_Ocupado"]:::et
  T1["┃ PaletEnCarga"]:::tr
  E2["<b>2 · EN CARGA</b><br/>R CP_Marcha · el robot deja las cajas, ver G8"]:::et
  T2["┃ X0 de G8 · cajas_en_palet ≥ 1 · (cajas_en_palet ≥ 2 + lote paletizado)"]:::tr
  E3["<b>3 · SALE AL MUELLE</b><br/>S CP_Marcha"]:::et
  T3["┃ 2 s/(/PaletEnCarga)"]:::tr
  E0 --- T0a --- E2
  E0 --- T0b --- E1 --- T1 --- E2
  E2 --- T2 --- E3 --- T3 --> E0

  N1["al salir de 3: palets_despachados + 1 · cajas_en_palet := 0<br/>lote paletizado = paletizadas_lote ≥ esperadas_lote<br/>esperadas_lote = cajas llenas que dará el lote"]:::nota
```

### 7.9 G8 · Robot paletizador (`st_rb`)

*Archivo: `diagramas/11_grafcet_G8_robot.mmd`*

```mermaid
flowchart TB
  classDef ini fill:#ffffff,stroke:#000000,stroke-width:5px,color:#000000
  classDef et fill:#ffffff,stroke:#000000,stroke-width:2px,color:#000000
  classDef tr fill:#1b1b1b,stroke:#1b1b1b,color:#ffffff
  classDef nota fill:#fff8dc,stroke:#8a6d00,color:#000000,stroke-dasharray:4 3

  E0["<b>0 · ESPERA</b><br/>R RB_Ejecutar"]:::ini
  T0["┃ 1 s/CajaEnRecogida · ColorRecogida = 1 o 2 · X2 de G7 · RB_Listo · cajas_en_palet ≤ 1"]:::tr
  E1["<b>1 · ORDEN AL ROBOT</b><br/>S RB_Ejecutar<br/>al entrar: RB_Job := (ColorRecogida − 1) × 2 + cajas_en_palet + 1"]:::et
  T1["┃ /RB_Listo"]:::tr
  E2["<b>2 · ROBOT TRABAJANDO</b><br/>R RB_Ejecutar<br/>el job del robot: sobre la caja → toma con ventosa → sube<br/>→ sobre el hueco → baja → suelta → reposo"]:::et
  T2["┃ RB_Listo"]:::tr
  E0 --- T0 --- E1 --- T1 --- E2 --- T2 --> E0

  N1["al salir de 2: cajas_en_palet + 1 · cajas_paletizadas + 1 · paletizadas_lote + 1"]:::nota
  N2["Jobs del robot · 1 leche al hueco 1 · 2 leche al hueco 2 · 3 agua al hueco 1 · 4 agua al hueco 2"]:::nota
```

---

## 8. Diagramas de secuencia

### 8.1 Encajonado de una botella

*Archivo: `diagramas/13_secuencia_encajonado.mmd`*

```mermaid
sequenceDiagram
  autonumber
  participant E as ET-101 Etiquetadora
  participant P as PLC · G2, G3, G4
  participant S as Tope de clasificación
  participant X as EL-101 Encajonadora
  participant K as Caja de leche en C-201

  E-->>P: ET_Hecho · ET_Tipo = 1
  Note over P: cola[cola_in] := 1
  S-->>P: SensorClasif baja · pend_dv + 1
  Note over P: la botella se asienta 3.5 s en el tope
  K-->>P: CajaLecheEnPosicion · G4 en etapa 2
  X-->>P: EL_Listo = 1
  P->>X: EL_Destino = 1 · EL_Slot = botellas ya en la caja · EL_Tomar = 1
  Note over X: baja → toma → sube → viaja al hueco<br/>→ baja → suelta → vuelve
  X-->>P: EL_Hecho = 1
  P->>X: EL_Tomar = 0
  Note over P: botellas_caja_leche + 1 · cola_out + 1
  Note over K: con 4 botellas G4 pasa a la etapa 4: baja el tope y la caja sale a C-401
```

### 8.2 Paletizado y despacho

*Archivo: `diagramas/12_secuencia_paletizado.mmd`*

```mermaid
sequenceDiagram
  autonumber
  participant D as D-601 Dispensador
  participant L as C-601 Línea de palés
  participant P as PLC · G7 y G8
  participant C as C-401 y recogida
  participant R as R-601 Robot
  participant M as Muelle

  P->>D: PL_Dispensar (bahía vacía)
  D-->>P: PL_Ocupado = 1 mientras baja el palé, luego 0
  P->>L: CP_Marcha = 1
  L-->>P: PaletEnCarga = 1
  P->>L: CP_Marcha = 0 · G7 en etapa 2
  C-->>P: CajaEnRecogida durante 1 s · ColorRecogida = 1 leche
  P->>R: RB_Job = 1 · RB_Ejecutar ↑
  R-->>P: RB_Listo = 0 · job en curso
  Note over R: sobre la caja → toma → sube → gira<br/>→ sobre el hueco 1 → baja → suelta → reposo
  R-->>P: RB_Listo = 1 · cajas_en_palet = 1
  C-->>P: CajaEnRecogida durante 1 s · ColorRecogida = 2 agua
  P->>R: RB_Job = 4 · RB_Ejecutar ↑
  R-->>P: RB_Listo = 0
  Note over R: misma secuencia hacia el hueco 2
  R-->>P: RB_Listo = 1 · cajas_en_palet = 2
  P->>L: CP_Marcha = 1 · G7 en etapa 3
  L-->>P: PaletEnCarga = 0 durante 2 s · palets_despachados + 1
  L->>M: el palé llega a la zona de despacho
  M-->>P: CajasDespachadas = 2
```

---

## 9. Cronograma de un lote

Lote de **4 botellas de leche + 6 de agua** (fresa + mango, proteína). Los tiempos son de simulación, medidos en una corrida de la prueba "fases 4-6".

*Archivo: `diagramas/14_cronograma_lote.mmd`*

```mermaid
gantt
  title Lote 4 leche + 6 agua · tiempo de simulación
  dateFormat X
  axisFormat %M.%S
  section G0 Proceso
    Dosifica y mezcla leche        : 1, 7
    Embotella leche                : 7, 44
    Dosifica y mezcla agua         : 44, 51
    Embotella agua                 : 51, 101
    Fin de lote · baliza ámbar     : 101, 240
  section G1 Llenadora
    Llena 4 botellas de leche      : 24, 45
    Llena 6 botellas de agua       : 68, 101
  section G2 Etiquetadora
    Etiqueta 4 de leche            : 41, 60
    Etiqueta 6 de agua             : 85, 116
  section G3 Encajonadora
    Encajona 4 en la caja de leche : 51, 81
    Encajona 6 en la caja de agua  : 95, 152
  section G4 G5 Cajas
    Caja de leche en posición      : 4, 81
    Caja de leche sale             : 81, 85
    Caja de agua en posición       : 6, 152
    Caja de agua sale              : 152, 157
  section G6 Envoltura
    Envuelve la caja de leche      : 110, 125
    Envuelve la caja de agua       : 177, 191
  section G7 G8 Paletizado
    Palé baja y llega a carga      : 1, 27
    Palé en carga                  : 27, 214
    Robot · caja de leche          : 147, 154
    Robot · caja de agua           : 207, 214
    Palé viaja al muelle           : 214, 238
```

| Hito | Tiempo |
|---|---|
| Primera botella de leche llena | 26 s |
| Mezcla de agua lista (embotellado de agua) | 51 s |
| Caja de leche llena y liberada | 85 s |
| Fin de lote (baliza ámbar) | 100.5 s |
| Caja de agua llena y liberada | 157 s |
| Robot: caja de leche al palé | 147 a 154 s |
| Robot: caja de agua al palé | 207 a 214 s |
| Palé sale al muelle | 214 s |
| 2 cajas despachadas | 238 s |

---

## 10. Pruebas y validación

El proyecto guarda **4 pruebas automáticas**. Cada una simula la planta completa (física y PLC) y verifica señales y posiciones de la carga.

| Prueba | Qué comprueba | Chequeos | Resultado |
|---|---|---|---|
| Fases 1-3 (2+2) | Dosifica, mezcla, llena, lee los códigos 131 y 231 y etiqueta | 10 | ✅ |
| Fases 4-6 (4+6) | 4 botellas de pie en la caja de leche, 6 en la de agua. Envoltura, conteo, 2 cajas de pie en el palé, 1 palé y 2 cajas despachadas, nada en el suelo | 17 | ✅ |
| Regla estricta (5 de leche) | Despacha una caja de 4 en su palé. La 5.ª botella espera en una caja nueva sin liberarse | 13 | ✅ |
| Validación (0+0) | Un lote vacío no arranca: error, baliza roja, nada se mueve | 8 | ✅ |

**Controles negativos.** Se rompe algo a propósito y la prueba **debe fallar**, lo que demuestra que sí detecta errores:

| Control | Qué se rompe | Resultado |
|---|---|---|
| Sin arranque | No se pulsa inicio | ❌ falla (como debe) |
| Caja de 5 | `CAP_LECHE = 5` en el programa | ❌ falla (como debe) |
| Botellas volcadas | La caja de leche corrida 12 cm: las botellas caen fuera | ❌ falla (como debe) |
| Palé corrido | El palé se detiene 45 cm corrido: la caja cuelga y se inclina | ❌ falla (como debe) |

**Equivalencia Ladder ↔ texto estructurado.** Las 4 pruebas se corrieron con ambas versiones del programa, registrando 46 variables: estados, contadores, niveles, válvulas, robot y palés. Los **1425 cambios** coinciden en valor e instante. La única diferencia es la presión `PT101_Presion` en la séptima cifra decimal (1.2275000 contra 1.2274999 bar), por el redondeo de un resultado intermedio REAL en las cajas del Ladder.

---

## 11. Operación

1. Abrir el proyecto `Linea-Jugos` en Open Industry Project.
2. (Opcional) Cambiar la receta en el panel PLC / Watch: `frutas_seleccionadas`, `suplementos_seleccionados`, `lote_jugos_leche`, `lote_jugos_agua`.
3. Pulsar **Play** (▶, `Espacio` o `F5`).
4. Hacer clic en el **Pulsador de inicio**, junto al panel, y pulsar la tecla **`C`** ("usar"). Un clic con el ratón solo lo selecciona. Antes hay que hacer clic en la vista 3D para que la `C` no se escriba en el editor del PLC.
5. Seguir el proceso en el panel HMI y en la baliza. En el panel PLC, el diagrama Ladder ilumina los contactos y bobinas que conducen.

---

## 12. Cómo ver los gráficos

| Programa | Cómo |
|---|---|
| **Mermaid Live** (web) | Abrir <https://mermaid.live>, pegar el contenido de un `.mmd` y exportar a PNG o SVG |
| **VS Code** | Instalar la extensión *Markdown Preview Mermaid Support* y abrir la vista previa del MD (`Ctrl+Shift+V`) |
| **Obsidian / Typora** | Abrir este MD: dibujan Mermaid sin configurar nada |
| **GitHub / GitLab** | Subir el MD: los bloques `mermaid` se dibujan solos |
| **draw.io** | *Organizar → Insertar → Avanzado → Mermaid* y pegar el código |

Archivos de la carpeta `diagramas/`:

- `diagramas/01_tramos_flujo.mmd`
- `diagramas/02_arquitectura_control.mmd`
- `diagramas/03_grafcet_vista_general.mmd`
- `diagramas/04_grafcet_G0_proceso.mmd`
- `diagramas/05_grafcet_G1_llenado.mmd`
- `diagramas/06_grafcet_G2_etiquetado.mmd`
- `diagramas/07_grafcet_G3_encajonado.mmd`
- `diagramas/08_grafcet_G4_G5_cajas.mmd`
- `diagramas/09_grafcet_G6_envoltura.mmd`
- `diagramas/10_grafcet_G7_palets.mmd`
- `diagramas/11_grafcet_G8_robot.mmd`
- `diagramas/12_secuencia_paletizado.mmd`
- `diagramas/13_secuencia_encajonado.mmd`
- `diagramas/14_cronograma_lote.mmd`
- `diagramas/15_ladder_estructura.mmd`
