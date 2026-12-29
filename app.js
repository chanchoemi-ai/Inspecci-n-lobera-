const STORAGE_KEY = 'lobera_inspeccion_v1';
const PILOTOS_KEY = 'lobera_pilotos_v1';
const PILOTOS_DEFAULT = [
  'Carlos Muñoz', 'Rodrigo Soto', 'Sebastián Vargas', 'Matías Contreras', 'Felipe Paredes',
  'Andrés Morales', 'Cristian Alarcón', 'Gonzalo Vera', 'Ignacio Silva', 'Patricio Herrera'
];

let pilotos = cargarPilotos();
let state = { piloto: '', centro: '', cantModulos: 2, cant100: 0, cant200: 0, modulos: [], dimension: '30x30', relingasPared: 3, relingasFondo: 9, relingasV: 4, hallazgos: [] };
let draft = { editIndex: null, modulo: 100, x: 0, y: 0, relinga: '', tipo: 'rotura', subtipo: 'Tacho', foto: null };
let modoPlano = 'evento';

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

function cargarPilotos() {
  try {
    const raw = localStorage.getItem(PILOTOS_KEY);
    if (raw !== null) {
      const parsed = JSON.parse(raw);
      if (Array.isArray(parsed)) return parsed;
    }
  } catch (_) {}
  return [...PILOTOS_DEFAULT];
}

function guardarPilotos() {
  try { localStorage.setItem(PILOTOS_KEY, JSON.stringify(pilotos)); } catch (_) {}
}

function renderPilotos(seleccionar) {
  const sel = document.getElementById('pilotoSelect');
  const prev = seleccionar !== undefined ? seleccionar : sel.value;
  sel.innerHTML = '';
  const ph = document.createElement('option');
  ph.value = ''; ph.disabled = true; ph.selected = !prev;
  ph.textContent = pilotos.length === 0 ? 'Lista vacía — agrega un piloto abajo' : 'Selecciona un piloto...';
  sel.appendChild(ph);

  pilotos.forEach(p => {
    const opt = document.createElement('option');
    opt.value = p; opt.textContent = p;
    sel.appendChild(opt);
  });
  if (prev && pilotos.includes(prev)) sel.value = prev;
  else sel.value = '';
}

function agregarPiloto() {
  const inp = document.getElementById('nuevoPilotoInput');
  const nombre = inp.value.trim().replace(/\s+/g, ' ');
  if (!nombre) { alert('Escribe el nombre del piloto que deseas agregar.'); inp.focus(); return; }
  const existe = pilotos.find(p => p.toLowerCase() === nombre.toLowerCase());
  if (existe) {
    renderPilotos(existe);
    inp.value = '';
    alert(`"${existe}" ya está en la lista y quedó seleccionado.`);
    return;
  }
  pilotos.push(nombre);
  guardarPilotos();
  renderPilotos(nombre);
  inp.value = '';
}

function eliminarPilotoSeleccionado() {
  const sel = document.getElementById('pilotoSelect');
  const nombre = sel.value;
  if (!nombre) { alert('Selecciona primero en la lista el piloto que deseas eliminar.'); return; }
  if (!confirm(`¿Eliminar a "${nombre}" de la lista de pilotos?`)) return;
  pilotos = pilotos.filter(p => p !== nombre);
  guardarPilotos();
  if (state.piloto === nombre) state.piloto = '';
  renderPilotos('');
}

function getRelPared() { return Number.isFinite(state.relingasPared) ? Math.max(0, Math.min(20, state.relingasPared)) : 3; }
function getRelFondo() { return Number.isFinite(state.relingasFondo) ? Math.max(0, Math.min(30, state.relingasFondo)) : 9; }
function getRelV() { return Number.isFinite(state.relingasV) ? Math.max(0, Math.min(20, state.relingasV)) : 4; }
function getSeparadores(mod) { return Array.isArray(mod.separadores) ? mod.separadores : [0.5]; }

