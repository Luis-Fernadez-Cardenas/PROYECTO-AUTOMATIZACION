// Llenadora: a single-head filler over the bottle conveyor. Origin = belt surface at the bottle's centre.
// The PLC stops a bottle under the nozzle (eye + blade stop), sets tipoTag (1 leche, 2 agua) and codigoTag, and
// raises fillTag. The nozzle lowers for fillTime; then the empty bottle is swapped for a full one: removed this tick,
// and on the next the same product is made in its place, tinted with the liquid and born with tipo_base, codigo and
// lleno. doneTag goes true until fillTag drops.
// Why a swap: ctx.dress fits only a load (a body with something resting on it, core/cargoWrap wrapLoad), so it draws
// nothing on a lone bottle, and a cargo body's tint is fixed when it is made. The PLC's eye timers (400 ms to seat,
// 300 ms to clear) ride over the one-tick gap. The removal counts as a line completion in the run's statistics.
let phase = 'idle'
let t = 0
let tipo = 0
let codigo = 0
const LIQUIDO = { 1: [0xf5 / 255, 0xe6 / 255, 0xc4 / 255], 2: [1, 0x8c / 255, 0x1a / 255] }
definePart({
  joints: ['baja'],
  lamps: ['piloto'],
  params: {
    fillTime: { type: 'number', default: 2.5, min: 0.2, max: 30, unit: 's', label: 'Tiempo de llenado (s)', desc: 'Seconds to fill one bottle.' },
    bottleHeight: { type: 'number', default: 0.2, min: 0.05, max: 1, label: 'Alto botella (m)', desc: 'The full bottle is made with its centre at half this height.' },
    botella: { type: 'string', product: true, default: 'jugos.botella', label: 'Botella llena', desc: 'The product the full bottle is made as.' },
    fillTag: { type: 'tag', dir: 'in', stType: 'BOOL', default: '', label: 'Llenar (tag)', group: 'Comms', desc: 'Rising edge starts one fill.' },
    tipoTag: { type: 'tag', dir: 'in', stType: 'INT', default: '', label: 'Tipo base (tag)', group: 'Comms', desc: '1 leche, 2 agua.' },
    codigoTag: { type: 'tag', dir: 'in', stType: 'INT', default: '', label: 'Codigo (tag)', group: 'Comms', desc: 'Written on the bottle as codigo.' },
    busyTag: { type: 'tag', dir: 'out', stType: 'BOOL', default: '', label: 'Llenando (tag)', group: 'Comms', desc: 'True while filling.' },
    doneTag: { type: 'tag', dir: 'out', stType: 'BOOL', default: '', label: 'Lleno (tag)', group: 'Comms', desc: 'True after a fill until fillTag drops.' },
  },
  step(ctx) {
    const p = ctx.params
    if (phase === 'swap') {
      ctx.spawn({ part: p.botella, color: LIQUIDO[tipo] || LIQUIDO[1], offset: [0, p.bottleHeight / 2, 0], marks: { tipo_base: tipo, codigo, lleno: true } })
      phase = 'done'
    }
    if (phase === 'idle' && p.fillTag && ctx.rising(p.fillTag) && ctx.zone('puesto') > 0) {
      phase = 'filling'
      t = 0
      tipo = p.tipoTag ? Math.round(Number(ctx.readNumber(p.tipoTag)) || 0) : 1
    }
    if (phase === 'filling') {
      t += ctx.dt
      if (t >= p.fillTime) {
        codigo = p.codigoTag ? Math.round(Number(ctx.readNumber(p.codigoTag)) || 0) : tipo * 100
        ctx.despawn('puesto')
        phase = 'swap'
      }
    }
    if (phase === 'done' && (!p.fillTag || !ctx.readTag(p.fillTag))) phase = 'idle'
    ctx.joints.baja = ctx.approach(ctx.measured.joints.baja ?? 0, phase === 'filling' ? 0.07 : 0, 0.4 * ctx.dt)
    ctx.lamps.piloto = phase === 'filling'
    if (p.busyTag) ctx.writeTag(p.busyTag, phase === 'filling' || phase === 'swap')
    if (p.doneTag) ctx.writeTag(p.doneTag, phase === 'done')
    ctx.display('cap', phase === 'filling' ? 'LLENANDO ' + (tipo === 2 ? 'AGUA' : 'LECHE') + ' ' + Math.round(100 * ctx.clamp(t / p.fillTime, 0, 1)) + ' %' : (phase === 'done' ? 'LLENO' : 'LLENADORA'))
  },
})
