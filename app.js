const STORAGE_KEY = 'lobera_inspeccion_v1';
let state = { piloto: '', centro: '', cantModulos: 2, cant100: 0, cant200: 0, modulos: [], dimension: '30x30', caraActual: 'cara1', jaulaActual: '101', hallazgos: [] };
let draft = { editIndex: null, modulo: 100, x: 0, y: 0, relinga: '', tipo: 'rotura', subtipo: 'Tacho', foto: null };
const CARAS = [
  { id: 'cara1', corta: 'Cara 1', full: 'Cara 1 (Pasillo / Norte)' },
  { id: 'cara2', corta: 'Cara 2', full: 'Cara 2 (Este)' },
  { id: 'cara3', corta: 'Cara 3', full: 'Cara 3 (Canal / Sur)' },
  { id: 'cara4', corta: 'Cara 4', full: 'Cara 4 (Oeste)' },
  { id: 'fondo', corta: 'Fondo', full: 'Fondo de Red' }
];

if ('serviceWorker' in navigator) {
  window.addEventListener('load', async () => {
    const pill = document.getElementById('offlineStatus');
    try {
      await navigator.serviceWorker.register('./sw.js');
      await navigator.serviceWorker.ready;
      pill.textContent = '✅ Listo sin internet';
      pill.classList.add('ok');
    } catch (_) { pill.textContent = '⚠️ Solo online'; }
  });
}

function guardarEstadoLocal() { try { localStorage.setItem(STORAGE_KEY, JSON.stringify(state)); } catch (_) {} }

function revisarInspeccionGuardada() {
  try {
    const saved = JSON.parse(localStorage.getItem(STORAGE_KEY) || 'null');
    if (saved && saved.centro && saved.modulos && saved.modulos.length > 0) {
      document.getElementById('resumeBanner').classList.remove('hidden');
      document.getElementById('resumeTexto').textContent = `Inspección guardada: ${saved.centro} (${(saved.hallazgos || []).length} eventos)`;
    }
  } catch (_) {}
}

function continuarInspeccionGuardada() {
  try {
    const saved = JSON.parse(localStorage.getItem(STORAGE_KEY) || 'null');
    if (!saved) return;
    state = saved;
    document.getElementById('pilotoSelect').value = state.piloto || '';
    document.getElementById('centro').value = state.centro || '';
    document.getElementById('cantModulos').value = String(state.cantModulos || 2);
    onCambioCantModulos();
    document.getElementById('cantJaulas100').value = state.cant100 || '';
    document.getElementById('cantJaulas200').value = state.cant200 || '';
    document.getElementById('dimension').value = state.dimension || '30x30';
    document.getElementById('pantallaPiloto').classList.add('hidden');
    document.getElementById('pantallaDatos').classList.add('hidden');
    document.getElementById('pantallaPlano').classList.remove('hidden');
    document.getElementById('hdrTitulo').textContent = `${state.centro} • ${state.cantModulos} ${state.cantModulos === 1 ? 'Módulo' : 'Módulos'}`;
    document.getElementById('hdrSub').textContent = `Piloto: ${state.piloto}`;
    if (!es30()) {
      const sel = document.getElementById('jaulaSelect'); sel.innerHTML = '';
      state.modulos.forEach(m => m.todas.forEach(n => { sel.innerHTML += `<option value="${n}">Módulo ${m.codigo} - Jaula ${n}</option>`; }));
    }
    renderUI();
  } catch (_) {}
}

function limpiarInspeccionGuardada() {
  if (!confirm('¿Borrar la inspección guardada y empezar una nueva?')) return;
  localStorage.removeItem(STORAGE_KEY); state.hallazgos = [];
  document.getElementById('resumeBanner').classList.add('hidden');
}

function es30() { return state.dimension === '30x30'; }
function ladoMetros() { return state.dimension === '30x30' ? 30 : (state.dimension === '20x20' ? 20 : 40); }
function esPC() { return window.innerWidth >= 960; }

