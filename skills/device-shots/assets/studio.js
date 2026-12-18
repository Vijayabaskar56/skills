// Usage: ba --session <name> script <skill>/assets/studio.js [--params '{"width":1920,"height":1080,"percentage":75,"samples":4,"fps":30,"frames":125,"floor":true}']
// Lights a ready model (prove-screens.py) as a soft product studio and sets the render preset.
// Everything is placed in the screen's own frame and scaled to the screen's width, so one layout
// serves a laptop, a display or a phone. Safe to rerun: it replaces what it made last time.
// Measured on a 0.30 m wide laptop screen (references/camera-moves.md); positions below are metres at that size.
const s = C.scene;
const p = Object.assign({width: 1920, height: 1080, percentage: 75, samples: 4, fps: 30, frames: 125, floor: true}, params || {});
if (!s['screen_centre']) throw new Error('not a ready model: run prove-screens.py and open <modelsDir>/ready/<device>.blend');
const centre = Vector(s['screen_centre']), n = Vector(s['screen_normal']), up = Vector(s['screen_up']);
const right = up.cross(n), k = s['screen_mm'][0] / 299.6;
const at = (r, f, u) => centre.add(right.mul(r * k)).add(n.mul(f * k)).add(up.mul(u * k));
for (const o of [...s.objects]) if (o.name.startsWith('Studio ')) D.objects.remove(o);

s.render.engine = 'CYCLES';
s.cycles.samples = p.samples; s.cycles.use_denoising = true;
s.cycles.max_bounces = 3; s.cycles.diffuse_bounces = 1; s.cycles.glossy_bounces = 2;
s.render.resolution_x = p.width; s.render.resolution_y = p.height; s.render.resolution_percentage = p.percentage;
s.render.fps = p.fps; s.frame_start = 1; s.frame_end = p.frames;
s.render.film_transparent = false; s.render.use_motion_blur = false;
s.view_settings.view_transform = 'Standard'; s.view_settings.look = 'None';

// The camera sees a light backdrop; the device is lit by a dimmer, cooler room.
const world = D.worlds.new('Studio'); world.use_nodes = true; s.world = world;
const wt = world.node_tree, bg = [...wt.nodes].find(x => x.type === 'BACKGROUND');
const path = wt.nodes.new('ShaderNodeLightPath'), mix = wt.nodes.new('ShaderNodeMix');
mix.data_type = 'RGBA';
mix.inputs.get('A').default_value = [0.213, 0.226, 0.25, 1];
mix.inputs.get('B').default_value = [0.905, 0.913, 0.922, 1];
wt.links.new(path.outputs.get('Is Camera Ray'), mix.inputs.get('Factor'));
wt.links.new(mix.outputs.get('Result'), bg.inputs.get('Color'));
bg.inputs.get('Strength').default_value = 1;

const target = at(0, 0.07, -0.04);
function light(name, pos, watts, w, h, color) {
  const data = D.lights.new('Studio ' + name, 'AREA');
  data.shape = 'RECTANGLE'; data.size = w * k; data.size_y = h * k; data.energy = watts * k * k; data.color = color;
  const o = D.objects.new('Studio ' + name, data);
  s.collection.objects.link(o);
  const z = pos.sub(target).normalized(), x = up.cross(z).normalized(), y = z.cross(x);
  o.matrix_world = [x[0], y[0], z[0], pos[0], x[1], y[1], z[1], pos[1], x[2], y[2], z[2], pos[2], 0, 0, 0, 1];
}
light('silk', at(-0.4, 0.43, 0.5), 5.5, 0.59, 0.54, [1, 0.985, 0.963]);
light('strip', at(0.42, -0.12, 0.26), 1.35, 0.09, 0.53, [0.91, 0.95, 1]);
light('ceiling', at(-0.09, -0.34, 0.63), 3.8, 0.83, 0.65, [1, 1, 1]);
light('warm edge', at(-0.44, -0.01, 0.06), 0.59, 0.04, 0.42, [1, 0.47, 0.29]);

let floor = null;
if (p.floor && Math.abs(up[2]) > 0.99) {  // a floor only makes sense under a device that stands upright
  let low = Infinity;
  for (const o of s.objects) if (o.type === 'MESH') for (const c of o.bound_box) low = Math.min(low, o.matrix_world.matmul(Vector(c))[2]);
  const mesh = D.meshes.new('Studio floor'), e = 40 * k;
  mesh.from_pydata([[-e, -e, low], [e, -e, low], [e, e, low], [-e, e, low]], [], [[0, 1, 2, 3]]);
  floor = D.objects.new('Studio floor', mesh);
  s.collection.objects.link(floor);
  floor.is_shadow_catcher = true;
}
return {scale: +k.toFixed(3), floor: floor ? 'shadow catcher' : 'none', lights: 4, preset: [p.width, p.height, p.percentage, p.samples, p.fps, p.frames]};
