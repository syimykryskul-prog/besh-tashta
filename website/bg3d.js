/* Фон страницы в 3D: «созвездие» — люди-звёзды, связанные друг с другом.
   По линиям бегут огоньки (помощь передаётся от одного к другому).
   Созвездие поворачивается при прокрутке и за мышкой. */
(function () {
  if (!window.THREE) return;
  const canvas = document.getElementById('bg3d');
  if (!canvas) return;
  let renderer;
  try {
    renderer = new THREE.WebGLRenderer({ canvas, antialias: true, alpha: true, powerPreference: 'low-power' });
  } catch (e) { return; }
  if (!renderer.getContext()) return;
  document.documentElement.classList.add('bg3d-on');

  const calm = matchMedia('(prefers-reduced-motion: reduce)').matches;
  const small = innerWidth < 760;
  renderer.setPixelRatio(Math.min(devicePixelRatio, small ? 1.5 : 2));
  renderer.setClearColor(0x000000, 0);

  const scene = new THREE.Scene();
  scene.fog = new THREE.FogExp2(0x021A24, 0.028);
  const camera = new THREE.PerspectiveCamera(60, 1, 0.1, 200);
  camera.position.set(0, 0, 14);
  const G = new THREE.Group();
  scene.add(G);

  /* детерминированный «случай», чтобы картинка была одинаковой */
  let seed = 7;
  const rnd = () => ((seed = (seed * 16807) % 2147483647) / 2147483647);

  const N = small ? 150 : 260;
  const pts = [];
  for (let i = 0; i < N; i++) {
    pts.push(new THREE.Vector3((rnd() - .5) * 64, (rnd() - .5) * 40, -6 - rnd() * 44));
  }

  /* связи: каждый с 2–3 ближайшими */
  const edges = [], adj = pts.map(() => []), key = new Set();
  pts.forEach((a, i) => {
    const near = pts.map((b, j) => [a.distanceToSquared(b), j]).filter(x => x[1] !== i).sort((x, y) => x[0] - y[0]);
    const k = 2 + (i % 2);
    for (let n = 0; n < k; n++) {
      const [d2, j] = near[n];
      if (d2 > 90) break;
      const id = i < j ? i + '_' + j : j + '_' + i;
      if (key.has(id)) continue;
      key.add(id); edges.push([i, j]); adj[i].push(j); adj[j].push(i);
    }
  });

  const MIST = new THREE.Color('#B5D3DC'), LIME = new THREE.Color('#E0F678'), TEAL = new THREE.Color('#2E8FB0');
  const hub = i => i % 11 === 0;

  /* линии */
  const lp = new Float32Array(edges.length * 6), lc = new Float32Array(edges.length * 6);
  edges.forEach(([a, b], e) => {
    [pts[a], pts[b]].forEach((p, k) => {
      lp.set([p.x, p.y, p.z], e * 6 + k * 3);
      const c = (hub(a) || hub(b)) ? LIME : TEAL;
      lc.set([c.r, c.g, c.b], e * 6 + k * 3);
    });
  });
  const lg = new THREE.BufferGeometry();
  lg.setAttribute('position', new THREE.BufferAttribute(lp, 3));
  lg.setAttribute('color', new THREE.BufferAttribute(lc, 3));
  G.add(new THREE.LineSegments(lg, new THREE.LineBasicMaterial({
    vertexColors: true, transparent: true, opacity: .32, depthWrite: false, blending: THREE.AdditiveBlending
  })));

  /* круглая мягкая точка */
  const dot = (() => {
    const c = document.createElement('canvas'); c.width = c.height = 64;
    const x = c.getContext('2d'), g = x.createRadialGradient(32, 32, 0, 32, 32, 32);
    g.addColorStop(0, 'rgba(255,255,255,1)'); g.addColorStop(.25, 'rgba(255,255,255,.85)');
    g.addColorStop(.5, 'rgba(255,255,255,.18)'); g.addColorStop(1, 'rgba(255,255,255,0)');
    x.fillStyle = g; x.fillRect(0, 0, 64, 64);
    const t = new THREE.CanvasTexture(c); return t;
  })();

  /* звёзды-люди: шейдер с мерцанием */
  const pp = new Float32Array(N * 3), pc = new Float32Array(N * 3), ps = new Float32Array(N), ph = new Float32Array(N);
  pts.forEach((p, i) => {
    pp.set([p.x, p.y, p.z], i * 3);
    const c = hub(i) ? LIME : MIST; pc.set([c.r, c.g, c.b], i * 3);
    ps[i] = hub(i) ? 2.6 : 1 + rnd() * .8; ph[i] = rnd() * 6.28;
  });
  const sg = new THREE.BufferGeometry();
  sg.setAttribute('position', new THREE.BufferAttribute(pp, 3));
  sg.setAttribute('color', new THREE.BufferAttribute(pc, 3));
  sg.setAttribute('size', new THREE.BufferAttribute(ps, 1));
  sg.setAttribute('phase', new THREE.BufferAttribute(ph, 1));
  const sm = new THREE.ShaderMaterial({
    uniforms: { t: { value: 0 }, map: { value: dot }, scale: { value: 1 } },
    vertexShader: `attribute float size; attribute float phase; attribute vec3 color; varying vec3 vC; varying float vA; uniform float t; uniform float scale;
      void main(){ vC=color; vA=.65+.35*sin(t*1.6+phase);
        vec4 mv=modelViewMatrix*vec4(position,1.); gl_Position=projectionMatrix*mv;
        gl_PointSize=size*scale*(26./-mv.z)*(.85+.15*sin(t*2.+phase)); }`,
    fragmentShader: `uniform sampler2D map; varying vec3 vC; varying float vA;
      void main(){ vec4 d=texture2D(map,gl_PointCoord); gl_FragColor=vec4(vC,d.a*vA); }`,
    transparent: true, depthWrite: false, blending: THREE.AdditiveBlending
  });
  G.add(new THREE.Points(sg, sm));

  /* огоньки, бегущие по связям */
  const M = small ? 26 : 48, runners = [];
  const rp = new Float32Array(M * 3);
  for (let m = 0; m < M; m++) {
    const e = edges[Math.floor(rnd() * edges.length)];
    runners.push({ a: e[0], b: e[1], t: rnd(), v: .25 + rnd() * .35 });
  }
  const rg = new THREE.BufferGeometry();
  rg.setAttribute('position', new THREE.BufferAttribute(rp, 3));
  G.add(new THREE.Points(rg, new THREE.PointsMaterial({
    color: LIME, size: small ? .55 : .7, map: dot, transparent: true, depthWrite: false, blending: THREE.AdditiveBlending
  })));
  const tmp = new THREE.Vector3();
  function moveRunners(dt) {
    runners.forEach((r, m) => {
      r.t += dt * r.v;
      if (r.t >= 1) {
        const nb = adj[r.b].filter(x => x !== r.a);
        const nx = nb.length ? nb[Math.floor(rnd() * nb.length)] : r.a;
        r.a = r.b; r.b = nx; r.t = 0;
      }
      tmp.lerpVectors(pts[r.a], pts[r.b], r.t);
      rp.set([tmp.x, tmp.y, tmp.z], m * 3);
    });
    rg.attributes.position.needsUpdate = true;
  }

  /* размер, видимость, ввод */
  let W = 0, H = 0;
  function resize() {
    W = innerWidth; H = innerHeight;
    renderer.setSize(W, H, false); camera.aspect = W / H; camera.updateProjectionMatrix();
    sm.uniforms.scale.value = renderer.getPixelRatio() * (small ? 1.1 : 1.4);
    draw(0);
  }
  let mx = 0, my = 0, cx = 0, cy = 0, sy = scrollY, ry = 0;
  addEventListener('pointermove', e => { mx = e.clientX / W - .5; my = e.clientY / H - .5; }, { passive: true });
  const pw = document.getElementById('pw');
  function visible() {
    const b = pw ? pw.getBoundingClientRect().bottom : 0;
    return b < H * 1.02;
  }

  function draw(dt) {
    cx += (mx - cx) * .04; cy += (my - cy) * .04;
    const s = scrollY;
    ry += (s - ry) * (calm ? 1 : .08);
    G.rotation.y = ry * .00022 + cx * .25;
    G.rotation.x = cy * .14 + Math.sin(ry * .0004) * .08;
    camera.position.z = 14 - Math.min(ry * .0028, 34);
    camera.position.y = -cy * 1.2;
    if (dt) moveRunners(dt);
    renderer.render(scene, camera);
  }

  let last = performance.now(), on = false;
  function loop(now) {
    const dt = Math.min(.05, (now - last) / 1000); last = now;
    const v = visible();
    if (v !== on) { on = v; canvas.classList.toggle('on', v); }
    if (v) { sm.uniforms.t.value = now / 1000; draw(dt); }
    requestAnimationFrame(loop);
  }
  addEventListener('resize', resize);
  resize();
  if (calm) {
    moveRunners(0);
    addEventListener('scroll', () => { const v = visible(); canvas.classList.toggle('on', v); if (v) draw(0); }, { passive: true });
    canvas.classList.toggle('on', visible()); draw(0);
  } else requestAnimationFrame(loop);
})();