function irADatosCentro() {
  const p = document.getElementById('pilotoSelect').value;
  if (!p) { alert('Por favor selecciona un Piloto antes de continuar.'); return; }
  state.piloto = p; guardarEstadoLocal();
  document.getElementById('hdrPilotoDatos').textContent = `Piloto: ${p}`;
  document.getElementById('pantallaPiloto').classList.add('hidden');
  document.getElementById('pantallaDatos').classList.remove('hidden');
}

function volverAPiloto() {
  document.getElementById('pantallaDatos').classList.add('hidden');
  document.getElementById('pantallaPiloto').classList.remove('hidden');
}

function onCambioCantModulos() {
  const cantMod = parseInt(document.getElementById('cantModulos').value, 10);
  document.getElementById('wrapJaulas200').classList.toggle('hidden', cantMod === 1);
  document.getElementById('lblJaulas100').textContent = cantMod === 1 ? 'Números de Jaulas' : 'Números de Jaulas - Módulo 100';
}

function crearModuloObj(codigo, cantidad) {
  const imp = [], par = [], todas = [];
  for (let i = 1; i <= cantidad; i++) {
    const n = codigo + i; todas.push(n);
    if (n % 2 !== 0) imp.push(n); else par.push(n);
  }
  imp.sort((a, b) => a - b); par.sort((a, b) => a - b);
  return { codigo, inicio: codigo + 1, cantidad, impares: imp, pares: par, todas, secs: Math.max(1, Math.max(imp.length, par.length)) };
}

function irAlPlano() {
  const c = document.getElementById('centro').value.trim();
  const cantMod = parseInt(document.getElementById('cantModulos').value, 10);
  const c100Raw = parseInt(document.getElementById('cantJaulas100').value, 10);
  const c200Raw = parseInt(document.getElementById('cantJaulas200').value, 10);
  const d = document.getElementById('dimension').value;
  if (!c) { alert('Ingresa el nombre del Centro de Cultivo.'); return; }
  if (!c100Raw || c100Raw < 1) { alert('Ingresa el número de jaulas del Módulo 100.'); return; }
  if (cantMod === 2 && (!c200Raw || c200Raw < 1)) { alert('Ingresa el número de jaulas del Módulo 200.'); return; }

  const c100 = Math.min(30, c100Raw), c200 = cantMod === 2 ? Math.min(30, c200Raw) : 0;
  const mods = cantMod === 1 ? [crearModuloObj(100, c100)] : [crearModuloObj(100, c100), crearModuloObj(200, c200)];
  if ((state.dimension !== d || state.cantModulos !== cantMod || state.cant100 !== c100 || state.cant200 !== c200) && state.hallazgos.length > 0) {
    if (!confirm('Al cambiar módulos, jaulas o dimensión se limpiarán los puntos actuales. ¿Continuar?')) return;
    state.hallazgos = [];
  }
  state.centro = c; state.cantModulos = cantMod; state.cant100 = c100; state.cant200 = c200;
  state.modulos = mods; state.dimension = d; state.caraActual = 'cara1'; state.jaulaActual = String(mods[0].inicio);
  guardarEstadoLocal();

  document.getElementById('pantallaDatos').classList.add('hidden');
  document.getElementById('pantallaPlano').classList.remove('hidden');
  document.getElementById('hdrTitulo').textContent = `${c} • ${cantMod} ${cantMod === 1 ? 'Módulo' : 'Módulos'}`;
  document.getElementById('hdrSub').textContent = `Piloto: ${state.piloto}`;
  if (!es30()) {
    const sel = document.getElementById('jaulaSelect'); sel.innerHTML = '';
    mods.forEach(m => m.todas.forEach(n => { sel.innerHTML += `<option value="${n}">Módulo ${m.codigo} - Jaula ${n}</option>`; }));
  }
  renderUI();
}

function volverADatos() {
  document.getElementById('pantallaPlano').classList.add('hidden');
  document.getElementById('pantallaDatos').classList.remove('hidden');
}