function normalizarStateRelingas() {
  if (!Number.isFinite(state.relingasPared)) {
    state.relingasPared = Number.isFinite(state.relingasH) ? Math.round(state.relingasH / 3) : 3;
  }
  if (!Number.isFinite(state.relingasFondo)) {
    state.relingasFondo = Number.isFinite(state.relingasH) ? state.relingasH : 9;
  }
  if (!Number.isFinite(state.relingasV)) state.relingasV = 4;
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
    normalizarStateRelingas();
    (state.modulos || []).forEach(m => {
      if (!Array.isArray(m.separadores)) m.separadores = [0.5];
      if (typeof m.invertido !== 'boolean') m.invertido = false;
    });
    renderPilotos();
    document.getElementById('pilotoSelect').value = state.piloto || '';
    document.getElementById('centro').value = state.centro || '';
    document.getElementById('cantModulos').value = String(state.cantModulos || 2);
    onCambioCantModulos();
    document.getElementById('cantJaulas100').value = state.cant100 || '';
    document.getElementById('cantJaulas200').value = state.cant200 || '';
    document.getElementById('dimension').value = state.dimension || '30x30';
    document.getElementById('inpRelPared').value = String(getRelPared());
    document.getElementById('inpRelFondo').value = String(getRelFondo());
    document.getElementById('inpRelV').value = String(getRelV());
    document.getElementById('pantallaPiloto').classList.add('hidden');
    document.getElementById('pantallaDatos').classList.add('hidden');
    document.getElementById('pantallaPlano').classList.remove('hidden');
    document.getElementById('hdrTitulo').textContent = `${state.centro} • ${state.cantModulos} ${state.cantModulos === 1 ? 'Módulo' : 'Módulos'}`;
    document.getElementById('hdrSub').textContent = `Piloto: ${state.piloto} • Jaulas ${state.dimension || '30x30'} m`;
    setModoPlano('evento');
    renderUI();
  } catch (_) {}
}

function limpiarInspeccionGuardada() {
  if (!confirm('¿Borrar la inspección guardada y empezar una nueva?')) return;
  localStorage.removeItem(STORAGE_KEY); state.hallazgos = [];
  document.getElementById('resumeBanner').classList.add('hidden');
}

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
  return { codigo, inicio: codigo + 1, cantidad, impares: imp, pares: par, todas, secs: Math.max(1, Math.max(imp.length, par.length)), separadores: [0.5], invertido: false };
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
  if ((state.cantModulos !== cantMod || state.cant100 !== c100 || state.cant200 !== c200) && state.hallazgos.length > 0) {
    if (!confirm('Al cambiar los módulos o cantidad de jaulas se limpiarán los puntos actuales. ¿Continuar?')) return;
    state.hallazgos = [];
  } else if (state.modulos && state.modulos.length > 0) {
    mods.forEach(nm => {
      const prev = state.modulos.find(pm => pm.codigo === nm.codigo);
      if (prev && Array.isArray(prev.separadores)) nm.separadores = prev.separadores;
      if (prev && typeof prev.invertido === 'boolean') nm.invertido = prev.invertido;
    });
  }
  state.centro = c; state.cantModulos = cantMod; state.cant100 = c100; state.cant200 = c200;
  state.modulos = mods; state.dimension = d;
  normalizarStateRelingas();
  guardarEstadoLocal();

  document.getElementById('inpRelPared').value = String(getRelPared());
  document.getElementById('inpRelFondo').value = String(getRelFondo());
  document.getElementById('inpRelV').value = String(getRelV());
  document.getElementById('pantallaDatos').classList.add('hidden');
  document.getElementById('pantallaPlano').classList.remove('hidden');
  document.getElementById('hdrTitulo').textContent = `${c} • ${cantMod} ${cantMod === 1 ? 'Módulo' : 'Módulos'}`;
  document.getElementById('hdrSub').textContent = `Piloto: ${state.piloto} • Jaulas ${d} m`;
  setModoPlano('evento');
  renderUI();
}

function volverADatos() {
  document.getElementById('pantallaPlano').classList.add('hidden');
  document.getElementById('pantallaDatos').classList.remove('hidden');
}

