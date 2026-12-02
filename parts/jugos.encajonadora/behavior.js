// Encajonadora: a cartesian pick-and-place over the sorting station, the case packer of Fase 4. Origin = the floor
// under the pick point, where the blade stop seats each bottle on C-101. Joints: x along the line, z across it, y down.
// On a rising tomarTag, with destinoTag (1 leche, 2 agua) and slotTag (0-based place in that case), it lowers onto the
// bottle, takes it with the cup, lifts it clear of the guards, carries it over its slot, sets it down standing a
// centimetre above the case floor and lets go; doneTag is then true until tomarTag drops. readyTag is true while it
// waits at home. A bottle dropped off the belt into a case falls over; a packer that sets it down does not.
// Slots (from the case centres in the params): leche 2 x 2, agua 2 x 3, pitch slotPitch.
let phase = 'idle'
let t = 0
let tx = 0
let tz = 0
let fallo = false
const CERCA = 0.002
definePart({
  joints: ['x', 'z', 'y'],
  grippers: ['pinza'],
  lamps: ['piloto'],
  params: {
    speed: { type: 'number', default: 0.6, min: 0.1, max: 2, unit: 'm/s', label: 'Velocidad (m/s)', desc: 'Travel speed of the x and z axes.' },
    liftSpeed: { type: 'number', default: 0.5, min: 0.1, max: 2, unit: 'm/s', label: 'Velocidad vertical (m/s)', desc: 'Speed of the y axis.' },
    pickDepth: { type: 'number', default: 0.28, min: 0, max: 0.95, label: 'Bajada a tomar (m)', desc: 'How far the cup lowers onto a bottle on the belt.' },
    placeDepth: { type: 'number', default: 0.84, min: 0, max: 0.95, label: 'Bajada a dejar (m)', desc: 'How far it lowers into a case to set the bottle down.' },
    lecheX: { type: 'number', default: 0, label: 'Caja leche X (m)', desc: 'Centre of the milk case, along x from the origin.' },
    lecheZ: { type: 'number', default: -0.9, label: 'Caja leche Z (m)', desc: 'Centre of the milk case, along z from the origin.' },
    aguaX: { type: 'number', default: 1.56, label: 'Caja agua X (m)', desc: 'Centre of the water case, along x from the origin.' },
    aguaZ: { type: 'number', default: -0.075, label: 'Caja agua Z (m)', desc: 'Centre of the water case, along z from the origin.' },
    tomarTag: { type: 'tag', dir: 'in', stType: 'BOOL', default: '', label: 'Tomar (tag)', group: 'Comms', desc: 'Rising edge: pick the bottle at the station and place it.' },
    destinoTag: { type: 'tag', dir: 'in', stType: 'INT', default: '', label: 'Destino (tag)', group: 'Comms', desc: '1 = milk case, 2 = water case.' },
    slotTag: { type: 'tag', dir: 'in', stType: 'INT', default: '', label: 'Hueco (tag)', group: 'Comms', desc: '0-based place in the case.' },
    doneTag: { type: 'tag', dir: 'out', stType: 'BOOL', default: '', label: 'Hecho (tag)', group: 'Comms', desc: 'True once the bottle is set down, until tomarTag drops.' },
    readyTag: { type: 'tag', dir: 'out', stType: 'BOOL', default: '', label: 'Listo (tag)', group: 'Comms', desc: 'True while waiting at home.' },
    faultTag: { type: 'tag', dir: 'out', stType: 'BOOL', default: '', label: 'Fallo (tag)', group: 'Comms', desc: 'True after a pick that found no bottle, until the next pick.' },
  },
  step(ctx) {
    const p = ctx.params
    const m = ctx.measured.joints
    const at = (j, v) => Math.abs((m[j] ?? 0) - v) < CERCA
    let gx = 0, gz = 0, gy = 0
    let grip = false
    if (phase === 'idle' && p.tomarTag && ctx.rising(p.tomarTag) && at('x', 0) && at('z', 0) && at('y', 0)) {
      const destino = p.destinoTag ? Math.round(Number(ctx.readNumber(p.destinoTag)) || 0) : 1
      const slot = p.slotTag ? Math.max(0, Math.round(Number(ctx.readNumber(p.slotTag)) || 0)) : 0
      if (destino === 2) {
        tx = p.aguaX + (slot % 2 === 0 ? -0.065 : 0.065)
        tz = p.aguaZ + [-0.17, 0, 0.17][Math.min(2, Math.floor(slot / 2))]
      } else {
        tx = p.lecheX + (slot % 2 === 0 ? -0.055 : 0.055)
        tz = p.lecheZ + (slot < 2 ? 0.065 : -0.065)
      }
      fallo = false
      phase = 'bajaTomar'
    }
    if (phase === 'bajaTomar') { gy = p.pickDepth; if (at('y', gy)) { phase = 'agarra'; t = 0 } }
    if (phase === 'agarra') {
      gy = p.pickDepth; grip = true; t += ctx.dt
      if (ctx.measured.grips.pinza && t > 0.15) phase = 'sube'
      else if (t > 1) { fallo = true; grip = false; phase = 'subeVacia' }
    }
    if (phase === 'sube') { grip = true; if (at('y', 0)) phase = 'viaja' }
    if (phase === 'viaja') { grip = true; gx = tx; gz = tz; if (at('x', tx) && at('z', tz)) phase = 'bajaDejar' }
    if (phase === 'bajaDejar') { grip = true; gx = tx; gz = tz; gy = p.placeDepth; if (at('y', gy)) { phase = 'suelta'; t = 0 } }
    if (phase === 'suelta') { gx = tx; gz = tz; gy = p.placeDepth; t += ctx.dt; if (t > 0.3) phase = 'subeVacia' }
    if (phase === 'subeVacia') { gx = m.x ?? 0; gz = m.z ?? 0; if (at('y', 0)) phase = 'vuelve' }
    if (phase === 'vuelve' && at('x', 0) && at('z', 0)) phase = 'hecho'
    if (phase === 'hecho' && (!p.tomarTag || !ctx.readTag(p.tomarTag))) phase = 'idle'
    const vh = p.speed * ctx.dt
    const vv = p.liftSpeed * ctx.dt
    ctx.joints.x = ctx.approach(m.x ?? 0, gx, vh)
    ctx.joints.z = ctx.approach(m.z ?? 0, gz, vh)
    ctx.joints.y = ctx.approach(m.y ?? 0, gy, vv)
    ctx.grips.pinza = grip
    ctx.lamps.piloto = phase !== 'idle' && phase !== 'hecho'
    const dejada = phase === 'subeVacia' || phase === 'vuelve' || phase === 'hecho'
    if (p.doneTag) ctx.writeTag(p.doneTag, dejada && !fallo)
    if (p.readyTag) ctx.writeTag(p.readyTag, phase === 'idle' && at('x', 0) && at('z', 0) && at('y', 0))
    if (p.faultTag) ctx.writeTag(p.faultTag, fallo)
    ctx.display('cap', phase === 'idle' ? 'ENCAJONADORA' : (fallo ? 'SIN BOTELLA' : 'ENCAJONANDO'))
  },
})