function htmlListaEventosModulo(modCodigo) {
  const lista = state.hallazgos.filter(h => h.modulo === modCodigo);
  const body = lista.length === 0
    ? `<div class="eventos-vacio">Sin eventos registrados en Módulo ${modCodigo}. Toca el plano para agregar.</div>`
    : lista.map(h => {
        const idx = state.hallazgos.indexOf(h), col = h.tipo === 'rotura' ? '#D94F3D' : '#D97706';
        return `<div class="item-card" onclick="editarHallazgo(${idx})">
          <div class="num-circle" style="background:${col};">${h.numero}</div>
          <div style="flex:1; min-width:0;">
            <div style="font-weight:700; font-size:14.5px; color:#0B2545;">${h.subtipo}</div>
            <div style="font-size:12.5px; color:#475569;">${h.relinga}</div>
            ${h.obs ? `<div style="font-size:12.5px; margin-top:2px;">Obs: ${h.obs}</div>` : ''}
            ${h.foto ? `<div style="font-size:11.5px; color:#1D5B79; font-weight:700; margin-top:2px;">📷 Foto adjunta (clic para editar)</div>` : `<div class="edit-hint">Toca aquí para agregar foto o nota</div>`}
          </div>
          ${h.foto ? `<img src="${h.foto}" class="thumb" />` : ''}
          <button class="btn-del" onclick="event.stopPropagation(); eliminarHallazgo(${idx})">🗑️</button>
        </div>`;
      }).join('');
  return `<div class="eventos-modulo"><div class="eventos-titulo"><span>Eventos Módulo ${modCodigo}</span><span>${lista.length} reg.</span></div>${body}</div>`;
}

function renderUI() {
  const cont30 = document.getElementById('modulosContainer30'), otrosWrap = document.getElementById('otrosPlanosWrap'), aviso = document.getElementById('avisoTexto');
  if (es30()) {
    otrosWrap.classList.add('hidden'); cont30.classList.remove('hidden');
    cont30.className = state.cantModulos === 2 ? 'modulos-grid-2' : '';
    aviso.textContent = state.cantModulos === 2 ? 'Planos y listados separados por Módulo (impares arriba, pares abajo). Toca un punto para registrar.' : 'Plano Módulo 100 (impares arriba, pares abajo). Toca un punto para registrar.';
    const splitClass = state.cantModulos === 1 ? 'modulo-split' : '';
    cont30.innerHTML = state.modulos.map(m => {
      const cantPts = state.hallazgos.filter(h => h.modulo === m.codigo).length;
      let topB = '', botB = '';
      for (let i = 0; i < m.secs; i++) {
        topB += m.impares[i] !== undefined ? `<div class="jaula-box">${m.impares[i]}</div>` : `<div class="jaula-box vacia">-</div>`;
        botB += m.pares[i] !== undefined ? `<div class="jaula-box">${m.pares[i]}</div>` : `<div class="jaula-box vacia">-</div>`;
      }
      return `<div class="modulo-card"><div class="modulo-hdr"><span class="modulo-badge">MÓDULO ${m.codigo}</span><span class="modulo-sub">Jaulas ${m.inicio} al ${m.codigo + m.cantidad}${cantPts > 0 ? ` • ${cantPts} obs.` : ''}</span></div>
        <div class="${splitClass}"><div class="plano-outer"><div class="labels-col"><div class="labels-pad"></div><div class="labels-mid"><div class="lbl-pared"><div class="badge-pared">PARED<br>(LATERAL)</div></div><div class="lbl-fondo"><div class="badge-fondo">FONDO<br>LOBERO</div></div><div class="lbl-pared"><div class="badge-pared">PARED<br>(LATERAL)</div></div></div><div class="labels-pad"></div></div>
        <div class="plano-scroll"><div id="inner_${m.codigo}"><div class="jaulas-row" style="grid-template-columns:repeat(${m.secs},1fr);">${topB}</div><canvas id="canvas_${m.codigo}" class="plano-canvas"></canvas><div class="jaulas-row" style="grid-template-columns:repeat(${m.secs},1fr);">${botB}</div></div></div></div>${htmlListaEventosModulo(m.codigo)}</div></div>`;
    }).join('');
    state.modulos.forEach(m => {
      const cv = document.getElementById(`canvas_${m.codigo}`);
      dibujarCanvas30(m, cv);
      cv.onclick = e => { const r = cv.getBoundingClientRect(); abrirModal(m.codigo, Math.max(0.01, Math.min(0.99, (e.clientX - r.left) / r.width)), Math.max(0.01, Math.min(0.99, (e.clientY - r.top) / r.height))); };
    });
  } else {
    cont30.classList.add('hidden'); otrosWrap.classList.remove('hidden');
    aviso.textContent = `Jaula ${state.jaulaActual} • Toca sobre la red para agregar rotura o resto.`;
    renderOtrosPlanos();
    document.getElementById('listasOtrosModulos').innerHTML = state.modulos.map(m => `<div class="card" style="padding:12px;">${htmlListaEventosModulo(m.codigo)}</div>`).join('');
  }
}

