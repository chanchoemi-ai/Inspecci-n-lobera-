let ultimoInteractivo = null;

function escHtml(str) {
  return String(str ?? '')
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;')
    .replace(/'/g, '&#39;');
}

function generarInformeInteractivo() {
  const ahora = new Date(), p2 = n => String(n).padStart(2, '0');
  const fecha = `${p2(ahora.getDate())}/${p2(ahora.getMonth() + 1)}/${ahora.getFullYear()}`;
  const relP = Number.isFinite(state.relingasPared) ? state.relingasPared : 3;
  const relF = Number.isFinite(state.relingasFondo) ? state.relingasFondo : 9;
  const relV = Number.isFinite(state.relingasV) ? state.relingasV : 4;
  const colsPerSec = relV + 1, paredRows = relP + 1, fondoRows = relF + 1;

  const hallazgos = (state.hallazgos || []).map((h, idx) => ({
    idx, numero: h.numero, modulo: h.modulo, x: h.x, y: h.y,
    relinga: h.relinga || '-', tipo: h.tipo, subtipo: h.subtipo,
    obs: h.obs || '', foto: h.foto || null
  }));

  const logoHtml = (typeof logoEmpresaDataUrl !== 'undefined' && logoEmpresaDataUrl)
    ? `<img src="${logoEmpresaDataUrl}" alt="Salmones Aysén" style="height:42px; width:auto; object-fit:contain;" />`
    : `<div style="display:flex; align-items:center; gap:10px;">
         <div style="width:38px; height:38px; border-radius:9px; background:#0B2545; border-left:4px solid #D94F3D; color:#fff; display:flex; align-items:center; justify-content:center; font-weight:900; font-size:15px;">SA</div>
         <div style="line-height:1.05;">
           <div style="font-size:15px; font-weight:900; color:#0B2545; letter-spacing:0.5px;">SALMONES</div>
           <div style="font-size:17px; font-weight:900; color:#D94F3D; letter-spacing:0.5px;">AYSÉN</div>
         </div>
       </div>`;

  const modulosHtml = (state.modulos || []).map(mod => {
    const secs = mod.secs || 1;
    const svgW = secs * 120, svgH = 260;
    const yTop = svgH * (4 / 18), yBot = svgH * (14 / 18), hPared = yTop, hFondo = yBot - yTop;
    const totalCols = secs * colsPerSec;
    const seps = Array.isArray(mod.separadores) ? mod.separadores : [0.5];
    const inv = !!mod.invertido, topArr = inv ? mod.pares : mod.impares, botArr = inv ? mod.impares : mod.pares;

    const sepRowHtml = seps.length > 0
      ? `<div class="sep-row">${seps.map(sx => `<span class="sep-tag" style="left:clamp(32px, ${(sx * 100).toFixed(2)}%, calc(100% - 32px));">SEPARADOR</span>`).join('')}</div>`
      : '';

    let topBoxes = '', botBoxes = '';
    for (let i = 0; i < secs; i++) {
      topBoxes += topArr[i] !== undefined ? `<div class="j-box">${topArr[i]}</div>` : `<div class="j-box vacia">-</div>`;
      botBoxes += botArr[i] !== undefined ? `<div class="j-box">${botArr[i]}</div>` : `<div class="j-box vacia">-</div>`;
    }

    let gridLines = '';
    for (let i = 1; i < totalCols; i++) {
      if (i % colsPerSec !== 0) {
        const x = (svgW * (i / totalCols)).toFixed(2);
        gridLines += `<line x1="${x}" y1="0" x2="${x}" y2="${svgH}" stroke="#8FAAC2" stroke-width="0.9" />`;
      }
    }
    for (let r = 1; r < paredRows; r++) {
      const y1 = (hPared * (r / paredRows)).toFixed(2);
      const y2 = (yBot + hPared * (r / paredRows)).toFixed(2);
      gridLines += `<line x1="0" y1="${y1}" x2="${svgW}" y2="${y1}" stroke="#8FAAC2" stroke-width="0.9" />`;
      gridLines += `<line x1="0" y1="${y2}" x2="${svgW}" y2="${y2}" stroke="#8FAAC2" stroke-width="0.9" />`;
    }
    for (let r = 1; r < fondoRows; r++) {
      const yf = (yTop + hFondo * (r / fondoRows)).toFixed(2);
      gridLines += `<line x1="0" y1="${yf}" x2="${svgW}" y2="${yf}" stroke="#8FAAC2" stroke-width="0.9" />`;
    }
    for (let s = 0; s <= secs; s++) {
      const x = (svgW * (s / secs)).toFixed(2);
      gridLines += `<line x1="${x}" y1="0" x2="${x}" y2="${svgH}" stroke="#0B2545" stroke-width="2.2" />`;
    }
    [0, yTop, yBot, svgH].forEach(y => {
      gridLines += `<line x1="0" y1="${y.toFixed(2)}" x2="${svgW}" y2="${y.toFixed(2)}" stroke="#0B2545" stroke-width="2.2" />`;
    });

    const sepsSvg = seps.map(sx =>
      `<rect x="${(svgW * sx - 3).toFixed(2)}" y="0" width="6" height="${svgH}" fill="#D94F3D" stroke="#0B2545" stroke-width="1" />`
    ).join('');

    const listaMod = hallazgos.filter(h => h.modulo === mod.codigo);
    const marcadoresSvg = listaMod.map(h => {
      const cx = (h.x * svgW).toFixed(2), cy = (h.y * svgH).toFixed(2);
      const fill = h.tipo === 'rotura' ? '#D94F3D' : '#D97706';
      const fotoDot = h.foto ? `<circle cx="${(parseFloat(cx) + 10).toFixed(2)}" cy="${(parseFloat(cy) - 10).toFixed(2)}" r="4.5" fill="#0B2545" stroke="#fff" stroke-width="1" />` : '';
      return `<g class="mk" onclick="abrirEvento(${h.idx})" role="button" tabindex="0">
        <title>#${h.numero} • ${escHtml(h.subtipo)} — Clic para ver detalle${h.foto ? ' y foto' : ''}</title>
        <circle class="halo" cx="${cx}" cy="${cy}" r="14" fill="#fff" />
        <circle cx="${cx}" cy="${cy}" r="11.5" fill="${fill}" />
        <text x="${cx}" y="${(parseFloat(cy) + 4).toFixed(2)}" text-anchor="middle" fill="#fff" font-size="11" font-weight="800" font-family="sans-serif">${h.numero}</text>
        ${fotoDot}
      </g>`;
    }).join('');

    const tablaHtml = listaMod.length === 0
      ? `<div class="sin-nov">Sin novedades: red íntegra, sin roturas ni restos náufragos registrados en este módulo.</div>`
      : `<div class="tbl-wrap"><table>
          <thead><tr><th style="width:46px; text-align:center;">N°</th><th>Jaula / Ubicación</th><th>Hallazgo</th><th>Observación</th><th style="width:120px;">Evidencia</th></tr></thead>
          <tbody>
            ${listaMod.map(h => {
              const col = h.tipo === 'rotura' ? '#D94F3D' : '#D97706';
              const btnTxt = h.foto ? '📷 Ver Foto' : '👁️ Ver detalle';
              const btnCls = h.foto ? 'btn-ev' : 'btn-ev sin-foto';
              return `<tr onclick="abrirEvento(${h.idx})">
                <td style="text-align:center;"><span class="pill-num" style="background:${col};">${h.numero}</span></td>
                <td>${escHtml(h.relinga)}</td>
                <td><strong>${escHtml(h.subtipo)}</strong></td>
                <td style="color:#475569;">${escHtml(h.obs || '-')}</td>
                <td><button type="button" class="${btnCls}" onclick="event.stopPropagation(); abrirEvento(${h.idx});">${btnTxt}</button></td>
              </tr>`;
            }).join('')}
          </tbody>
        </table></div>`;

    const minInnerPx = Math.max(440, secs * 92);
    return `
      <section class="mod-card">
        <div class="mod-hdr">
          <div style="display:flex; align-items:center; gap:10px; flex-wrap:wrap;">
            <span class="mod-badge">MÓDULO ${mod.codigo}</span>
            <span class="mod-sub">Jaulas ${mod.inicio} al ${mod.codigo + mod.cantidad} • ${escHtml(state.dimension || '30x30')} m</span>
          </div>
          <span class="mod-cnt">${listaMod.length} evento${listaMod.length === 1 ? '' : 's'}</span>
        </div>
        <div class="plano-outer">
          <div class="lbl-col">
            <div class="lbl-pad ${seps.length > 0 ? 'con-sep' : ''}"></div>
            <div class="lbl-mid">
              <div class="lbl-pared"><div class="b-pared">PARED<br>(LATERAL)</div></div>
              <div class="lbl-fondo"><div class="b-fondo">FONDO<br>LOBERO</div></div>
              <div class="lbl-pared"><div class="b-pared">PARED<br>(LATERAL)</div></div>
            </div>
            <div class="lbl-pad"></div>
          </div>
          <div class="plano-scroll">
            <div style="min-width:${minInnerPx}px;">
              ${sepRowHtml}
              <div class="j-row" style="grid-template-columns:repeat(${secs}, 1fr);">${topBoxes}</div>
              <svg viewBox="0 0 ${svgW} ${svgH}" style="width:100%; height:auto; display:block; margin:3px 0; border-radius:4px;">
                <rect x="0" y="0" width="${svgW}" height="${yTop.toFixed(2)}" fill="#DCEAF4" />
                <rect x="0" y="${yTop.toFixed(2)}" width="${svgW}" height="${hFondo.toFixed(2)}" fill="#FCEAE6" />
                <rect x="0" y="${yBot.toFixed(2)}" width="${svgW}" height="${(svgH - yBot).toFixed(2)}" fill="#DCEAF4" />
                ${gridLines}
                ${sepsSvg}
                ${marcadoresSvg}
              </svg>
              <div class="j-row" style="grid-template-columns:repeat(${secs}, 1fr);">${botBoxes}</div>
            </div>
          </div>
        </div>
        <div class="leyenda-plano">
          <span><i class="dot" style="background:#D94F3D;"></i>Rotura</span>
          <span><i class="dot" style="background:#D97706;"></i>Resto Náufrago</span>
          <span><i class="dot" style="background:#0B2545;"></i>Con foto (toca el punto para abrir)</span>
        </div>
        ${tablaHtml}
      </section>`;
  }).join('');

  const dataJson = JSON.stringify(hallazgos.map(h => ({
    numero: h.numero, modulo: h.modulo, relinga: h.relinga, tipo: h.tipo, subtipo: h.subtipo, obs: h.obs, foto: h.foto
  }))).replace(/</g, '\\u003c').replace(/>/g, '\\u003e').replace(/&/g, '\\u0026');

  const htmlFinal = `<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>Informe Interactivo • ${escHtml(state.centro || 'Centro')}</title>
  <style>
    :root { --navy:#0B2545; --fjord:#1D5B79; --coral:#D94F3D; --coral-dark:#B53828; }
    * { box-sizing:border-box; font-family:-apple-system,BlinkMacSystemFont,"Segoe UI",Roboto,sans-serif; }
    body { margin:0; background:#EBF1F7; color:#1E293B; padding-bottom:34px; }
    .top-bar { height:5px; background:linear-gradient(90deg, var(--navy) 70%, var(--coral) 70%); }
    .wrap { max-width:1120px; margin:0 auto; padding:16px; }
    .hdr { background:#fff; border-radius:16px; padding:16px 20px; border:1px solid #D8E0EA; box-shadow:0 6px 20px rgba(11,37,69,0.06); display:flex; align-items:center; justify-content:space-between; gap:14px; flex-wrap:wrap; }
    .hdr-right { text-align:right; margin-left:auto; }
    .tag { font-size:11px; font-weight:800; color:var(--coral); letter-spacing:0.7px; }
    .title { margin:2px 0; font-size:20px; font-weight:900; color:var(--navy); }
    .sub { font-size:13px; color:#64748B; }
    .btn-print { background:var(--navy); color:#fff; border:none; padding:9px 14px; border-radius:9px; font-weight:700; font-size:13px; cursor:pointer; }
    .btn-print:hover { background:var(--fjord); }
    .fichas { display:grid; grid-template-columns:repeat(auto-fit, minmax(190px, 1fr)); gap:10px; margin:14px 0; }
    .ficha { background:#fff; border:1px solid #D8E0EA; border-left:4px solid var(--coral); border-radius:11px; padding:10px 13px; }
    .f-lbl { font-size:10.5px; font-weight:800; color:#64748B; letter-spacing:0.4px; }
    .f-val { font-size:14.5px; font-weight:800; color:var(--navy); margin-top:3px; }
    .tip { background:linear-gradient(135deg, rgba(11,37,69,0.07), rgba(29,91,121,0.09)); border:1px solid rgba(29,91,121,0.22); border-left:4px solid var(--fjord); color:var(--navy); padding:10px 14px; border-radius:10px; font-size:13.5px; font-weight:600; margin-bottom:14px; }
    .mod-card { background:#fff; border:1px solid #D8E0EA; border-radius:16px; padding:16px; margin-bottom:18px; box-shadow:0 8px 24px rgba(11,37,69,0.05); }
    .mod-hdr { display:flex; align-items:center; justify-content:space-between; gap:8px; flex-wrap:wrap; padding-bottom:10px; border-bottom:1px solid #E2E8F0; margin-bottom:12px; }
    .mod-badge { background:var(--navy); color:#fff; border-left:3px solid var(--coral); font-weight:800; font-size:12.5px; padding:5px 11px; border-radius:8px; }
    .mod-sub { font-weight:700; font-size:13.5px; color:#334155; }
    .mod-cnt { font-size:12.5px; font-weight:700; color:var(--fjord); background:#EDF4FA; padding:4px 10px; border-radius:20px; }
    .plano-outer { display:flex; gap:6px; align-items:stretch; }
    .lbl-col { width:64px; flex-shrink:0; display:flex; flex-direction:column; }
    .lbl-pad { height:27px; flex-shrink:0; }
    .lbl-pad.con-sep { height:47px; }
    .lbl-mid { flex:1; display:flex; flex-direction:column; }
    .lbl-pared { height:22.22%; display:flex; align-items:center; justify-content:center; }
    .lbl-fondo { height:55.56%; display:flex; align-items:center; justify-content:center; border-right:2px solid var(--coral); padding-right:3px; }
    .b-pared { background:linear-gradient(135deg, var(--navy), var(--fjord)); color:#fff; font-size:8px; font-weight:700; text-align:center; padding:4px 2px; border-radius:5px; line-height:1.15; width:100%; }
    .b-fondo { background:#fff; color:var(--coral-dark); border:1.5px solid var(--coral); font-size:8px; font-weight:700; text-align:center; padding:5px 2px; border-radius:5px; line-height:1.15; width:100%; }
    .plano-scroll { flex:1; overflow-x:auto; min-width:0; }
    .sep-row { position:relative; height:20px; width:100%; }
    .sep-tag { position:absolute; top:1px; transform:translateX(-50%); background:var(--coral); color:#fff; font-size:9px; font-weight:800; letter-spacing:0.4px; padding:2px 6px; border-radius:5px; white-space:nowrap; box-shadow:0 2px 6px rgba(217,79,61,0.35); border:1px solid #fff; }
    .j-row { display:grid; gap:2px; height:24px; align-items:center; }
    .j-box { background:#EDF4FA; border:1.5px solid var(--fjord); color:var(--navy); font-weight:800; font-size:11.5px; text-align:center; padding:2px 1px; border-radius:4px; }
    .j-box.vacia { background:#F8FAFC; border:1px dashed #CBD5E1; color:#94A3B8; }
    .mk { cursor:pointer; transition:transform .12s ease; transform-box:fill-box; transform-origin:center; }
    .mk:hover { transform:scale(1.16); }
    .mk:hover circle.halo { stroke:#0B2545; stroke-width:2; }
    .leyenda-plano { display:flex; flex-wrap:wrap; gap:14px; font-size:12.5px; color:#475569; font-weight:600; margin:10px 0 14px; }
    .dot { width:11px; height:11px; border-radius:50%; display:inline-block; vertical-align:middle; margin-right:5px; }
    .sin-nov { background:#F0FDF4; border:1px solid #BBF7D0; color:#166534; padding:11px 14px; border-radius:10px; font-size:13.5px; font-weight:600; }
    .tbl-wrap { overflow-x:auto; }
    table { width:100%; border-collapse:collapse; font-size:13.5px; }
    th { background:var(--navy); color:#fff; text-align:left; padding:9px 10px; font-size:11.5px; letter-spacing:0.3px; }
    td { padding:9px 10px; border-bottom:1px solid #E2E8F0; vertical-align:middle; }
    tbody tr { cursor:pointer; transition:background .12s; }
    tbody tr:hover { background:#F0F7FF; }
    .pill-num { display:inline-flex; align-items:center; justify-content:center; width:24px; height:24px; border-radius:50%; color:#fff; font-weight:800; font-size:12px; }
    .btn-ev { background:#EDF4FA; color:var(--fjord); border:1px solid #BAE6FD; padding:5px 10px; border-radius:8px; font-weight:700; font-size:12px; cursor:pointer; white-space:nowrap; }
    .btn-ev:hover { background:var(--fjord); color:#fff; }
    .btn-ev.sin-foto { background:#F8FAFC; color:#64748B; border-color:#E2E8F0; }
    .modal-bg { position:fixed; inset:0; background:rgba(11,37,69,0.72); backdrop-filter:blur(6px); display:none; align-items:center; justify-content:center; padding:16px; z-index:99; }
    .modal-bg.open { display:flex; }
    .modal-card { background:#fff; width:100%; max-width:680px; border-radius:18px; overflow:hidden; box-shadow:0 24px 60px rgba(7,25,48,0.45); animation:pop .16s ease-out; }
    @keyframes pop { from { transform:scale(0.95); opacity:0; } to { transform:scale(1); opacity:1; } }
    .modal-top { background:var(--navy); color:#fff; padding:13px 16px; display:flex; align-items:center; justify-content:space-between; gap:10px; border-bottom:3px solid var(--coral); }
    .modal-close { background:rgba(255,255,255,0.16); color:#fff; border:none; width:32px; height:32px; border-radius:50%; font-size:16px; font-weight:800; cursor:pointer; }
    .modal-close:hover { background:var(--coral); }
    .modal-body { padding:16px; max-height:78vh; overflow-y:auto; }
    .modal-meta { background:#F4F7FA; border:1px solid #E2E8F0; border-radius:10px; padding:10px 12px; font-size:13.5px; margin-bottom:12px; }
    .modal-img { width:100%; max-height:56vh; object-fit:contain; border-radius:10px; background:#0F172A; display:block; }
    .no-img { background:#F8FAFC; border:1px dashed #CBD5E1; color:#64748B; text-align:center; padding:26px 14px; border-radius:10px; font-size:13.5px; font-weight:600; }
    .modal-foot { display:flex; align-items:center; justify-content:space-between; padding:10px 16px; background:#F8FAFC; border-top:1px solid #E2E8F0; gap:8px; }
    .btn-nav { background:#fff; border:1px solid #CBD5E1; color:var(--navy); padding:8px 14px; border-radius:9px; font-weight:700; font-size:13px; cursor:pointer; }
    .btn-nav:disabled { opacity:0.4; cursor:not-allowed; }
    @media (max-width:640px) { .hdr-right { text-align:left; margin-left:0; } }
    @media print { body { background:#fff; } .no-print { display:none !important; } .mod-card { break-inside:avoid; box-shadow:none; } }
  </style>
</head>
<body>
  <div class="top-bar"></div>
  <div class="wrap">
    <div class="hdr">
      ${logoHtml}
      <div class="hdr-right">
        <div class="tag">CONTROL DE REDES • INFORME INTERACTIVO</div>
        <h1 class="title">INSPECCIÓN DE RED LOBERA</h1>
        <div class="sub">Salmones Aysén • Redes Loberas y Relingas</div>
      </div>
      <button type="button" class="btn-print no-print" onclick="window.print()">🖨️ Imprimir</button>
    </div>

    <div class="fichas">
      <div class="ficha"><div class="f-lbl">CENTRO DE CULTIVO</div><div class="f-val">${escHtml(state.centro || '-')}</div></div>
      <div class="ficha"><div class="f-lbl">PILOTO RESPONSABLE</div><div class="f-val">${escHtml(state.piloto || '-')}</div></div>
      <div class="ficha"><div class="f-lbl">FECHA DE INSPECCIÓN</div><div class="f-val">${fecha}</div></div>
      <div class="ficha"><div class="f-lbl">MÓDULOS / DIMENSIÓN</div><div class="f-val">${escHtml((state.modulos || []).map(m => m.codigo).join(' y '))} • ${escHtml(state.dimension || '30x30')}m (${hallazgos.length} reg.)</div></div>
    </div>

    <div class="tip no-print">💡 Toca cualquier punto numerado en el plano (o una fila de la tabla) para abrir su fotografía y detalle en una ventana emergente.</div>

    ${modulosHtml}
  </div>

  <div id="modalBg" class="modal-bg" onclick="if(event.target===this) cerrarEvento();">
    <div class="modal-card">
      <div class="modal-top">
        <div>
          <div id="mTitulo" style="font-weight:800; font-size:16px;">Hallazgo</div>
          <div id="mSub" style="font-size:12px; color:#CBD5E1;"></div>
        </div>
        <button type="button" class="modal-close" onclick="cerrarEvento()">✕</button>
      </div>
      <div class="modal-body">
        <div class="modal-meta">
          <div><strong>Ubicación:</strong> <span id="mUbic"></span></div>
          <div id="mObsWrap" style="margin-top:4px;"><strong>Observación:</strong> <span id="mObs"></span></div>
        </div>
        <div id="mFotoWrap"></div>
      </div>
      <div class="modal-foot">
        <button type="button" id="btnPrev" class="btn-nav" onclick="navEvento(-1)">◀ Anterior</button>
        <span id="mContador" style="font-size:12.5px; font-weight:700; color:#64748B;"></span>
        <button type="button" id="btnNext" class="btn-nav" onclick="navEvento(1)">Siguiente ▶</button>
      </div>
    </div>
  </div>

  <script>
    var EVENTOS = ${dataJson};
    var idxActual = -1;
    function abrirEvento(idx) {
      var h = EVENTOS[idx];
      if (!h) return;
      idxActual = idx;
      document.getElementById('mTitulo').textContent = 'Evento #' + h.numero + ' • ' + h.subtipo;
      document.getElementById('mSub').textContent = 'Módulo ' + h.modulo + (h.tipo === 'rotura' ? ' • Rotura' : ' • Resto Náufrago');
      document.getElementById('mUbic').textContent = h.relinga;
      var obsWrap = document.getElementById('mObsWrap');
      if (h.obs) { obsWrap.style.display = 'block'; document.getElementById('mObs').textContent = h.obs; }
      else { obsWrap.style.display = 'none'; }
      var fotoWrap = document.getElementById('mFotoWrap');
      if (h.foto) {
        fotoWrap.innerHTML = '<img class="modal-img" src="' + h.foto + '" alt="Foto hallazgo #' + h.numero + '" />';
      } else {
        fotoWrap.innerHTML = '<div class="no-img">📷 Este evento no tiene fotografía adjunta.</div>';
      }
      document.getElementById('mContador').textContent = (idx + 1) + ' de ' + EVENTOS.length;
      document.getElementById('btnPrev').disabled = idx <= 0;
      document.getElementById('btnNext').disabled = idx >= EVENTOS.length - 1;
      document.getElementById('modalBg').classList.add('open');
    }
    function navEvento(d) {
      var n = idxActual + d;
      if (n >= 0 && n < EVENTOS.length) abrirEvento(n);
    }
    function cerrarEvento() {
      document.getElementById('modalBg').classList.remove('open');
    }
    document.addEventListener('keydown', function(e) {
      if (!document.getElementById('modalBg').classList.contains('open')) return;
      if (e.key === 'Escape') cerrarEvento();
      if (e.key === 'ArrowLeft') navEvento(-1);
      if (e.key === 'ArrowRight') navEvento(1);
    });
  <${'/'}script>
</body>
</html>`;

  if (ultimoInteractivo && ultimoInteractivo.url) URL.revokeObjectURL(ultimoInteractivo.url);
  const blob = new Blob([htmlFinal], { type: 'text/html;charset=utf-8' });
  const nombre = `Informe_Interactivo_${(state.centro || 'Centro').replace(/\s+/g, '_')}.html`;
  ultimoInteractivo = { blob, nombre, url: URL.createObjectURL(blob) };

  document.getElementById('intNombreArchivo').textContent = nombre;
  document.getElementById('intEstadoMsg').classList.add('hidden');
  document.getElementById('modalInteractivoBg').classList.add('open');
}

function descargarInteractivoActual() {
  if (!ultimoInteractivo) return;
  const a = document.createElement('a');
  a.href = ultimoInteractivo.url;
  a.download = ultimoInteractivo.nombre;
  document.body.appendChild(a);
  a.click();
  a.remove();
  const msg = document.getElementById('intEstadoMsg');
  msg.textContent = '✅ Informe interactivo guardado en tu carpeta de Descargas.';
  msg.classList.remove('hidden');
}

async function compartirInteractivoActual() {
  if (!ultimoInteractivo) return;
  const msg = document.getElementById('intEstadoMsg');
  try {
    const file = new File([ultimoInteractivo.blob], ultimoInteractivo.nombre, { type: 'text/html' });
    if (navigator.canShare && navigator.canShare({ files: [file] })) {
      await navigator.share({ files: [file], title: ultimoInteractivo.nombre });
      return;
    }
  } catch (e) {
    if (e && e.name === 'AbortError') return;
  }
  msg.textContent = 'ℹ️ Si tu navegador bloquea compartir archivos .html directo, usa "Guardar / Descargar" y envíalo como documento.';
  msg.classList.remove('hidden');
}

function verInteractivoActual() {
  if (ultimoInteractivo) window.open(ultimoInteractivo.url, '_blank');
}

function cerrarModalInteractivo() {
  document.getElementById('modalInteractivoBg').classList.remove('open');
}
// FIN_INTERACTIVO
