// Tubo vertical: a stainless pipe rising from the origin along +Y. Visual only.
definePart({
  params: {
    alto: { type: 'number', default: 2, min: 0.1, max: 10, label: 'Alto (m)', desc: 'Height of the run.' },
  },
  step() {},
})