function dibujarCanvas30(mod, cv) {
  const scrollW = cv.closest('.plano-scroll').clientWidth || 280;
  const w = Math.max(scrollW, mod.secs * (esPC() ? 60 : 50));
  const h = esPC() ? Math.min(340, Math.max(210, Math.round(scrollW * 0.56))) : Math.max(195, Math.round(scrollW * 0.66));
  document.getElementById(`inner_${mod.codigo}`).style.width = w + 'px';
  const dpr = window.devicePixelRatio || 1;
  cv.width = w * dpr; cv.height = h * dpr; cv.style.width = w + 'px'; cv.style.height = h + 'px';
  const c = cv.getContext('2d'); c.setTransform(dpr, 0, 0, dpr, 0, 0);
  const totalCols = mod.secs * 5, yTop = h * (4 / 18), yBot = h * (14 / 18);
  c.fillStyle = '#DDF3EC'; c.fillRect(0, 0, w, yTop); c.fillStyle = '#FDE8A6'; c.fillRect(0, yTop, w, yBot - yTop); c.fillStyle = '#DDF3EC'; c.fillRect(0, yBot, w, h - yBot);
  c.strokeStyle = '#4B5563'; c.lineWidth = 0.7;
  for (let i = 1; i < totalCols; i++) if (i % 5 !== 0) { const x = w * (i / totalCols); c.beginPath(); c.moveTo(x, 0); c.lineTo(x, h); c.stroke(); }
  for (let r = 1; r < 18; r++) if (r !== 4 && r !== 14) { const y = h * (r / 18); c.beginPath(); c.moveTo(0, y); c.lineTo(w, y); c.stroke(); }
  c.strokeStyle = '#0B2545'; c.lineWidth = 2;
  for (let s = 0; s <= mod.secs; s++) { const x = w * (s / mod.secs); c.beginPath(); c.moveTo(x, 0); c.lineTo(x, h); c.stroke(); }
  [0, yTop, yBot, h].forEach(y => { c.beginPath(); c.moveTo(0, y); c.lineTo(w, y); c.stroke(); });
  const bw = Math.max(4, Math.min(6, w * 0.014));
  c.fillStyle = '#FACC15'; c.fillRect(w * 0.5 - bw / 2, 0, bw, h); c.strokeStyle = '#854D0E'; c.lineWidth = 1; c.strokeRect(w * 0.5 - bw / 2, 0, bw, h);
  dibujarMarcadoresCanvas(c, w, h, state.hallazgos.filter(x => x.modulo === mod.codigo));
}

