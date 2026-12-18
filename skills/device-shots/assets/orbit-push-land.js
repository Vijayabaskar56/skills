// Usage: ba --session <name> script <skill>/assets/orbit-push-land.js --params '{"u":0.85,"v":0.81}'
// Keys the "orbit, push in, land" move (references/camera-moves.md) on a ready model: the camera
// orbits the device, pushes toward the UI element at screen position (u, v) and lands close on it.
// u and v run 0 to 1 from the screen's bottom-left. Optional params: frames (125), fps (30),
// lens (56), moveStart (0.88), moveLength (1.29), landStart (2.31), landLength (1.17), glide (2.5),
// close (1) scales the landing distance. Safe to rerun: it replaces its own camera.
const s = C.scene;
const p = Object.assign({u: 0.85, v: 0.81, frames: 125, fps: 30, lens: 56, moveStart: 0.88, moveLength: 1.29, landStart: 2.31, landLength: 1.17, glide: 2.5, close: 1}, params || {});
if (!s['screen_centre']) throw new Error('not a ready model: run prove-screens.py and open <modelsDir>/ready/<device>.blend');
const centre = Vector(s['screen_centre']), n = Vector(s['screen_normal']), up = Vector(s['screen_up']);
const right = up.cross(n), W = s['screen_mm'][0] / 1000, H = s['screen_mm'][1] / 1000, k = W / 0.2996;
const onScreen = (u, v) => centre.add(right.mul((u - 0.5) * W)).add(up.mul((v - 0.5) * H));
const body = centre.add(n.mul(0.07 * k)).add(up.mul(-0.03 * k));  // the device's visual centre, in front of the screen
const smooth = x => { x = Math.max(0, Math.min(1, x)); return x * x * x * (10 - 15 * x + 6 * x * x); };
const rad = d => d * Math.PI / 180;
const old = D.objects.get('Shot camera'); if (old) D.objects.remove(old);
const cam = D.objects.new('Shot camera', D.cameras.new('Shot camera'));
s.collection.objects.link(cam); s.camera = cam;
cam.data.lens = p.lens; cam.data.clip_start = 0.001; cam.data.clip_end = 200;
cam.data.dof.use_dof = true; cam.data.dof.aperture_blades = 9;
cam.rotation_mode = 'XYZ';
s.frame_start = 1; s.frame_end = p.frames; s.render.fps = p.fps;
for (let f = 1; f <= p.frames; f++) {
  const t = (f - 1) / p.fps;
  const glide = 1 - (1 - Math.min(1, t / p.glide)) ** 2, move = smooth((t - p.moveStart) / p.moveLength), land = smooth((t - p.landStart) / p.landLength);
  const yaw = rad(-34 + 29 * glide + 20 * move - 6 * land), pitch = rad(20 - 4 * glide - 7 * move + 2 * land);
  const wide = body.add(right.mul(-0.012 * k * (1 - glide))).add(n.mul(-0.033 * k * glide));
  const ui = onScreen(p.u - 0.033 * (1 - land), p.v - 0.107 * (1 - land));
  const target = wide.lerp(ui, move);
  const dist = k * ((1.128 - 0.272 * glide) * (1 - move) + (0.414 - 0.145 * land * p.close) * move);
  const pos = target.add(right.mul(dist * Math.sin(yaw) * Math.cos(pitch))).add(n.mul(dist * Math.cos(yaw) * Math.cos(pitch))).add(up.mul(dist * Math.sin(pitch)));
  const z = pos.sub(target).normalized(), x0 = up.cross(z).normalized(), y0 = z.cross(x0);
  const roll = rad(-4 * (1 - glide) + 3.4 * move - 2.1 * land), c = Math.cos(roll), sn = Math.sin(roll);
  const x = x0.mul(c).add(y0.mul(sn)), y = y0.mul(c).sub(x0.mul(sn));
  cam.location = pos;
  cam.rotation_euler = Matrix([[x[0], y[0], z[0]], [x[1], y[1], z[1]], [x[2], y[2], z[2]]]).to_euler('XYZ');
  cam.data.dof.focus_distance = pos.sub(onScreen(0.5 + (p.u - 0.5) * move, 0.5 + (p.v - 0.5) * move)).length;
  cam.data.dof.aperture_fstop = 15 + 35 * move;
  cam.keyframe_insert('location', {frame: f}); cam.keyframe_insert('rotation_euler', {frame: f});
  cam.data.dof.keyframe_insert('focus_distance', {frame: f}); cam.data.dof.keyframe_insert('aperture_fstop', {frame: f});
}
return {camera: cam.name, frames: p.frames, lands_on: [p.u, p.v], scale: +k.toFixed(3)};
