// Panel HMI: shows the line's operating data, written by the PLC. Operator inputs (lots, selections, start) are
// PLC variables set from the PLC panel, the agent tools, or the Start push button beside it.
const ESTADOS = ['REPOSO', 'DOSIFICANDO', 'MEZCLANDO', 'EMBOTELLANDO', 'VACIANDO MEZCLADOR', 'FIN DE LOTE', 'ERROR: LOTE 0']
const FRUTAS = ['Fresa', 'Mango', 'Pina']
const SUPL = ['Proteina', 'Vitaminas']
function lista(mask, nombres) {
  const out = []
  for (let i = 0; i < nombres.length; i++) if ((mask >> i) & 1) out.push(nombres[i])
  return out.length ? out.join(' + ') : '(ninguno)'
}
function num(ctx, tag) { return tag ? Math.round(Number(ctx.readNumber(tag)) || 0) : 0 }
function real(ctx, tag) { return tag ? Number(ctx.readNumber(tag)) || 0 : 0 }
definePart({
  params: {
    estadoTag: { type: 'tag', dir: 'in', stType: 'INT', default: '', label: 'Estado', group: 'Comms', desc: 'State number.' },
    frutasTag: { type: 'tag', dir: 'in', stType: 'INT', default: '', label: 'Frutas (bits)', group: 'Comms', desc: 'bit0 fresa, bit1 mango, bit2 pina.' },
    suplTag: { type: 'tag', dir: 'in', stType: 'INT', default: '', label: 'Suplementos (bits)', group: 'Comms', desc: 'bit0 proteina, bit1 vitaminas.' },
    loteLecheTag: { type: 'tag', dir: 'in', stType: 'INT', default: '', label: 'Lote leche', group: 'Comms', desc: 'Bottles to make with milk base.' },
    loteAguaTag: { type: 'tag', dir: 'in', stType: 'INT', default: '', label: 'Lote agua', group: 'Comms', desc: 'Bottles to make with water base.' },
    llenasLecheTag: { type: 'tag', dir: 'in', stType: 'INT', default: '', label: 'Llenas leche', group: 'Comms', desc: 'Filled milk bottles.' },
    llenasAguaTag: { type: 'tag', dir: 'in', stType: 'INT', default: '', label: 'Llenas agua', group: 'Comms', desc: 'Filled water bottles.' },
    cajasLecheTag: { type: 'tag', dir: 'in', stType: 'INT', default: '', label: 'Cajas leche', group: 'Comms', desc: 'Dispatched milk cases.' },
    cajasAguaTag: { type: 'tag', dir: 'in', stType: 'INT', default: '', label: 'Cajas agua', group: 'Comms', desc: 'Dispatched water cases.' },
    nivelTag: { type: 'tag', dir: 'in', stType: 'REAL', default: '', label: 'Nivel mezclador %', group: 'Comms', desc: 'Mixer level.' },
    caudalTag: { type: 'tag', dir: 'in', stType: 'REAL', default: '', label: 'Caudal L/min', group: 'Comms', desc: 'Outlet flow.' },
  },
  step(ctx) {
    const p = ctx.params
    const e = num(ctx, p.estadoTag)
    ctx.display('l1', 'LINEA DE JUGOS  -  ' + (ESTADOS[e] || ('ESTADO ' + e)))
    ctx.display('l2', 'Lote leche: ' + num(ctx, p.loteLecheTag) + '    Lote agua: ' + num(ctx, p.loteAguaTag))
    ctx.display('l3', 'Frutas: ' + lista(num(ctx, p.frutasTag), FRUTAS))
    ctx.display('l4', 'Suplementos: ' + lista(num(ctx, p.suplTag), SUPL))
    ctx.display('l5', 'Llenas  leche: ' + num(ctx, p.llenasLecheTag) + '   agua: ' + num(ctx, p.llenasAguaTag))
    ctx.display('l6', 'Cajas despachadas  leche: ' + num(ctx, p.cajasLecheTag) + '   agua: ' + num(ctx, p.cajasAguaTag))
    ctx.display('l7', 'Mezclador: ' + real(ctx, p.nivelTag).toFixed(0) + ' %    Caudal: ' + real(ctx, p.caudalTag).toFixed(1) + ' L/min')
    ctx.display('l8', 'Leche: 4 bot/caja   Agua: 6 bot/caja')
  },
})