function renderOtrosPlanos() {
  document.getElementById('tabsCaras').innerHTML = CARAS.map(c => {
    const cnt = state.hallazgos.filter(h => h.cara === c.id && h.jaula === state.jaulaActual).length;
    return `<button class="tab ${state.caraActual === c.id ? 'active' : ''}" onclick="state.caraActual='${c.id}'; renderOtrosPlanos();">${cnt > 0 ? `${c.corta} (${cnt})` : c.corta}</button>`;
  }).join('');
  const cv = document.getElementById('planoCanvasOtros'), w = cv.parentElement.clientWidth - 24 || 300;
  const h = esPC() ? Math.min(390, state.caraActual === 'fondo' ? Math.round(w * 0.72) : Math.round(w * 0.58)) : (state.caraActual === 'fondo' ? Math.round(w * 0.8) : Math.round(w * 0.68));
  const dpr = window.devicePixelRatio || 1; cv.width = w * dpr; cv.height = h * dpr; cv.style.height = h + 'px';
  const c = cv.getContext('2d'); c.setTransform(dpr, 0, 0, dpr, 0, 0); c.fillStyle = '#fff'; c.fillRect(0, 0, w, h);
  c.strokeStyle = '#E3ECF5'; c.lineWidth = 1;
  for (let i = 1; i < 16; i++) { const x = w * (i / 16); c.beginPath(); c.moveTo(x, h*0.08); c.lineTo(x, h*0.92); c.stroke(); }
  for (let j = 1; j < 12; j++) { const y = h * (j / 12); c.beginPath(); c.moveTo(w*0.06, y); c.lineTo(w*0.94, y); c.stroke(); }
  if (state.caraActual === 'fondo') {
    c.strokeStyle = '#0B2545'; c.lineWidth = 3; c.strokeRect(w*0.08, h*0.08, w*0.84, h*0.84);
    [0.29, 0.5, 0.71].forEach(f => { c.lineWidth = f === 0.5 ? 3 : 1.8; c.beginPath(); c.moveTo(w*f, h*0.08); c.lineTo(w*f, h*0.92); c.stroke(); c.beginPath(); c.moveTo(w*0.08, h*f); c.lineTo(w*0.92, h*f); c.stroke(); });
  } else {
    const m = ladoMetros();
    [0.06, 0.28, 0.50, 0.72, 0.94].forEach((rx, idx) => { c.strokeStyle = (idx === 0 || idx === 4) ? '#0B2545' : '#1D5B79'; c.lineWidth = (idx === 0 || idx === 4) ? 3 : 1.8; c.beginPath(); c.moveTo(w*rx, h*0.08); c.lineTo(w*rx, h*0.92); c.stroke(); c.fillStyle = '#0B2545'; c.font = 'bold 11px sans-serif'; c.textAlign = 'center'; c.fillText(Math.round((m/4)*idx) + 'm', w*rx, h*0.98); });
    ['Cabecero', 'Relinga 1', 'Relinga 2', 'Pie / Fondo'].forEach((nom, idx) => { const ry = [0.08, 0.37, 0.66, 0.92][idx]; c.strokeStyle = (idx === 0 || idx === 3) ? '#0B2545' : '#1D5B79'; c.lineWidth = (idx === 0 || idx === 3) ? 3 : 1.8; c.beginPath(); c.moveTo(w*0.06, h*ry); c.lineTo(w*0.94, h*ry); c.stroke(); c.fillStyle = '#0B2545'; c.font = 'bold 11px sans-serif'; c.textAlign = 'center'; c.fillText(nom, w*0.5, h*ry - 4); });
  }
  dibujarMarcadoresCanvas(c, w, h, state.hallazgos.filter(x => x.cara === state.caraActual && x.jaula === state.jaulaActual));
  cv.onclick = e => { const r = cv.getBoundingClientRect(); abrirModal(parseInt(state.jaulaActual, 10) >= 201 ? 200 : 100, Math.max(0.01, Math.min(0.99, (e.clientX - r.left) / r.width)), Math.max(0.01, Math.min(0.99, (e.clientY - r.top) / r.height))); };
}

