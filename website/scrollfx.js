// Эффекты при прокрутке для лендинга «Беш Ташта». Без библиотек.
(function () {
  if (matchMedia('(prefers-reduced-motion:reduce)').matches) return;
  const root = document.documentElement;
  root.classList.add('fx');
  const $ = id => document.getElementById(id);
  const clamp = x => Math.min(1, Math.max(0, x));
  const ss = (a, b, x) => { const t = clamp((x - a) / (b - a)); return t * t * (3 - 2 * t); };
  const ky = () => root.lang === 'ky';
  const fmt = n => Math.round(n).toString().replace(/\B(?=(\d{3})+(?!\d))/g, ' ');
  // прогресс «закреплённого» блока: 0 когда верх у верха экрана, 1 когда низ у низа экрана
  const pinP = el => { const r = el.getBoundingClientRect(); return clamp(-r.top / Math.max(1, r.height - innerHeight)); };
  // прогресс прохода элемента через экран
  const passP = el => { const r = el.getBoundingClientRect(); return clamp((innerHeight - r.top) / (r.height + innerHeight)); };

  /* ---------- 1. карусель «Как помочь» ---------- */
  const hs = $('hs'), track = $('ways-grid');
  function sizeHs() {
    const over = Math.max(0, track.scrollWidth - innerWidth);
    hs.style.height = `calc(100svh + ${over * 1.15}px)`;
    hs._over = over;
  }
  function doHs() {
    const p = pinP(hs), x = -p * (hs._over || 0);
    track.style.transform = `translate3d(${x.toFixed(1)}px,0,0)`;
    const cards = track.children, mid = innerWidth / 2;
    for (const c of cards) {
      const r = c.getBoundingClientRect(), d = (r.left + r.width / 2 - mid) / innerWidth;
      c.style.transform = `rotateY(${(-d * 28).toFixed(2)}deg) translateZ(${(-Math.abs(d) * 160).toFixed(1)}px)`;
      c.style.opacity = (1 - Math.min(.6, Math.abs(d) * .7)).toFixed(3);
      c.style.borderColor = Math.abs(d) < .18 ? 'rgba(224,246,120,.5)' : '';
    }
    const n = Math.min(cards.length, 1 + Math.floor(p * cards.length * .999));
    $('hsn').textContent = `0${n} / 0${cards.length}`;
    $('hsbar').style.transform = `scaleX(${p})`;
  }

  /* ---------- 2. статусы: счётчик и медали ---------- */
  const stpin = $('stpin'), ST = { d: [0, 50000, 200000, 1000000], v: [0, 10, 50, 200] };
  function doStatus() {
    const pin = stpin.firstElementChild;
    const fits = pin.scrollHeight <= innerHeight;
    stpin.style.height = fits ? '280svh' : '';
    const p = fits ? pinP(stpin) : clamp(passP(stpin) * 1.6 - .35);
    const vol = $('t-v').getAttribute('aria-selected') === 'true', th = ST[vol ? 'v' : 'd'];
    const max = th[3] * 1.05, val = Math.pow(ss(.05, .9, p), 2.2) * max;
    $('cnt').textContent = fmt(Math.min(val, th[3]));
    $('cntu').textContent = vol ? (ky() ? 'долбоор' : 'проектов') : 'сом';
    $('mbar').style.transform = `scaleX(${Math.min(1, val / th[3])})`;
    [...$('ladder').children].forEach((lv, i) => lv.classList.toggle('act', i === 0 ? p > .02 : val > th[i]));
  }

  /* ---------- 3. лепёшки: монеты падают в нан ---------- */
  const nanpin = $('nanpin'), coins = $('coins'), NC = 12;
  coins.innerHTML = Array.from({ length: NC }, () => '<div class="coin">100</div>').join('');
  const bread = document.querySelector('.bread svg');
  function doNan() {
    const pin = nanpin.firstElementChild;
    const fits = pin.scrollHeight <= innerHeight;
    nanpin.style.height = fits ? '240svh' : '';
    const p = fits ? pinP(nanpin) : clamp(passP(nanpin) * 1.5 - .25);
    let landed = 0;
    [...coins.children].forEach((c, i) => {
      const a = .04 + i * .07, q = clamp((p - a) / .12);
      const sx = ((i * 37) % 9 - 4) * 28, y = (1 - q * q) * -innerHeight * .6;
      c.style.opacity = q > 0 && q < 1 ? 1 : 0;
      c.style.transform = `translate(${(sx * (1 - q)).toFixed(1)}px,${y.toFixed(1)}px) rotate(${(q * 540).toFixed(0)}deg) scale(${(1 - q * .55).toFixed(3)})`;
      if (q >= 1) landed++;
    });
    window.__nanP = p;
    $('nanN').textContent = landed;
    bread.style.animation = 'none';
    bread.style.transform = `rotate(${(p * 420).toFixed(1)}deg) scale(${(1 + Math.sin(landed * 1.7) * .012 + landed * .004).toFixed(3)})`;
  }

  /* ---------- 4. аукцион и телефон в 3D ---------- */
  const auc = document.querySelector('.auc'), lot = document.querySelector('.lot'), stage = $('stage');
  function do3d() {
    const pa = ss(0, .5, passP(auc));
    auc.style.transform = `perspective(1400px) rotateX(${((1 - pa) * 18).toFixed(2)}deg) scale(${(.88 + pa * .12).toFixed(3)})`;
    auc.style.opacity = (.3 + pa * .7).toFixed(3);
    lot.style.transform = `rotateY(${((1 - pa) * -40).toFixed(2)}deg) rotate(${(2 * pa).toFixed(2)}deg)`;
    const pp = ss(.05, .55, passP(stage));
    stage.style.transform = `translateY(${((1 - pp) * 160).toFixed(1)}px) rotateX(${((1 - pp) * 42).toFixed(2)}deg) rotateZ(${((1 - pp) * -12).toFixed(2)}deg)`;
    stage.style.opacity = (.2 + pp * .8).toFixed(3);
  }

  /* ---------- 5. фраза загорается по словам ---------- */
  const stmt = $('stmt');
  function splitStmt() {
    if (stmt.querySelector('.sw')) return;
    const words = stmt.textContent.trim().split(/\s+/);
    stmt.innerHTML = words.map(w => `<span class="sw${/сом|текшерилет|проверен|отчёт|отчёте|көрүнөт|всем/i.test(w) ? ' h' : ''}">${w.replace(/[&<>]/g, '')}</span>`).join(' ');
  }
  new MutationObserver(splitStmt).observe(stmt, { childList: true });
  splitStmt();
  function doStmt() {
    const r = stmt.getBoundingClientRect();
    const p = clamp((innerHeight * .85 - r.top) / (innerHeight * .55));
    const ws = stmt.querySelectorAll('.sw'), n = p * ws.length;
    ws.forEach((w, i) => { w.classList.toggle('on', i < n); w.classList.toggle('hl', i < n && w.classList.contains('h')); });
  }

  /* ---------- полоса прогресса ---------- */
  const prog = $('prog');
  function doProg() { prog.style.transform = `scaleX(${clamp(scrollY / Math.max(1, document.documentElement.scrollHeight - innerHeight))})`; }

  /* ---------- цикл ---------- */
  let req = false;
  function tick() { req = false; doHs(); doStatus(); doNan(); do3d(); doStmt(); doProg(); }
  const ask = () => { if (!req) { req = true; requestAnimationFrame(tick); } };
  addEventListener('scroll', ask, { passive: true });
  addEventListener('resize', () => { sizeHs(); ask(); });
  for (const b of document.querySelectorAll('[role=tab],#l-ky,#l-ru')) b.addEventListener('click', () => setTimeout(() => { sizeHs(); tick(); }, 0));
  new ResizeObserver(() => { sizeHs(); ask(); }).observe(track);
  sizeHs(); tick();
})();
