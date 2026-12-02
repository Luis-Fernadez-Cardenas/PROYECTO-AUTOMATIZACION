// Medidor: a field instrument (flow meter, level or pressure transmitter). It shows the value the PLC writes.
definePart({
  params: {
    nombre: { type: 'string', default: 'FT-101', label: 'TAG', desc: 'Instrument tag.' },
    unidad: { type: 'string', default: 'L/min', label: 'Unidad', desc: 'Engineering unit.' },
    decimales: { type: 'number', default: 1, min: 0, max: 3, step: 1, label: 'Decimales', desc: 'Digits after the point.' },
    valueTag: { type: 'tag', dir: 'in', stType: 'REAL', default: '', label: 'Valor (tag)', group: 'Comms', desc: 'Measured value, written by the PLC.' },
  },
  step(ctx) {
    const p = ctx.params
    const v = p.valueTag ? Number(ctx.readNumber(p.valueTag)) || 0 : 0
    ctx.display('valor', p.nombre + ': ' + v.toFixed(p.decimales) + ' ' + p.unidad)
  },
})