function dibujarMarcadoresCanvas(c, w, h, lista) {
  lista.forEach(item => {
    const cx = item.x * w, cy = item.y * h;
    c.beginPath(); c.arc(cx, cy, 13, 0, Math.PI * 2); c.fillStyle = '#fff'; c.fill();
    c.beginPath(); c.arc(cx, cy, 11, 0, Math.PI * 2); c.fillStyle = item.tipo === 'rotura' ? '#D94F3D' : '#D97706'; c.fill();
    c.fillStyle = '#fff'; c.font = 'bold 11px sans-serif'; c.textAlign = 'center'; c.textBaseline = 'middle'; c.fillText(String(item.numero), cx, cy + 0.5);
    if (item.foto) { c.beginPath(); c.arc(cx + 9, cy - 9, 4.5, 0, Math.PI * 2); c.fillStyle = '#0B2545'; c.fill(); }
  });
}

let resizeTimer;
window.addEventListener('resize', () => { clearTimeout(resizeTimer); resizeTimer = setTimeout(() => { if (!document.getElementById('pantallaPlano').classList.contains('hidden')) renderUI(); }, 100); });

function detectarUbicacion(modCodigo, nx, ny) {
  if (es30()) {
    const mod = state.modulos.find(m => m.codigo === modCodigo), idx = Math.min(mod.secs - 1, Math.floor(nx * mod.secs)), jImp = mod.impares[idx], jPar = mod.pares[idx], fila = Math.min(17.99, ny * 18);
    let jTxt = '', zona = '';
    if (fila < 4) { jTxt = jImp !== undefined ? `Jaula ${jImp}` : 'Sector Sup.'; zona = `Pared Lateral Sup. (Fila ${Math.floor(fila) + 1})`; }
    else if (fila < 14) { jTxt = `Jaula ${fila < 9 ? (jImp ?? jPar) : (jPar ?? jImp)}`; zona = `Fondo Lobero (Fila ${Math.floor(fila - 4) + 1})`; }
    else { jTxt = jPar !== undefined ? `Jaula ${jPar}` : `Sector Inf. (Jaula ${jImp})`; zona = `Pared Lateral Inf. (Fila ${Math.floor(fila - 14) + 1})`; }
    if (Math.abs(fila - 4) <= 0.35) zona = 'Relinga Unión Pared Sup. / Fondo';
    else if (Math.abs(fila - 14) <= 0.35) zona = 'Relinga Unión Fondo / Pared Inf.';
    if (Math.abs(nx - 0.5) <= 0.02) zona += ' • Línea Central Amarilla';
    return `${jTxt} • ${zona}`;
  }
  const m = ladoMetros(), mx = Math.round(Math.max(0, Math.min(1, (nx - 0.06) / 0.88)) * m);
  if (state.caraActual === 'fondo') return `Jaula ${state.jaulaActual} • Fondo (${mx} m, ${Math.round(Math.max(0, Math.min(1, (ny - 0.08) / 0.84)) * m)} m)`;
  const niv = Math.abs(ny - 0.08) <= 0.08 ? 'Cabecero' : Math.abs(ny - 0.37) <= 0.08 ? 'Relinga 1' : Math.abs(ny - 0.66) <= 0.08 ? 'Relinga 2' : Math.abs(ny - 0.92) <= 0.08 ? 'Pie' : ny < 0.37 ? 'Paño Sup.' : ny < 0.66 ? 'Paño Medio' : 'Paño Inf.';
  return `Jaula ${state.jaulaActual} • ${niv} (${mx} m)`;
}

function abrirModal(modCodigo, nx, ny) {
  draft = { editIndex: null, modulo: modCodigo, x: nx, y: ny, relinga: detectarUbicacion(modCodigo, nx, ny), tipo: 'rotura', subtipo: 'Tacho', foto: null };
  document.getElementById('modalTitulo').textContent = `Nuevo Hallazgo #${state.hallazgos.length + 1}`;
  document.getElementById('modalUbicacion').textContent = `Módulo ${modCodigo} • ${draft.relinga}`;
  document.getElementById('btnGuardarModal').textContent = 'GUARDAR PUNTO';
  document.getElementById('obsInput').value = '';
  quitarFoto(); setTipo('rotura'); marcarChipSubtipo('Tacho');
  document.getElementById('modalBg').classList.add('open');
}