function setModoPlano(m) {
  modoPlano = m;
  const bEv = document.getElementById('btnModoEvento');
  const bSep = document.getElementById('btnModoSeparador');
  const aviso = document.getElementById('avisoTexto');
  const cont = document.getElementById('modulosContainer');
  bEv.className = 'modo-btn' + (m === 'evento' ? ' active' : '');
  bSep.className = 'modo-btn' + (m === 'separador' ? ' active-sep' : '');
  aviso.classList.toggle('modo-sep', m === 'separador');
  cont.classList.toggle('modo-separador-activo', m === 'separador');
  aviso.textContent = m === 'separador'
    ? 'MODO SEPARADOR: Toca el plano para agregar la línea roja, o toca una línea roja existente para quitarla.'
    : (state.cantModulos === 2
        ? `Planos (${state.dimension} m) separados por Módulo. Toca un punto para registrar.`
        : `Plano Módulo 100 (${state.dimension} m). Toca un punto para registrar.`);
}

function onCambioRelingas(forzar) {
  const ip = document.getElementById('inpRelPared');
  const ifon = document.getElementById('inpRelFondo');
  const iv = document.getElementById('inpRelV');
  const rpStr = ip.value.trim(), rfStr = ifon.value.trim(), rvStr = iv.value.trim();
  if (forzar) {
    state.relingasPared = Math.max(0, Math.min(20, parseInt(rpStr || '0', 10) || 0));
    state.relingasFondo = Math.max(0, Math.min(30, parseInt(rfStr || '0', 10) || 0));
    state.relingasV = Math.max(0, Math.min(20, parseInt(rvStr || '0', 10) || 0));
    ip.value = String(state.relingasPared);
    ifon.value = String(state.relingasFondo);
    iv.value = String(state.relingasV);
  } else {
    if (rpStr !== '') state.relingasPared = Math.max(0, Math.min(20, parseInt(rpStr, 10) || 0));
    if (rfStr !== '') state.relingasFondo = Math.max(0, Math.min(30, parseInt(rfStr, 10) || 0));
    if (rvStr !== '') state.relingasV = Math.max(0, Math.min(20, parseInt(rvStr, 10) || 0));
  }
  guardarEstadoLocal();
  renderUI();
}

function toggleOrdenModulo(modCodigo) {
  const mod = state.modulos.find(m => m.codigo === modCodigo);
  if (!mod) return;
  mod.invertido = !mod.invertido;
  guardarEstadoLocal();
  renderUI();
}

