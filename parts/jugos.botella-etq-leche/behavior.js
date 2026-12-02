// Botella etiquetada leche: the bottle as the labeller leaves it, full and with its label band;, cargo with its own body. Passive payload.
// Its product attributes are what the machines of the line write on it: the filler marks tipo_base
// (1 = leche, 2 = agua), codigo (tipo*100 + frutas*10 + suplementos) and lleno; the labeller marks etiquetado.
definePart({
  params: {
    color: { type: 'color', default: '#f5e6c4', label: 'Color', desc: 'Tint of the full bottle.' },
    mass: { type: 'number', default: 0.55, min: 0.05, max: 5, label: 'Masa (kg)', desc: 'A filled 0.5 L bottle.' },
    tipo_base: { type: 'number', default: 0, attribute: true, label: 'tipo_base', desc: '0 vacia, 1 leche, 2 agua.' },
    codigo: { type: 'number', default: 0, attribute: true, label: 'codigo', desc: 'tipo*100 + frutas*10 + suplementos.' },
    lleno: { type: 'boolean', default: false, attribute: true, label: 'lleno', desc: 'Set by the filler.' },
    etiquetado: { type: 'boolean', default: false, attribute: true, label: 'etiquetado', desc: 'Set by the labeller.' },
  },
  step() {},
})