function editarHallazgo(idx) {
  const h = state.hallazgos[idx]; if (!h) return;
  draft = { editIndex: idx, modulo: h.modulo, x: h.x, y: h.y, relinga: h.relinga, tipo: h.tipo, subtipo: h.tipo === 'resto' ? h.subtipo : 'Tacho', foto: h.foto };
  document.getElementById('modalTitulo').textContent = `Editar Hallazgo #${h.numero}`;
  document.getElementById('modalUbicacion').textContent = `Módulo ${h.modulo} • ${h.relinga}`;
  document.getElementById('btnGuardarModal').textContent = 'GUARDAR CAMBIOS';
  document.getElementById('obsInput').value = h.obs || '';
  setTipo(h.tipo); marcarChipSubtipo(draft.subtipo);
  if (h.foto) { document.getElementById('fotoPreview').src = h.foto; document.getElementById('previewWrap').classList.remove('hidden'); } else quitarFoto();
  document.getElementById('modalBg').classList.add('open');
}

function cerrarModal() { document.getElementById('modalBg').classList.remove('open'); }
function setTipo(t) { draft.tipo = t; document.getElementById('btnTipoRotura').className = 'tipo-btn ' + (t === 'rotura' ? 'sel-rotura' : ''); document.getElementById('btnTipoResto').className = 'tipo-btn ' + (t === 'resto' ? 'sel-resto' : ''); document.getElementById('subtipoBox').classList.toggle('hidden', t === 'rotura'); }
function marcarChipSubtipo(val) { document.querySelectorAll('#chipsResto .chip').forEach(c => c.classList.toggle('active', c.textContent.trim() === val)); }
function setSubtipo(btn, val) { draft.subtipo = val; marcarChipSubtipo(val); }

function cargarFoto(ev) {
  const file = ev.target.files[0]; if (!file) return;
  const reader = new FileReader();
  reader.onload = e => {
    const img = new Image();
    img.onload = () => {
      const maxW = 900, scale = img.width > maxW ? maxW / img.width : 1;
      const c = document.createElement('canvas'); c.width = img.width * scale; c.height = img.height * scale;
      c.getContext('2d').drawImage(img, 0, 0, c.width, c.height);
      draft.foto = c.toDataURL('image/jpeg', 0.7);
      document.getElementById('fotoPreview').src = draft.foto;
      document.getElementById('previewWrap').classList.remove('hidden');
    };
    img.src = e.target.result;
  };
  reader.readAsDataURL(file); ev.target.value = '';
}
function quitarFoto() { draft.foto = null; document.getElementById('previewWrap').classList.add('hidden'); }

function guardarHallazgo() {
  const obsVal = document.getElementById('obsInput').value.trim(), subVal = draft.tipo === 'rotura' ? 'Rotura' : draft.subtipo;
  if (draft.editIndex !== null && state.hallazgos[draft.editIndex]) {
    const item = state.hallazgos[draft.editIndex]; item.tipo = draft.tipo; item.subtipo = subVal; item.obs = obsVal; item.foto = draft.foto;
  } else {
    state.hallazgos.push({ numero: state.hallazgos.length + 1, modulo: draft.modulo, cara: state.caraActual, jaula: state.jaulaActual, x: draft.x, y: draft.y, relinga: draft.relinga, tipo: draft.tipo, subtipo: subVal, obs: obsVal, foto: draft.foto });
  }
  guardarEstadoLocal(); cerrarModal(); renderUI();
}

function eliminarHallazgo(idx) {
  if (idx < 0 || !confirm(`¿Eliminar el punto #${state.hallazgos[idx].numero}?`)) return;
  state.hallazgos.splice(idx, 1); state.hallazgos.forEach((h, i) => h.numero = i + 1);
  guardarEstadoLocal(); renderUI();
}

onCambioCantModulos();
revisarInspeccionGuardada();
// FIN_APP
