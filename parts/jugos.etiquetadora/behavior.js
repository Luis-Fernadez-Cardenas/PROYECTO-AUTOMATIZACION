// Etiquetadora: a tamp labeller beside the conveyor (body on the -Z side). Origin = belt surface at the bottle's
// centre. On a rising labelTag the pad travels to the bottle; when its lens touches it, the labeller reads the
// bottle's marks and swaps it for the labelled product of its tipo (blue band = leche, red band = agua): removed this
// tick, made in its place on the next with the same marks plus etiquetado. Then the pad returns. tipoTag publishes the
// tipo it read; doneTag is true after a label until labelTag drops. Why a swap: see jugos.llenadora.
let phase = 'idle'
let tipo = 0
let marcas = {}
definePart({
  joints: ['aplica'],
  lamps: ['piloto'],
  params: {
    stroke: { type: 'number', default: 0.28, min: 0.05, max: 0.3, label: 'Carrera (m)', desc: 'How far the pad travels toward the bottle.' },
    bottleHeight: { type: 'number', default: 0.2, min: 0.05, max: 1, label: 'Alto botella (m)', desc: 'The labelled bottle is made with its centre at half this height.' },
    botellaLeche: { type: 'string', product: true, default: 'jugos.botella-etq-leche', label: 'Botella etiquetada leche', desc: 'The product a milk bottle becomes.' },
    botellaAgua: { type: 'string', product: true, default: 'jugos.botella-etq-agua', label: 'Botella etiquetada agua', desc: 'The product a water bottle becomes.' },
    labelTag: { type: 'tag', dir: 'in', stType: 'BOOL', default: '', label: 'Etiquetar (tag)', group: 'Comms', desc: 'Rising edge applies one label.' },
    tipoTag: { type: 'tag', dir: 'out', stType: 'INT', default: '', label: 'Tipo leido (tag)', group: 'Comms', desc: 'tipo_base read off the bottle.' },
    doneTag: { type: 'tag', dir: 'out', stType: 'BOOL', default: '', label: 'Etiquetado (tag)', group: 'Comms', desc: 'True after a label until labelTag drops.' },
  },
  step(ctx) {
    const p = ctx.params
    const pos = ctx.measured.joints.aplica ?? 0
    if (phase === 'swap') {
      ctx.spawn({ part: tipo === 2 ? p.botellaAgua : p.botellaLeche, offset: [0, p.bottleHeight / 2, 0], marks: { ...marcas, etiquetado: true } })
      phase = 'back'
    }
    if (phase === 'idle' && p.labelTag && ctx.rising(p.labelTag)) phase = 'out'
    if (phase === 'out') {
      const s = ctx.sense('lente')
      if (s.hit) {
        const m = s.marks || {}
        tipo = Number(m.tipo_base) || 0
        marcas = { tipo_base: tipo, codigo: Number(m.codigo) || 0, lleno: !!m.lleno }
        ctx.despawn('puesto')
        phase = 'swap'
      } else if (pos >= p.stroke - 0.002) {
        phase = 'back' // nothing there: return without a label
      }
    }
    if (phase === 'back' && pos <= 0.002) phase = 'done'
    if (phase === 'done' && (!p.labelTag || !ctx.readTag(p.labelTag))) phase = 'idle'
    ctx.joints.aplica = ctx.approach(pos, phase === 'out' ? p.stroke : 0, 1.2 * ctx.dt)
    ctx.lamps.piloto = phase === 'out' || phase === 'swap' || phase === 'back'
    if (p.tipoTag) ctx.writeNumber(p.tipoTag, tipo)
    if (p.doneTag) ctx.writeTag(p.doneTag, phase === 'done')
    ctx.display('cap', tipo === 2 ? 'ETIQUETA AGUA' : (tipo === 1 ? 'ETIQUETA LECHE' : 'ETIQUETADORA'))
  },
})
