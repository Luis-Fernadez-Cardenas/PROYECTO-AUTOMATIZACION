// Tanque: a process tank (or a hopper with Tolva on). Shows what the PLC tells it: the level on a float in a sight
// glass and in the caption, the outlet valve on a lamp (green = open), and the agitator turning while commanded.
// The process itself (flows, volumes) is the PLC program's: this part only displays it.
let angle = 0
definePart({
  joints: ['nivel', 'giro'],
  lamps: ['valvula'],
  params: {
    nombre: { type: 'string', default: 'T-101', label: 'TAG', desc: 'Instrument tag shown on the caption.' },
    contenido: { type: 'string', default: 'AGUA', label: 'Contenido', desc: 'What the tank holds.' },
    color: { type: 'color', default: '#c9d1d9', label: 'Color', desc: 'Shell colour.' },
    liquido: { type: 'color', default: '#3d8bfd', label: 'Color liquido', desc: 'Colour of the level float.' },
    tolva: { type: 'boolean', default: false, label: 'Tolva (fondo conico)', desc: 'Draw a hopper cone under the shell.' },
    agitador: { type: 'boolean', default: false, label: 'Agitador', desc: 'Motor, shaft and blades.' },
    levelTag: { type: 'tag', dir: 'in', stType: 'REAL', default: '', label: 'Nivel % (tag)', group: 'Comms', desc: 'Level 0-100 % written by the PLC.' },
    valveTag: { type: 'tag', dir: 'in', stType: 'BOOL', default: '', label: 'Valvula abierta (tag)', group: 'Comms', desc: 'Outlet valve command.' },
    agitateTag: { type: 'tag', dir: 'in', stType: 'BOOL', default: '', label: 'Agitador en marcha (tag)', group: 'Comms', desc: 'Agitator motor command.' },
  },
  step(ctx) {
    const p = ctx.params
    const level = p.levelTag ? ctx.clamp(Number(ctx.readNumber(p.levelTag)) || 0, 0, 100) : 0
    ctx.joints.nivel = level / 100 * 1.8
    const open = p.valveTag ? ctx.readTag(p.valveTag) === true : false
    ctx.lamps.valvula = open
    const running = p.agitador && p.agitateTag ? ctx.readTag(p.agitateTag) === true : false
    if (running) angle += ctx.dt * 6
    ctx.joints.giro = angle
    ctx.display('cap', p.nombre + ' ' + p.contenido + '  ' + level.toFixed(0) + ' %' + (open ? '  [ABIERTA]' : '') + (running ? '  [AGITANDO]' : ''))
  },
})