function toggleSeparadorEnModulo(mod, nx) {
  if (!Array.isArray(mod.separadores)) mod.separadores = [0.5];
  const hitIdx = mod.separadores.findIndex(sx => Math.abs(nx - sx) <= 0.035);
  if (hitIdx >= 0) {
    mod.separadores.splice(hitIdx, 1);
  } else {
    let pos = nx;
    if (Math.abs(pos - 0.5) <= 0.015) pos = 0.5;
    else {
      for (let s = 1; s < mod.secs; s++) {
        if (Math.abs(pos - s / mod.secs) <= 0.015) { pos = s / mod.secs; break; }
      }
    }
    mod.separadores.push(Math.round(pos * 1000) / 1000);
    mod.separadores.sort((a, b) => a - b);
  }
  guardarEstadoLocal();
  renderUI();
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
  const cont = document.getElementById('modulosContainer');
  cont.className = (state.cantModulos === 2 ? 'modulos-grid-2' : '') + (modoPlano === 'separador' ? ' modo-separador-activo' : '');
  setModoPlano(modoPlano);
  const splitClass = state.cantModulos === 1 ? 'modulo-split' : '';
  cont.innerHTML = state.modulos.map(m => {
    const cantPts = state.hallazgos.filter(h => h.modulo === m.codigo).length;
    const seps = getSeparadores(m);
    const inv = !!m.invertido;
    const topArr = inv ? m.pares : m.impares;
    const botArr = inv ? m.impares : m.pares;
    const txtOrden = inv ? '⇅ Pares ↑ / Impares ↓' : '⇅ Impares ↑ / Pares ↓';
    const sepRowHtml = seps.length > 0
      ? `<div class="sep-row">${seps.map(sx => `<span class="sep-tag" style="left:clamp(32px, ${(sx * 100).toFixed(2)}%, calc(100% - 32px));">SEPARADOR</span>`).join('')}</div>`
      : '';
    let topB = '', botB = '';
    for (let i = 0; i < m.secs; i++) {
      topB += topArr[i] !== undefined ? `<div class="jaula-box">${topArr[i]}</div>` : `<div class="jaula-box vacia">-</div>`;
      botB += botArr[i] !== undefined ? `<div class="jaula-box">${botArr[i]}</div>` : `<div class="jaula-box vacia">-</div>`;
    }
    return `<div class="modulo-card"><div class="modulo-hdr"><div style="display:flex; align-items:center; gap:8px; flex-wrap:wrap;"><span class="modulo-badge">MÓDULO ${m.codigo}</span><span class="modulo-sub">Jaulas ${m.inicio} al ${m.codigo + m.cantidad} • ${state.dimension}m${cantPts > 0 ? ` • ${cantPts} obs.` : ''}</span></div><button type="button" class="btn-orden ${inv ? 'inv' : ''}" onclick="toggleOrdenModulo(${m.codigo})">${txtOrden}</button></div>
      <div class="${splitClass}"><div class="plano-outer"><div class="labels-col"><div class="labels-pad ${seps.length > 0 ? 'con-sep' : ''}"></div><div class="labels-mid"><div class="lbl-pared"><div class="badge-pared">PARED<br>(LATERAL)</div></div><div class="lbl-fondo"><div class="badge-fondo">FONDO<br>LOBERO</div></div><div class="lbl-pared"><div class="badge-pared">PARED<br>(LATERAL)</div></div></div><div class="labels-pad"></div></div>
      <div class="plano-scroll"><div id="inner_${m.codigo}">${sepRowHtml}<div class="jaulas-row" style="grid-template-columns:repeat(${m.secs},1fr);">${topB}</div><canvas id="canvas_${m.codigo}" class="plano-canvas"></canvas><div class="jaulas-row" style="grid-template-columns:repeat(${m.secs},1fr);">${botB}</div></div></div></div>${htmlListaEventosModulo(m.codigo)}</div></div>`;
  }).join('');
  state.modulos.forEach(m => {
    const cv = document.getElementById(`canvas_${m.codigo}`);
    dibujarCanvasPlano(m, cv);
    cv.onclick = e => {
      const r = cv.getBoundingClientRect();
      const nx = Math.max(0.01, Math.min(0.99, (e.clientX - r.left) / r.width));
      const ny = Math.max(0.01, Math.min(0.99, (e.clientY - r.top) / r.height));
      if (modoPlano === 'separador') toggleSeparadorEnModulo(m, nx);
      else abrirModal(m.codigo, nx, ny);
    };
  });
}

