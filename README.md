# Línea de Jugos · Proyecto de Automatización Industrial

Simulación de una línea de producción de jugos en **Open Industry Project (OIP)**, controlada por un PLC programado en **Ladder (IEC 61131-3)**. El proyecto se construyó con **Claude Code** como agente de programación, que maneja el simulador a través de su servidor MCP.

La línea dosifica y mezcla jugos con base de leche o de agua, los embotella, los etiqueta según su tipo y los pone en cajas de 4 o 6. Después envuelve cada caja con film, un robot de seis ejes la pasa a un palé y el palé se despacha al muelle.

```mermaid
flowchart LR
  classDef tramo fill:#eef4fb,stroke:#3a6ea5,stroke-width:2px,color:#0b2545
  T1["<b>T1</b> Dosificación<br/>y mezcla"]:::tramo --> T2["<b>T2</b> Embotellado"]:::tramo --> T3["<b>T3</b> Lectura y<br/>etiquetado"]:::tramo --> T4["<b>T4</b> Clasificación<br/>y encajonado"]:::tramo
  T4 --> T5["<b>T5</b> Envoltura<br/>y conteo"]:::tramo --> T6["<b>T6</b> Paletizado<br/>robot R-601"]:::tramo --> T7["<b>T7</b> Transporte<br/>y despacho"]:::tramo
```

## Documentación

**[docs/Linea-Jugos_Documentacion.md](docs/Linea-Jugos_Documentacion.md)** reúne:

- los tramos de la línea;
- la lista completa de entradas y salidas;
- el programa Ladder;
- los **GRAFCET** del proceso (G0 a G8);
- los diagramas de secuencia;
- el cronograma de un lote y las pruebas.

Los gráficos también están sueltos en [docs/diagramas/](docs/diagramas/) como archivos Mermaid (`.mmd`). Se pueden pegar en <https://mermaid.live> para exportarlos a PNG o SVG.

## Estructura

| Carpeta / archivo | Contenido |
|---|---|
| `project.json` · `scene.json` | El proyecto de Open Industry Project: equipos, posiciones y cableado |
| `plc/Main.ld` | Programa del PLC en Ladder: 271 renglones, 9 máquinas de estados |
| `respaldo/Main_texto_estructurado.st` | La misma lógica en texto estructurado (ST) |
| `parts/` | Equipos propios: tanques, llenadora, etiquetadora, encajonadora, botellas, panel HMI. También las copias de los equipos de OIP que usa la escena |
| `tests/` | Pruebas automáticas de la línea |
| `docs/` | Documentación y diagramas |
| `AGENTS.md` | Guía que OIP genera para agentes de IA al guardar el proyecto |

## Cómo abrirlo

1. Instalar **Open Industry Project** (versión de escritorio).
2. Abrir esta carpeta como proyecto.
3. Pulsar **Play**, hacer clic en el **Pulsador de inicio** y pulsar la tecla **`C`**.

La receta del lote por defecto es fresa + mango, proteína, 4 botellas de leche y 6 de agua. Se cambia en el panel PLC con `frutas_seleccionadas`, `suplementos_seleccionados`, `lote_jugos_leche` y `lote_jugos_agua`.

## Pruebas

| Prueba | Chequeos |
|---|---|
| Fases 1-3: dosifica, mezcla, llena, lee y etiqueta (2+2) | 10 ✅ |
| Fases 4-6: encajonar, envolver, paletizar y despachar (4+6) | 17 ✅ |
| Regla estricta: 5 de leche despachan una caja de 4 | 13 ✅ |
| Validación: un lote vacío no arranca | 8 ✅ |

Cuatro controles negativos comprueban que las pruebas detectan fallos, rompiendo algo a propósito: sin arranque, caja de 5, botellas volcadas y palé corrido. Además, las versiones en Ladder y en texto estructurado dan resultados idénticos en las 4 pruebas.

## Autor

Luis Fernández Cárdenas · Automatización Industrial II · UNSCH
