/* Настоящий 3D-нан: круглая лепёшка с бортиком и узором-«чекичем» в середине.
   При прокрутке в неё падают 3D-монеты «100» и складываются стопкой.
   Прогресс берётся из scrollfx.js (window.__nanP). */
(function () {
  if (!window.THREE) return;
  const box = document.querySelector('.bread');
  if (!box) return;
  const canvas = document.createElement('canvas');
  canvas.className = 'nan3d';
  canvas.setAttribute('aria-hidden', 'true');
  let renderer;
  try {
    renderer = new THREE.WebGLRenderer({ canvas, antialias: true, alpha: true });
  } catch (e) { return; }
  if (!renderer.getContext()) return;
  box.appendChild(canvas);
  document.documentElement.classList.add('nan3d-on');
  renderer.setPixelRatio(Math.min(devicePixelRatio, 2));
  renderer.outputEncoding = THREE.sRGBEncoding;
  renderer.toneMapping = THREE.ACESFilmicToneMapping;
  renderer.shadowMap.enabled = true;
  renderer.shadowMap.type = THREE.PCFSoftShadowMap;

  const calm = matchMedia('(prefers-reduced-motion: reduce)').matches;
  const scene = new THREE.Scene();
  const camera = new THREE.PerspectiveCamera(32, 1, .1, 100);
  camera.position.set(0, 7.6, 11.8);
  camera.lookAt(0, .6, 0);

  /* свет: тёплый ключевой, лаймовый контровой, бирюзовый снизу */
  scene.add(new THREE.HemisphereLight(0xFFF3DC, 0x0A3A4C, .65));
  const key = new THREE.DirectionalLight(0xFFE2B0, 1.25);
  key.position.set(-4, 7, 5); key.castShadow = true;
  key.shadow.mapSize.set(1024, 1024);
  Object.assign(key.shadow.camera, { left: -4, right: 4, top: 4, bottom: -4, near: 1, far: 20 });
  key.shadow.bias = -0.002;
  scene.add(key);
  const rim = new THREE.PointLight(0xE0F678, 1.4, 14); rim.position.set(3.5, 2.2, -3); scene.add(rim);
  const under = new THREE.PointLight(0x5FA8BF, .8, 10); under.position.set(-3, -1.5, 2); scene.add(under);

  /* текстура корочки: шум + подрумяненные пятна */
  function crustTex() {
    const c = document.createElement('canvas'); c.width = 512; c.height = 256;
    const x = c.getContext('2d');
    const g = x.createLinearGradient(0, 0, 0, 256);
    g.addColorStop(0, '#D99A52'); g.addColorStop(.35, '#BF7531'); g.addColorStop(.6, '#A0561F'); g.addColorStop(1, '#7A3C14');
    x.fillStyle = g; x.fillRect(0, 0, 512, 256);
    for (let i = 0; i < 2600; i++) {
      x.fillStyle = `rgba(${Math.random() < .5 ? '255,226,170' : '110,52,14'},${Math.random() * .12})`;
      const r = Math.random() * 6 + 1;
      x.beginPath(); x.arc(Math.random() * 512, Math.random() * 256, r, 0, 7); x.fill();
    }
    const t = new THREE.CanvasTexture(c); t.wrapS = THREE.RepeatWrapping; t.encoding = THREE.sRGBEncoding; return t;
  }

  /* профиль лепёшки (радиус, высота) — от центра к краю */
  const prof = [
    [0, .30], [.4, .30], [.9, .28], [1.15, .27], [1.3, .30], [1.45, .42], [1.65, .58], [1.9, .66],
    [2.15, .64], [2.35, .55], [2.48, .40], [2.52, .25], [2.48, .10], [2.3, .02], [0, 0]
  ].map(([r, y]) => new THREE.Vector2(r, y));
  const bread = new THREE.Group();
  const bm = new THREE.MeshStandardMaterial({ map: crustTex(), roughness: .82, metalness: 0 });
  const lathe = new THREE.Mesh(new THREE.LatheGeometry(prof, 96), bm);
  lathe.castShadow = lathe.receiveShadow = true;
  bread.add(lathe);

  /* узор в середине: кольца наколов */
  const dotG = new THREE.SphereGeometry(.045, 10, 8);
  const dotM = new THREE.MeshStandardMaterial({ color: 0x7A3E12, roughness: .9 });
  const rings = [[0, 1], [.32, 8], [.62, 14], [.95, 20]];
  let count = rings.reduce((s, r) => s + r[1], 0);
  const dots = new THREE.InstancedMesh(dotG, dotM, count);
  const o = new THREE.Object3D(); let k = 0;
  rings.forEach(([r, n]) => {
    for (let i = 0; i < n; i++) {
      const a = i / n * Math.PI * 2 + r;
      o.position.set(Math.cos(a) * r, .29, Math.sin(a) * r); o.scale.set(1, .45, 1); o.updateMatrix();
      dots.setMatrixAt(k++, o.matrix);
    }
  });
  bread.add(dots);
  /* насечки-лучи на бортике */
  const cutM = new THREE.MeshStandardMaterial({ color: 0x9A5219, roughness: .9 });
  for (let i = 0; i < 24; i++) {
    const a = i / 24 * Math.PI * 2;
    const cut = new THREE.Mesh(new THREE.BoxGeometry(.32, .02, .04), cutM);
    cut.position.set(Math.cos(a) * 1.92, .66, Math.sin(a) * 1.92);
    cut.rotation.y = -a;
    bread.add(cut);
  }
  scene.add(bread);

  /* тень на «столе» */
  const floor = new THREE.Mesh(new THREE.PlaneGeometry(12, 12), new THREE.ShadowMaterial({ opacity: .35 }));
  floor.rotation.x = -Math.PI / 2; floor.position.y = -.01; floor.receiveShadow = true; scene.add(floor);

  /* монета «100» */
  function faceTex() {
    const c = document.createElement('canvas'); c.width = c.height = 256;
    const x = c.getContext('2d');
    const g = x.createRadialGradient(100, 90, 10, 128, 128, 128);
    g.addColorStop(0, '#F4FBC8'); g.addColorStop(.55, '#E0F678'); g.addColorStop(1, '#9DB83A');
    x.fillStyle = g; x.beginPath(); x.arc(128, 128, 128, 0, 7); x.fill();
    x.strokeStyle = 'rgba(33,54,10,.45)'; x.lineWidth = 8; x.beginPath(); x.arc(128, 128, 104, 0, 7); x.stroke();
    x.fillStyle = '#21360A'; x.font = '800 92px Manrope, system-ui, sans-serif';
    x.textAlign = 'center'; x.textBaseline = 'middle'; x.fillText('100', 128, 136);
    const t = new THREE.CanvasTexture(c); t.encoding = THREE.sRGBEncoding; return t;
  }
  const ft = faceTex();
  const edgeM = new THREE.MeshStandardMaterial({ color: 0xB9D34A, metalness: .5, roughness: .35, emissive: 0x4A5A10, emissiveIntensity: .6 });
  const faceM = new THREE.MeshStandardMaterial({ map: ft, metalness: .35, roughness: .35, emissive: 0x2A3A00, emissiveIntensity: .25 });
  const coinG = new THREE.CylinderGeometry(.42, .42, .09, 48);
  const NC = 12, coins = [];
  for (let i = 0; i < NC; i++) {
    const m = new THREE.Mesh(coinG, [edgeM, faceM, faceM]);
    m.castShadow = true; m.visible = false;
    /* куда ляжет: стопки в середине нана */
    const st = i % 3, lvl = Math.floor(i / 3);
    const sa = st * 2.1 + .4;
    m.userData = {
      a: .04 + i * .07,
      land: new THREE.Vector3(Math.cos(sa) * .5 * (st ? 1 : 0), .35 + lvl * .095, Math.sin(sa) * .5 * (st ? 1 : 0)),
      from: new THREE.Vector3(((i * 37) % 9 - 4) * .5, 7 + (i % 3), -1 - (i % 4) * .4),
      spin: 1 + (i % 4)
    };
    scene.add(m); coins.push(m);
  }
  const ease = t => 1 - Math.pow(1 - t, 3);
  const cl = v => Math.max(0, Math.min(1, v));

  let W = 0, H = 0;
  function resize() {
    const r = canvas.getBoundingClientRect();
    W = Math.max(1, r.width); H = Math.max(1, r.height);
    renderer.setSize(W, H, false); camera.aspect = W / H; camera.updateProjectionMatrix();
  }

  let shown = false, t0 = performance.now();
  new IntersectionObserver(es => { shown = es[0].isIntersecting; }, { rootMargin: '200px' }).observe(box);

  function draw(now) {
    const p = calm || window.__nanP == null ? 1 : window.__nanP;
    const t = (now - t0) / 1000;
    bread.rotation.y = p * 4.2 + (calm ? 0 : t * .08);
    let landed = 0;
    coins.forEach(c => {
      const u = c.userData, q = cl((p - u.a) / .12);
      c.visible = q > 0;
      if (!c.visible) return;
      const e = q < 1 ? q * q : 1;
      c.position.lerpVectors(u.from, u.land, e);
      /* лёгкий отскок при приземлении */
      if (q > .85 && q < 1) c.position.y += Math.sin((q - .85) / .15 * Math.PI) * .12;
      c.rotation.set((1 - ease(q)) * u.spin * 6, (1 - q) * 3, (1 - ease(q)) * u.spin * 2.5);
      if (q >= 1) landed++;
    });
    /* нан чуть «подпрыгивает» от каждой монеты */
    bread.scale.setScalar(1 + landed * .004);
    rim.intensity = 1.2 + landed * .08;
    renderer.render(scene, camera);
  }
  function loop(now) {
    if (shown) draw(now);
    if (!calm) requestAnimationFrame(loop);
  }
  addEventListener('resize', () => { resize(); draw(performance.now()); });
  resize();
  if (calm) { draw(performance.now()); new ResizeObserver(() => { resize(); draw(performance.now()); }).observe(box); }
  else requestAnimationFrame(loop);
})();
