let logoEmpresaDataUrl = null;
let ultimoPdf = null;

(function precargarLogoOpcional() {
  const img = new Image();
  img.onload = () => {
    try {
      const c = document.createElement('canvas');
      c.width = img.width; c.height = img.height;
      c.getContext('2d').drawImage(img, 0, 0);
      logoEmpresaDataUrl = c.toDataURL('image/png');
    } catch (_) {}
  };
  img.src = './logo-empresa.png';
})();

function dibujarLogoEmpresaPDF(doc, x, y) {
  if (logoEmpresaDataUrl) {
    doc.addImage(logoEmpresaDataUrl, 'PNG', x, y, 36, 12, undefined, 'FAST');
    return;
  }
  doc.setFillColor(11, 37, 69);
  doc.roundedRect(x, y, 10.5, 10.5, 2.2, 2.2, 'F');
  doc.setFillColor(217, 79, 61);
  doc.rect(x, y, 1.5, 10.5, 'F');
  doc.setTextColor(255, 255, 255);
  doc.setFont('helvetica', 'bold'); doc.setFontSize(7.5);
  doc.text('SA', x + 6, y + 6.5, { align: 'center' });

  doc.setTextColor(11, 37, 69);
  doc.setFont('helvetica', 'bold'); doc.setFontSize(11);
  doc.text('SALMONES', x + 13, y + 4.8);
  doc.setTextColor(217, 79, 61);
  doc.setFontSize(12.5);
  doc.text('AYSEN', x + 13, y + 9.6);
}

