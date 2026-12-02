// Tubo: a stainless pipe run from the origin along local +X, at the origin's height. Visual only.
definePart({
  params: {
    largo: { type: 'number', default: 2, min: 0.1, max: 30, label: 'Largo (m)', desc: 'Length of the run.' },
  },
  step() {},
})