function dibujarCanvasPlano(mod, cv) {
  const scrollW = cv.closest('.plano-scroll').clientWidth || 280;
  const relV = getRelV(), relP = getRelPared(), relF = getRelFondo();
  const colsPerSec = relV + 1, totalCols = mod.secs * colsPerSec;
  const paredRows = relP + 1, fondoRows = relF + 1;
  const w = Math.max(scrollW, mod.secs * Math.max(52, colsPerSec * 11));
  const h = esPC() ? Math.min(340, Math.max(210, Math.round(scrollW * 0.56))) : Math.max(195, Math.round(scrollW * 0.66));
  document.getElementById(`inner_${mod.codigo}`).style.width = w + 'px';
  const dpr = window.devicePixelRatio || 1;
  cv.width = w * dpr; cv.height = h * dpr; cv.style.width = w + 'px'; cv.style.height = h + 'px';
  const c = cv.getContext('2d'); c.setTransform(dpr, 0, 0, dpr, 0, 0);
  const yTop = h * (4 / 18), yBot = h * (14 / 18), hPared = yTop, hFondo = yBot - yTop;

  c.fillStyle = '#DCEAF4'; c.fillRect(0, 0, w, yTop);
  c.fillStyle = '#FCEAE6'; c.fillRect(0, yTop, w, hFondo);
  c.fillStyle = '#DCEAF4'; c.fillRect(0, yBot, w, h - yBot);

  c.strokeStyle = '#8FAAC2'; c.lineWidth = 0.7;
  for (let i = 1; i < totalCols; i++) {
    if (i % colsPerSec !== 0) { const x = w * (i / totalCols); c.beginPath(); c.moveTo(x, 0); c.lineTo(x, h); c.stroke(); }
  }
  for (let r = 1; r < paredRows; r++) {
    const ry1 = hPared * (r / paredRows), ry2 = yBot + hPared * (r / paredRows);
    c.beginPath(); c.moveTo(0, ry1); c.lineTo(w, ry1); c.stroke();
    c.beginPath(); c.moveTo(0, ry2); c.lineTo(w, ry2); c.stroke();
  }
  for (let r = 1; r < fondoRows; r++) {
    const ryF = yTop + hFondo * (r / fondoRows);
    c.beginPath(); c.moveTo(0, ryF); c.lineTo(w, ryF); c.stroke();
  }

  c.strokeStyle = '#0B2545'; c.lineWidth = 2;
  for (let s = 0; s <= mod.secs; s++) { const x = w * (s / mod.secs); c.beginPath(); c.moveTo(x, 0); c.lineTo(x, h); c.stroke(); }
  [0, yTop, yBot, h].forEach(y => { c.beginPath(); c.moveTo(0, y); c.lineTo(w, y); c.stroke(); });

  const bw = Math.max(4, Math.min(6, w * 0.014));
  getSeparadores(mod).forEach(sx => {
    c.fillStyle = '#D94F3D'; c.fillRect(w * sx - bw / 2, 0, bw, h);
    c.strokeStyle = '#0B2545'; c.lineWidth = 1; c.strokeRect(w * sx - bw / 2, 0, bw, h);
  });

  dibujarMarcadoresCanvas(c, w, h, state.hallazgos.filter(x => x.modulo === mod.codigo));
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
  const mod = state.modulos.find(m => m.codigo === modCodigo), idx = Math.min(mod.secs - 1, Math.floor(nx * mod.secs));
  const inv = !!mod.invertido;
  const topArr = inv ? mod.pares : mod.impares, botArr = inv ? mod.impares : mod.pares;
  const jTop = topArr[idx], jBot = botArr[idx];
  const rowsPared = getRelPared() + 1, rowsFondo = getRelFondo() + 1;
  const yTop = 4 / 18, yBot = 14 / 18;
  let jTxt = '', zona = '';
  if (ny < yTop) {
    const f = Math.min(rowsPared, Math.floor((ny / yTop) * rowsPared) + 1);
    jTxt = jTop !== undefined ? `Jaula ${jTop}` : (jBot !== undefined ? `Sector Sup. (Jaula ${jBot})` : 'Sector Sup.');
    zona = `Pared Lateral Sup. (Fila ${f})`;
  } else if (ny < yBot) {
    const f = Math.min(rowsFondo, Math.floor(((ny - yTop) / (yBot - yTop)) * rowsFondo) + 1);
    jTxt = `Jaula ${ny < 0.5 ? (jTop ?? jBot) : (jBot ?? jTop)}`;
    zona = `Fondo Lobero (Fila ${f})`;
  } else {
    const f = Math.min(rowsPared, Math.floor(((ny - yBot) / (1 - yBot)) * rowsPared) + 1);
    jTxt = jBot !== undefined ? `Jaula ${jBot}` : (jTop !== undefined ? `Sector Inf. (Jaula ${jTop})` : 'Sector Inf.');
    zona = `Pared Lateral Inf. (Fila ${f})`;
  }
  if (Math.abs(ny - yTop) <= 0.02) zona = 'Relinga Unión Pared Sup. / Fondo';
  else if (Math.abs(ny - yBot) <= 0.02) zona = 'Relinga Unión Fondo / Pared Inf.';
  if (getSeparadores(mod).some(sx => Math.abs(nx - sx) <= 0.025)) zona += ' • Separador';
  return `${jTxt} • ${zona}`;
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
    state.hallazgos.push({ numero: state.hallazgos.length + 1, modulo: draft.modulo, x: draft.x, y: draft.y, relinga: draft.relinga, tipo: draft.tipo, subtipo: subVal, obs: obsVal, foto: draft.foto });
  }
  guardarEstadoLocal(); cerrarModal(); renderUI();
}

function eliminarHallazgo(idx) {
  if (idx < 0 || !confirm(`¿Eliminar el punto #${state.hallazgos[idx].numero}?`)) return;
  state.hallazgos.splice(idx, 1); state.hallazgos.forEach((h, i) => h.numero = i + 1);
  guardarEstadoLocal(); renderUI();
}

renderPilotos();
onCambioCantModulos();
revisarInspeccionGuardada();
// FIN_APP