function generarPDF() {
  if (!window.jspdf) { alert('Abre la app 1 vez con internet para que quede guardado el generador de PDF.'); return; }
  const { jsPDF } = window.jspdf;
  const doc = new jsPDF({ orientation: 'p', unit: 'mm', format: 'a4' });
  const ahora = new Date();
  const p2 = n => String(n).padStart(2, '0');
  const fecha = `${p2(ahora.getDate())}/${p2(ahora.getMonth()+1)}/${ahora.getFullYear()}`;

  const NAVY = [11, 37, 69], CORAL = [217, 79, 61], TEAL = [29, 91, 121];
  const MIST = [244, 247, 250], INK = [30, 41, 59], MUTED = [100, 116, 139], LINE = [216, 224, 234];

  doc.setFillColor(...NAVY); doc.rect(0, 0, 210, 3.2, 'F');
  doc.setFillColor(...CORAL); doc.rect(0, 3.2, 210, 0.8, 'F');
  dibujarLogoEmpresaPDF(doc, 12, 9);

  doc.setTextColor(...CORAL); doc.setFont('helvetica', 'bold'); doc.setFontSize(7.5);
  doc.text('CONTROL DE REDES', 198, 12.5, { align: 'right' });
  doc.setTextColor(...NAVY); doc.setFontSize(14.5);
  doc.text('INFORME DE INSPECCION', 198, 18.5, { align: 'right' });
  doc.setTextColor(...MUTED); doc.setFont('helvetica', 'normal'); doc.setFontSize(9);
  doc.text('Inspeccion Tecnica de Redes Loberas y Relingas', 198, 23.2, { align: 'right' });

  doc.setDrawColor(...LINE); doc.setLineWidth(0.35); doc.line(12, 26.5, 198, 26.5);

  const cardY = 29.5, cardH = 14.5;
  const fichas = [
    { w: 50, lbl: 'CENTRO DE CULTIVO', val: state.centro || '-' },
    { w: 52, lbl: 'PILOTO RESPONSABLE', val: state.piloto || '-' },
    { w: 34, lbl: 'FECHA', val: fecha },
    { w: 44, lbl: 'MODULOS / EVENTOS', val: `${state.modulos.map(m=>m.codigo).join(' y ')}  (${state.hallazgos.length} reg.)` }
  ];
  let fx = 12;
  fichas.forEach(f => {
    doc.setFillColor(...MIST); doc.setDrawColor(...LINE); doc.setLineWidth(0.25);
    doc.roundedRect(fx, cardY, f.w, cardH, 1.5, 1.5, 'FD');
    doc.setFillColor(...CORAL); doc.rect(fx, cardY + 2, 0.9, cardH - 4, 'F');
    doc.setTextColor(...MUTED); doc.setFont('helvetica', 'bold'); doc.setFontSize(6.4);
    doc.text(f.lbl, fx + 3.2, cardY + 4.8);
    doc.setTextColor(...INK); doc.setFont('helvetica', 'bold'); doc.setFontSize(9.2);
    doc.text(doc.splitTextToSize(f.val, f.w - 5)[0], fx + 3.2, cardY + 10.8);
    fx += f.w + 2;
  });

  const linksPendientes = [], textLinks = [], modPageMap = {};
  let y = 51;

  const dibujarTablaModulo = (lista, tituloTabla) => {
    if (y + 18 > 278) { doc.addPage(); y = 16; }
    doc.setTextColor(...NAVY); doc.setFont('helvetica', 'bold'); doc.setFontSize(10);
    doc.text(tituloTabla, 12, y);
    doc.setFillColor(...CORAL); doc.rect(12, y + 1.4, 18, 0.6, 'F');
    y += 4.8;

    if (lista.length === 0) {
      doc.setFillColor(240, 253, 244); doc.setDrawColor(187, 247, 208); doc.setLineWidth(0.25);
      doc.roundedRect(12, y, 186, 9, 1.5, 1.5, 'FD');
      doc.setFont('helvetica', 'normal'); doc.setFontSize(8.5); doc.setTextColor(22, 101, 52);
      doc.text('Sin novedades: red integra, sin roturas ni restos naufragos registrados en este modulo.', 16, y + 5.8);
      y += 14; return;
    }

    const cols = [12, 23, 95, 125, 171, 198];
    const drawHeader = py => {
      doc.setFillColor(...NAVY); doc.rect(12, py, 186, 7.2, 'F');
      doc.setTextColor(255, 255, 255); doc.setFont('helvetica', 'bold'); doc.setFontSize(7.5);
      ['N°', 'JAULA / UBICACION', 'HALLAZGO', 'OBSERVACION', 'EVIDENCIA'].forEach((t, i) => {
        if (i === 0) doc.text(t, 17.5, py + 4.8, { align: 'center' });
        else doc.text(t, cols[i] + 2, py + 4.8);
      });
    };
    drawHeader(y); y += 7.2;

    lista.forEach((h, rIdx) => {
      const ubic = es30() ? h.relinga : `${CARAS.find(c=>c.id===h.cara).corta} - ${h.relinga}`;
      const lUbic = doc.splitTextToSize(ubic, 68), lObs = doc.splitTextToSize(h.obs || '-', 42);
      const rowH = Math.max(7.2, Math.max(lUbic.length, lObs.length) * 3.8 + 3);
      if (y + rowH > 278) { doc.addPage(); y = 16; drawHeader(y); y += 7.2; }

      const curPage = doc.internal.getCurrentPageInfo().pageNumber;
      if (rIdx % 2 === 1) { doc.setFillColor(...MIST); doc.rect(12, y, 186, rowH, 'F'); }
      doc.setDrawColor(...LINE); doc.setLineWidth(0.2); doc.line(12, y + rowH, 198, y + rowH);

      const colDot = h.tipo === 'rotura' ? [200, 62, 55] : [217, 119, 6];
      doc.setFillColor(...colDot); doc.circle(17.5, y + rowH / 2, 2.3, 'F');
      doc.setTextColor(255, 255, 255); doc.setFont('helvetica', 'bold'); doc.setFontSize(7);
      doc.text(String(h.numero), 17.5, y + rowH / 2 + 0.8, { align: 'center' });

      doc.setTextColor(...INK); doc.setFont('helvetica', 'normal'); doc.setFontSize(8); doc.text(lUbic, cols[1] + 2, y + 4.5);
      doc.setFont('helvetica', 'bold'); doc.text(h.subtipo, cols[2] + 2, y + 4.5);
      doc.setFont('helvetica', 'normal'); doc.setTextColor(...MUTED); doc.text(lObs, cols[3] + 2, y + 4.5);

      if (h.foto) textLinks.push({ page: curPage, x: cols[4] + 2, y: y + 4.5, num: h.numero });
      else { doc.setTextColor(148, 163, 184); doc.text('Sin foto', cols[4] + 2, y + 4.5); }
      y += rowH;
    });
    y += 8;
  };

  if (es30()) {
    state.modulos.forEach((mod, idx) => {
      if (idx > 0 && (y + 115 > 278 || y > 130)) { doc.addPage(); y = 16; }
      const curPage = doc.internal.getCurrentPageInfo().pageNumber;
      modPageMap[mod.codigo] = curPage;

      doc.setFillColor(...NAVY); doc.roundedRect(12, y - 3.8, 25, 6, 1.2, 1.2, 'F');
      doc.setTextColor(255, 255, 255); doc.setFont('helvetica', 'bold'); doc.setFontSize(8.2);
      doc.text(`MODULO ${mod.codigo}`, 24.5, y + 0.2, { align: 'center' });
      doc.setTextColor(...INK); doc.setFontSize(9.5); doc.text(`Jaulas ${mod.inicio} al ${mod.codigo + mod.cantidad}`, 40, y + 0.2);
      y += 4.5;

      const secs = mod.secs, totalCols = secs * 5, lx = 12, lw = 24, gx = 36, gw = 162, gh = 76;
      const boxH = 5.5, gridY = y + boxH + 1.4, hPared = gh * (4/18), hFondo = gh * (10/18), secW = gw / secs;

      for (let i = 0; i < secs; i++) {
        const bx = gx + i * secW;
        doc.setFillColor(...MIST); doc.setDrawColor(...TEAL); doc.setLineWidth(0.3);
        doc.roundedRect(bx + 0.6, y, secW - 1.2, boxH, 0.8, 0.8, 'FD');
        doc.setTextColor(...NAVY); doc.setFont('helvetica', 'bold'); doc.setFontSize(7.2);
        doc.text(mod.impares[i] !== undefined ? String(mod.impares[i]) : '-', bx + secW/2, y + 3.9, { align: 'center' });

        const byBot = gridY + gh + 1.4;
        doc.setFillColor(...MIST); doc.setDrawColor(...TEAL);
        doc.roundedRect(bx + 0.6, byBot, secW - 1.2, boxH, 0.8, 0.8, 'FD');
        doc.text(mod.pares[i] !== undefined ? String(mod.pares[i]) : '-', bx + secW/2, byBot + 3.9, { align: 'center' });
      }

      doc.setFillColor(15, 76, 92);
      doc.roundedRect(lx + 1, gridY + hPared/2 - 4.5, lw - 3, 9, 1.5, 1.5, 'F');
      doc.roundedRect(lx + 1, gridY + hPared + hFondo + hPared/2 - 4.5, lw - 3, 9, 1.5, 1.5, 'F');
      doc.setTextColor(255, 255, 255); doc.setFontSize(6); doc.setFont('helvetica', 'bold');
      doc.text('PARED\n(LATERAL)', lx + lw/2 - 0.5, gridY + hPared/2 - 0.8, { align: 'center' });
      doc.text('PARED\n(LATERAL)', lx + lw/2 - 0.5, gridY + hPared + hFondo + hPared/2 - 0.8, { align: 'center' });

      doc.setDrawColor(180, 123, 0); doc.setFillColor(255, 255, 255); doc.setLineWidth(0.35);
      doc.roundedRect(lx + 1, gridY + hPared + hFondo/2 - 4.5, lw - 3, 9, 1.5, 1.5, 'FD');
      doc.setTextColor(140, 96, 0); doc.text('FONDO\nLOBERO', lx + lw/2 - 0.5, gridY + hPared + hFondo/2 - 0.8, { align: 'center' });

      doc.setFillColor(221, 243, 236); doc.rect(gx, gridY, gw, hPared, 'F');
      doc.setFillColor(253, 232, 166); doc.rect(gx, gridY + hPared, gw, hFondo, 'F');
      doc.setFillColor(221, 243, 236); doc.rect(gx, gridY + hPared + hFondo, gw, hPared, 'F');

      doc.setDrawColor(100, 116, 139); doc.setLineWidth(0.18);
      for (let c = 1; c < totalCols; c++) { if (c % 5 !== 0) doc.line(gx + gw*(c/totalCols), gridY, gx + gw*(c/totalCols), gridY + gh); }
      for (let r = 1; r < 18; r++) { if (r !== 4 && r !== 14) doc.line(gx, gridY + gh*(r/18), gx + gw, gridY + gh*(r/18)); }

      doc.setDrawColor(...INK); doc.setLineWidth(0.5);
      for (let s = 0; s <= secs; s++) doc.line(gx + gw*(s/secs), gridY, gx + gw*(s/secs), gridY + gh);
      [0, hPared, hPared + hFondo, gh].forEach(dy => doc.line(gx, gridY + dy, gx + gw, gridY + dy));

      doc.setFillColor(250, 204, 21); doc.setDrawColor(133, 77, 14); doc.setLineWidth(0.3);
      doc.rect(gx + gw*0.5 - 0.9, gridY, 1.8, gh, 'FD');

      const listaMod = state.hallazgos.filter(h => h.modulo === mod.codigo);
      listaMod.forEach(item => {
        const mx = gx + item.x * gw, my = gridY + item.y * gh;
        doc.setFillColor(...(item.tipo === 'rotura' ? [200, 62, 55] : [217, 119, 6]));
        doc.setDrawColor(255, 255, 255); doc.setLineWidth(0.45); doc.circle(mx, my, 2.7, 'FD');
        doc.setTextColor(255, 255, 255); doc.setFont('helvetica', 'bold'); doc.setFontSize(6.8);
        doc.text(String(item.numero), mx, my + 0.85, { align: 'center' });
        if (item.foto) linksPendientes.push({ page: curPage, x: mx - 3, y: my - 3, w: 6, h: 6, num: item.numero });
      });

      y = gridY + gh + boxH + 5;
      doc.setFillColor(200, 62, 55); doc.circle(13.5, y - 0.8, 1.3, 'F');
      doc.setTextColor(...MUTED); doc.setFont('helvetica', 'normal'); doc.setFontSize(7.5); doc.text('Rotura', 16.5, y);
      doc.setFillColor(217, 119, 6); doc.circle(31, y - 0.8, 1.3, 'F'); doc.text('Resto naufrago', 34, y);
      doc.setTextColor(...TEAL); doc.text('•  Haz clic en "Ver Foto" o en el numero del plano para abrir la fotografia.', 60, y);
      y += 6.5;

      dibujarTablaModulo(listaMod, `Detalle de Eventos — Modulo ${mod.codigo}`);
    });
  } else {
    const cw = 59, ch = 40;
    CARAS.forEach((c, idx) => {
      const col = idx % 3, row = Math.floor(idx / 3), cx = 12 + col * 63.5, cy = y + row * 48;
      doc.setTextColor(...NAVY); doc.setFont('helvetica', 'bold'); doc.setFontSize(8.5);
      doc.text(c.corta, cx + cw/2, cy - 1.5, { align: 'center' });
      doc.setDrawColor(...TEAL); doc.setLineWidth(0.4); doc.rect(cx, cy, cw, ch);
      state.hallazgos.filter(h => h.cara === c.id).forEach(item => {
        const mx = cx + item.x * cw, my = cy + item.y * ch;
        doc.setFillColor(...(item.tipo === 'rotura' ? [200, 62, 55] : [217, 119, 6])); doc.circle(mx, my, 2.3, 'F');
        doc.setTextColor(255, 255, 255); doc.setFontSize(6.5); doc.text(String(item.numero), mx, my + 0.8, { align: 'center' });
        if (item.foto) linksPendientes.push({ page: 1, x: mx - 2.5, y: my - 2.5, w: 5, h: 5, num: item.numero });
      });
    });
    y += 98;
    state.modulos.forEach(mod => { modPageMap[mod.codigo] = 1; dibujarTablaModulo(state.hallazgos.filter(h => h.modulo === mod.codigo), `Detalle de Eventos — Modulo ${mod.codigo}`); });
  }

  const conFotos = state.hallazgos.filter(h => h.foto), fotoPages = {};
  if (conFotos.length > 0) {
    doc.addPage();
    doc.setFillColor(...NAVY); doc.rect(0, 0, 210, 2.5, 'F'); doc.setFillColor(...CORAL); doc.rect(0, 2.5, 210, 0.6, 'F');
    let fy = 15;
    doc.setTextColor(...NAVY); doc.setFont('helvetica', 'bold'); doc.setFontSize(13.5); doc.text('Anexo Fotografico', 12, fy);
    doc.setFillColor(...CORAL); doc.rect(12, fy + 1.8, 22, 0.7, 'F'); fy += 8;

    conFotos.forEach(h => {
      if (fy + 94 > 280) { doc.addPage(); fy = 16; }
      fotoPages[h.numero] = doc.internal.getCurrentPageInfo().pageNumber;
      doc.setFillColor(...MIST); doc.setDrawColor(...LINE); doc.setLineWidth(0.3); doc.roundedRect(12, fy, 186, 89, 2, 2, 'FD');
      doc.setFillColor(...NAVY); doc.rect(12, fy, 186, 8.5, 'F');
      doc.setTextColor(255, 255, 255); doc.setFont('helvetica', 'bold'); doc.setFontSize(9.5);
      doc.text(`Foto #${h.numero}  •  ${h.subtipo}  (Modulo ${h.modulo})`, 16, fy + 5.7);
      doc.setTextColor(186, 230, 253); doc.setFont('helvetica', 'normal'); doc.setFontSize(8.2);
      doc.textWithLink(`Volver al Modulo ${h.modulo}`, 164, fy + 5.7, { pageNumber: modPageMap[h.modulo] || 1 });
      doc.setTextColor(...INK); doc.setFontSize(8.2);
      doc.text(`Ubicacion: ${h.relinga}${h.obs ? '   |   Obs: ' + h.obs : ''}`, 16, fy + 13.5);
      doc.addImage(h.foto, 'JPEG', 45, fy + 16, 120, 69, undefined, 'FAST');
      fy += 94;
    });
  }

  linksPendientes.forEach(lk => { if (fotoPages[lk.num]) { doc.setPage(lk.page); doc.link(lk.x, lk.y, lk.w, lk.h, { pageNumber: fotoPages[lk.num] }); } });
  textLinks.forEach(tl => {
    if (fotoPages[tl.num]) {
      doc.setPage(tl.page); const txt = `Ver Foto #${tl.num}`;
      doc.setTextColor(...TEAL); doc.setFont('helvetica', 'bold'); doc.setFontSize(7.8);
      doc.textWithLink(txt, tl.x, tl.y, { pageNumber: fotoPages[tl.num] });
      doc.setDrawColor(...TEAL); doc.setLineWidth(0.25); doc.line(tl.x, tl.y + 0.7, tl.x + doc.getTextWidth(txt), tl.y + 0.7);
    }
  });

  const totalPags = doc.internal.getNumberOfPages();
  for (let p = 1; p <= totalPags; p++) {
    doc.setPage(p); doc.setDrawColor(...LINE); doc.setLineWidth(0.25); doc.line(12, 285, 198, 285);
    doc.setTextColor(...MUTED); doc.setFont('helvetica', 'normal'); doc.setFontSize(7.2);
    doc.text('Salmones Aysen  •  Informe Tecnico de Inspeccion de Redes Loberas', 12, 289.5);
    doc.text(`Pagina ${p} de ${totalPags}`, 198, 289.5, { align: 'right' });
  }

  if (ultimoPdf && ultimoPdf.url) URL.revokeObjectURL(ultimoPdf.url);
  const blob = doc.output('blob');
  const nombre = `Informe_Lobera_${state.centro.replace(/\s+/g,'_')}.pdf`;
  ultimoPdf = { blob, nombre, url: URL.createObjectURL(blob) };

  document.getElementById('pdfNombreArchivo').textContent = nombre;
  document.getElementById('pdfEstadoMsg').classList.add('hidden');
  document.getElementById('modalPdfBg').classList.add('open');
}

