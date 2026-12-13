// 3D-шапка лендинга «Беш Ташта»: түндүк, горы, огоньки, люди. Three.js r149.
(function () {
  const hero = document.querySelector('.hero');
  const canvas = document.getElementById('gl');
  if (!window.THREE || !hero || !canvas) return;
  let renderer;
  try {
    renderer = new THREE.WebGLRenderer({ canvas, antialias: true, powerPreference: 'high-performance' });
  } catch (e) { return; }
  if (!renderer.getContext()) return;
  document.documentElement.classList.add('gl-on');

  const C = { teal: 0x004965, deep: 0x011c27, mist: 0xb5d3dc, lime: 0xe0f678 };
  const reduce = matchMedia('(prefers-reduced-motion:reduce)').matches;
  renderer.setPixelRatio(Math.min(devicePixelRatio, 2));
  renderer.outputEncoding = THREE.sRGBEncoding;
  renderer.toneMapping = THREE.ACESFilmicToneMapping;
  renderer.toneMappingExposure = 1.05;

  const scene = new THREE.Scene();
  scene.fog = new THREE.FogExp2(0x0b3a4a, 0.018);
  const camera = new THREE.PerspectiveCamera(45, 1, 0.1, 500);

  /* ---------- небо ---------- */
  const sky = new THREE.Mesh(
    new THREE.SphereGeometry(220, 48, 24),
    new THREE.ShaderMaterial({
      side: THREE.BackSide, depthWrite: false, fog: false,
      uniforms: { top: { value: new THREE.Color(0x00121b) }, mid: { value: new THREE.Color(C.teal) }, hor: { value: new THREE.Color(C.mist) }, lime: { value: new THREE.Color(C.lime) } },
      vertexShader: 'varying vec3 vP;void main(){vP=normalize(position);gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.);}',
      fragmentShader: 'uniform vec3 top,mid,hor,lime;varying vec3 vP;void main(){float h=vP.y;vec3 c=mix(hor,mid,smoothstep(-.02,.16,h));c=mix(c,top,smoothstep(.16,.6,h));float g=pow(max(0.,1.-length(vec2(vP.x*1.4,(h-.02)*3.))),6.);c+=lime*g*.55;gl_FragColor=vec4(c,1.);}'
    })
  );
  scene.add(sky);

  /* ---------- звёзды ---------- */
  let seed = 7; const rnd = () => (seed = (seed * 16807) % 2147483647) / 2147483647;
  {
    const n = 900, p = new Float32Array(n * 3);
    for (let i = 0; i < n; i++) {
      const th = rnd() * Math.PI * 2, ph = Math.acos(rnd() * 0.85 + 0.15), r = 200;
      p.set([r * Math.sin(ph) * Math.cos(th), r * Math.cos(ph), r * Math.sin(ph) * Math.sin(th)], i * 3);
    }
    const g = new THREE.BufferGeometry(); g.setAttribute('position', new THREE.BufferAttribute(p, 3));
    scene.add(new THREE.Points(g, new THREE.PointsMaterial({ color: C.mist, size: 0.6, sizeAttenuation: true, fog: false, transparent: true, opacity: 0.8 })));
  }

  /* ---------- текстуры ---------- */
  function radial(stops, size = 256) {
    const c = document.createElement('canvas'); c.width = c.height = size;
    const x = c.getContext('2d'), gr = x.createRadialGradient(size / 2, size / 2, 0, size / 2, size / 2, size / 2);
    stops.forEach(([o, col]) => gr.addColorStop(o, col)); x.fillStyle = gr; x.fillRect(0, 0, size, size);
    const t = new THREE.CanvasTexture(c); t.encoding = THREE.sRGBEncoding; return t;
  }
  const glowTex = radial([[0, 'rgba(240,255,190,1)'], [0.12, 'rgba(224,246,120,.85)'], [0.4, 'rgba(224,246,120,.22)'], [1, 'rgba(224,246,120,0)']]);
  const dotTex = radial([[0, 'rgba(255,255,255,1)'], [0.35, 'rgba(255,255,255,.6)'], [1, 'rgba(255,255,255,0)']], 64);
  const sprite = (tex, s, op = 1) => { const m = new THREE.Sprite(new THREE.SpriteMaterial({ map: tex, transparent: true, opacity: op, depthWrite: false, blending: THREE.AdditiveBlending, fog: false })); m.scale.set(s, s, 1); return m; };

  /* ---------- горы (низкополигональный рельеф) ---------- */
  const noise = (x, z) => Math.sin(x * 0.11 + 1.3) * Math.cos(z * 0.13) * 0.5 + Math.sin(x * 0.27 + z * 0.19) * 0.28 + Math.sin(x * 0.61 - z * 0.37) * 0.12;
  {
    const g = new THREE.PlaneGeometry(320, 120, 160, 60); g.rotateX(-Math.PI / 2);
    const pos = g.attributes.position;
    for (let i = 0; i < pos.count; i++) {
      const x = pos.getX(i), z = pos.getZ(i);
      const far = THREE.MathUtils.smoothstep(-z, -50, 55);          // выше вдали
      const valley = 1 - 0.75 * Math.exp(-(x * x) / 900) * (1 - far * 0.6); // долина по центру
      let h = (noise(x, z) + 0.7) * 7 * far * valley;
      h += Math.max(0, Math.sin(x * 0.045 + 0.6)) ** 2 * 9 * far;     // крупные пики
      pos.setY(i, Math.max(0, h));
    }
    g.computeVertexNormals();
    const m = new THREE.Mesh(g, new THREE.MeshStandardMaterial({ color: 0x2f6f82, roughness: 0.95, flatShading: true }));
    m.position.set(0, -0.05, -120);
    scene.add(m);
    // снежные шапки
    const g2 = g.clone(); const p2 = g2.attributes.position;
    for (let i = 0; i < p2.count; i++) if (p2.getY(i) < 9) p2.setY(i, -1);
    g2.computeVertexNormals();
    const snow = new THREE.Mesh(g2, new THREE.MeshStandardMaterial({ color: 0xdcebef, roughness: 0.8, flatShading: true }));
    snow.position.copy(m.position); snow.position.y += 0.15; scene.add(snow);
  }

  /* ---------- вода / земля ---------- */
  const ground = new THREE.Mesh(new THREE.PlaneGeometry(400, 200), new THREE.MeshStandardMaterial({ color: 0x03202b, roughness: 0.22, metalness: 0.75 }));
  ground.rotation.x = -Math.PI / 2; scene.add(ground);
  const refl = new THREE.Mesh(new THREE.PlaneGeometry(3.2, 26), new THREE.MeshBasicMaterial({ map: radial([[0, 'rgba(224,246,120,.9)'], [1, 'rgba(224,246,120,0)']]), transparent: true, depthWrite: false, blending: THREE.AdditiveBlending, opacity: 0.55 }));
  refl.rotation.x = -Math.PI / 2; refl.position.set(0, 0.02, -6); scene.add(refl);

  /* ---------- түндүк ---------- */
  const T = new THREE.Group(); scene.add(T);
  const R = 4;
  const metal = new THREE.MeshStandardMaterial({ color: 0x0a3747, metalness: 0.65, roughness: 0.32, emissive: 0x001820 });
  T.add(new THREE.Mesh(new THREE.TorusGeometry(R, 0.38, 32, 160), metal));
  T.add(new THREE.Mesh(new THREE.TorusGeometry(R - 0.42, 0.045, 12, 160), new THREE.MeshBasicMaterial({ color: C.lime })));
  T.add(new THREE.Mesh(new THREE.TorusGeometry(R + 0.5, 0.02, 8, 160), new THREE.MeshBasicMaterial({ color: C.mist, transparent: true, opacity: 0.5 })));
  const bar = (a, b, bulge) => {
    const mid = a.clone().add(b).multiplyScalar(0.5); mid.z += bulge;
    return new THREE.Mesh(new THREE.TubeGeometry(new THREE.QuadraticBezierCurve3(a, mid, b), 48, 0.13, 10, false), metal);
  };
  for (const o of [-1.7, 0, 1.7]) {
    const w = Math.sqrt((R - 0.2) ** 2 - o * o);
    T.add(bar(new THREE.Vector3(-w, o, 0), new THREE.Vector3(w, o, 0), 1.6));
    T.add(bar(new THREE.Vector3(o, -w, 0), new THREE.Vector3(o, w, 0), 1.6));
  }
  for (let i = 0; i < 24; i++) {
    const a = (i / 24) * Math.PI * 2, s = new THREE.Mesh(new THREE.SphereGeometry(0.12, 10, 8), metal);
    s.position.set(Math.cos(a) * (R + 0.38), Math.sin(a) * (R + 0.38), 0); T.add(s);
  }
  // свет за түндүком
  const core = sprite(glowTex, 7.5); core.position.set(0, -1.2, -3); T.add(core);
  const halo = sprite(glowTex, 26, 0.55); halo.position.set(0, -0.5, -6); T.add(halo);
  const pl = new THREE.PointLight(C.lime, 2.2, 40, 1.6); pl.position.set(0, 0, -2.5); T.add(pl);
  const front = new THREE.PointLight(C.mist, 0.9, 30); front.position.set(0, 2, 6); T.add(front);
  scene.add(new THREE.AmbientLight(0x6fa0b0, 0.45));
  const sun = new THREE.DirectionalLight(0xe8f6c0, 0.9); sun.position.set(0, 3, -40); scene.add(sun);
  const fill = new THREE.DirectionalLight(C.mist, 0.35); fill.position.set(-10, 10, 10); scene.add(fill);

  /* ---------- люди (силуэты) ---------- */
  function person(j, h) {
    const L = (pts, w) => `<polyline points="${pts.map(p => p.join(',')).join(' ')}" stroke-width="${w}"/>`;
    const [hd, nk, hp, e1, h1, e2, h2, k1, f1, k2, f2] = j;
    return L([nk, e1, h1], h * .06) + L([nk, e2, h2], h * .06) + L([hp, k1, f1], h * .075) + L([hp, k2, f2], h * .075) + L([nk, hp], h * .17) + `<circle cx="${hd[0]}" cy="${hd[1]}" r="${h * .068}" fill="#011820" stroke="none"/>`;
  }
  const helper = person([[742, 498], [728, 522], [698, 580], [764, 556], [790, 592], [712, 552], [722, 580], [684, 612], [670, 640], [728, 606], [722, 640]], 170);
  const climber = person([[849, 626], [838, 652], [842, 712], [815, 622], [796, 598], [862, 680], [856, 706], [814, 708], [798, 728], [846, 736], [852, 762]], 160);
  const parent = person([[1008, 611], [1008, 621], [1008, 655], [1014, 640], [1022, 659], [1002, 640], [998, 657], [1003, 677], [996, 700], [1015, 677], [1022, 700]], 95);
  const child = person([[1036, 653], [1036, 659], [1036, 680], [1030, 666], [1023, 660], [1041, 669], [1043, 678], [1033, 690], [1031, 700], [1040, 690], [1043, 700]], 50);
  const young = person([[1140, 612], [1140, 622], [1140, 656], [1150, 640], [1158, 646], [1134, 640], [1130, 656], [1136, 678], [1132, 700], [1146, 678], [1150, 700]], 95);
  const elder = person([[1168, 616], [1166, 626], [1162, 660], [1176, 642], [1182, 662], [1158, 642], [1150, 660], [1158, 680], [1154, 700], [1168, 680], [1172, 700]], 90);
  const rock = '<path d="M640 900L655 700Q662 652 690 646L760 640Q790 642 798 668L812 762Q824 840 834 900Z" fill="#011820" stroke="none"/><path d="M690 646L760 640Q790 642 798 668" stroke="#E0F678" stroke-width="3" fill="none" opacity=".7"/>';
  const P = new THREE.Group(); scene.add(P);
  function silhouette(inner, vb, w, x, z, groundY) {
    const [vx, vy, vw, vh] = vb;
    const svg = `<svg xmlns="http://www.w3.org/2000/svg" viewBox="${vb.join(' ')}" width="${vw * 4}" height="${vh * 4}"><g fill="none" stroke="#011820" stroke-linecap="round" stroke-linejoin="round">${inner}</g></svg>`;
    const img = new Image(); const tex = new THREE.Texture(img); tex.encoding = THREE.sRGBEncoding;
    img.onload = () => { tex.needsUpdate = true; };
    img.src = 'data:image/svg+xml;charset=utf-8,' + encodeURIComponent(svg);
    const h = w * vh / vw;
    const mat = new THREE.MeshBasicMaterial({ map: tex, transparent: true, depthWrite: false, fog: false });
    const m = new THREE.Mesh(new THREE.PlaneGeometry(w, h), mat);
    const yOff = (vy + vh - groundY) / vh * h; // сколько картинки уходит ниже земли
    m.position.set(x, h / 2 - yOff, z); P.add(m);
    const r = new THREE.Mesh(m.geometry, new THREE.MeshBasicMaterial({ map: tex, transparent: true, opacity: 0.22, depthWrite: false, fog: false }));
    r.scale.y = -1; r.position.set(x, -(h / 2 - yOff), z); P.add(r);
    return m;
  }
  const people = [
    silhouette(rock + helper + climber, [640, 480, 240, 300], 2.3, -1.6, -6.6, 762),
    silhouette(parent + child, [980, 600, 80, 104], 0.75, 1.5, -7.2, 700),
    silhouette(young + elder + '<line x1="1184" y1="660" x2="1188" y2="700" stroke-width="2.4"/>', [1118, 600, 80, 104], 0.75, 2.8, -8.2, 700)
  ];
  // огонёк в соединённых руках
  const spark = sprite(glowTex, 0.9); P.add(spark);
  {
    const p = people[0]; const w = 2.3, h = w * 300 / 240;
    spark.position.set(p.position.x - w / 2 + (793 - 640) / 240 * w, p.position.y + h / 2 - (594 - 480) / 300 * h, p.position.z + 0.01);
  }

  /* ---------- светлячки ---------- */
  const NF = 420, fp = new Float32Array(NF * 3), fs = new Float32Array(NF);
  for (let i = 0; i < NF; i++) { fp.set([(rnd() - 0.5) * 30, rnd() * 9, -4 - rnd() * 22], i * 3); fs[i] = 0.2 + rnd() * 0.8; }
  const fg = new THREE.BufferGeometry(); fg.setAttribute('position', new THREE.BufferAttribute(fp, 3));
  const flies = new THREE.Points(fg, new THREE.PointsMaterial({ map: dotTex, color: C.lime, size: 0.16, transparent: true, opacity: 0.85, depthWrite: false, blending: THREE.AdditiveBlending }));
  scene.add(flies);

  /* ---------- камера, мышь, прокрутка ---------- */
  let W = 1, H = 1, base = { x: 0, y: 2.1, z: 9 }, look = new THREE.Vector3(), tx = 0, ty = 0, mx = 0, my = 0;
  function resize() {
    W = hero.clientWidth; H = hero.clientHeight;
    renderer.setSize(W, H, false); camera.aspect = W / H;
    const wide = W / H > 1.15;
    camera.fov = wide ? 42 : 62;
    T.position.set(wide ? 5.4 : 0.3, wide ? 4.1 : 4.4, -16); T.scale.setScalar(wide ? 0.85 : 1); P.position.x = T.position.x - 0.3; refl.position.x = T.position.x;
    base = wide ? { x: 0.4, y: 2.1, z: 9 } : { x: 0.3, y: 3.2, z: 9 };
    look.set(wide ? 1.8 : 0.3, wide ? 3.2 : -1.6, -12);
    camera.updateProjectionMatrix();
    if (reduce) frame(0);
  }
  addEventListener('resize', resize);
  if (matchMedia('(pointer:fine)').matches) hero.addEventListener('pointermove', e => { tx = e.clientX / innerWidth - 0.5; ty = e.clientY / innerHeight - 0.5; });

  /* ---------- портал: прокрутка внутрь түндүка ---------- */
  const pw = document.getElementById('pw'), portal = document.getElementById('portal');
  const fadeEls = [...hero.querySelectorAll('.hero-in, .flow, .scroll-hint')];
  let pmode = false;
  if (!reduce && pw && portal) {
    pmode = true;
    document.documentElement.classList.add('pmode');
    const head = document.querySelector('#ways .head');
    if (head) { head.classList.add('in'); document.getElementById('portal-in').appendChild(head); }
    const fl = hero.querySelector('.flow');
    if (fl && innerWidth <= 860) { const w = document.querySelector('#ways .wrap'); w.insertBefore(fl.parentElement.removeChild(fl), w.firstChild); fl.style.marginBottom = '40px'; }
  }
  const ease = x => x < .5 ? 4 * x * x * x : 1 - Math.pow(-2 * x + 2, 3) / 2;
  const ss = (a, b, x) => { const t = Math.min(1, Math.max(0, (x - a) / (b - a))); return t * t * (3 - 2 * t); };
  const v1 = new THREE.Vector3(), v2 = new THREE.Vector3(), endPos = new THREE.Vector3(), endLook = new THREE.Vector3(), pos = new THREE.Vector3(), lk = new THREE.Vector3();
  function progress() { const r = pw.getBoundingClientRect(); return Math.min(1, Math.max(0, -r.top / Math.max(1, pw.offsetHeight - innerHeight))); }

  const clock = new THREE.Clock();
  function frame(t) {
    mx += (tx - mx) * 0.05; my += (ty - my) * 0.05;
    let e = 0;
    if (pmode) {
      const p = progress(); e = ease(p);
      endPos.set(T.position.x, T.position.y, T.position.z + 1.4);
      endLook.set(T.position.x, T.position.y, T.position.z - 10);
      pos.set(base.x + mx * 1.6 * (1 - e), base.y - my * 0.8 * (1 - e), base.z).lerp(endPos, e);
      lk.set(look.x + mx * 0.6, look.y - my * 0.3, look.z).lerp(endLook, ss(0, .6, p));
      camera.position.copy(pos); camera.lookAt(lk);
      const fo = 1 - ss(0, .28, p);
      fadeEls.forEach(el => { el.style.opacity = fo; el.style.transform = `translateY(${(-p * 120).toFixed(1)}px)`; el.style.pointerEvents = fo < .5 ? 'none' : ''; });
    } else {
      const sc = Math.min(1.2, scrollY / Math.max(1, H));
      camera.position.set(base.x + mx * 1.6, base.y - my * 0.8 + sc * 1.2, base.z - sc * 9);
      camera.lookAt(look.x + mx * 0.6, look.y - my * 0.3, look.z);
    }
    T.rotation.y = (Math.sin(t * 0.25) * 0.22 + mx * 0.3) * (1 - e);
    T.rotation.z = Math.sin(t * 0.17) * 0.03;
    const pulse = 1 + Math.sin(t * 1.6) * 0.06;
    core.scale.setScalar(7.5 * pulse); halo.material.opacity = 0.5 + Math.sin(t * 0.8) * 0.08;
    spark.scale.setScalar(0.7 + Math.sin(t * 2.4) * 0.25);
    const p = fg.attributes.position.array;
    for (let i = 0; i < NF; i++) { p[i * 3 + 1] += 0.006 * fs[i]; p[i * 3] += Math.sin(t * fs[i] + i) * 0.003; if (p[i * 3 + 1] > 10) p[i * 3 + 1] = 0; }
    fg.attributes.position.needsUpdate = true;
    renderer.render(scene, camera);
    if (pmode) {
      const p = progress();
      T.updateMatrixWorld(); camera.updateMatrixWorld();
      v1.copy(T.position).project(camera);
      v2.set(T.position.x + (R - 0.42) * T.scale.x, T.position.y, T.position.z).project(camera);
      const cx = (v1.x + 1) / 2 * W, cy = (1 - v1.y) / 2 * H;
      let r = Math.hypot((v2.x - v1.x) / 2 * W, (v2.y - v1.y) / 2 * H) * 0.9;
      if (v1.z > 1 || camera.position.z < T.position.z + 0.6) r = Math.hypot(W, H);
      const k = ss(.12, .55, p);
      r = p > .97 ? Math.hypot(W, H) : r * k;
      portal.style.clipPath = `circle(${r.toFixed(1)}px at ${cx.toFixed(1)}px ${cy.toFixed(1)}px)`;
      portal.style.visibility = r < 1 ? 'hidden' : 'visible';
    }
  }
  let on = true;
  new IntersectionObserver(es => { on = es[0].isIntersecting; }).observe(pw || hero);
  function loop() { requestAnimationFrame(loop); if (on) frame(clock.getElapsedTime()); }
  resize();
  if (reduce) { setTimeout(() => frame(0), 300); } else loop();
})();