function descargarPdfActual() {
  if (!ultimoPdf) return;
  const a = document.createElement('a');
  a.href = ultimoPdf.url; a.download = ultimoPdf.nombre;
  document.body.appendChild(a); a.click(); a.remove();
  const msg = document.getElementById('pdfEstadoMsg');
  msg.textContent = '✅ Archivo guardado en tu carpeta de Descargas.';
  msg.classList.remove('hidden');
}

async function compartirPdfActual() {
  if (!ultimoPdf) return;
  const msg = document.getElementById('pdfEstadoMsg');
  try {
    const file = new File([ultimoPdf.blob], ultimoPdf.nombre, { type: 'application/pdf' });
    if (navigator.canShare && navigator.canShare({ files: [file] })) { await navigator.share({ files: [file], title: ultimoPdf.nombre }); return; }
    if (navigator.share) { await navigator.share({ title: ultimoPdf.nombre, text: 'Informe de Inspección Red Lobera' }); return; }
  } catch (e) { if (e && e.name === 'AbortError') return; }
  msg.textContent = 'ℹ️ Tu navegador no permite compartir directo; usa "Guardar / Descargar PDF".';
  msg.classList.remove('hidden');
}

function verPdfActual() { if (ultimoPdf) window.open(ultimoPdf.url, '_blank'); }
function cerrarModalPdf() { document.getElementById('modalPdfBg').classList.remove('open'); }
