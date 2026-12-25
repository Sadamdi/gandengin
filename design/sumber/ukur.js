// Mengukur tiap .layar menjadi daftar kotak, bentuk, dan teks untuk FigCraft.
const hex = c => { const m = c.match(/[\d.]+/g); if (!m) return null; const a = m.length > 3 ? +m[3] : 1; if (!a) return null;
  const h = v => Math.round(v).toString(16).padStart(2, '0'); return '#' + h(+m[0]) + h(+m[1]) + h(+m[2]) + (a < 1 ? h(a * 255) : ''); };
const r2 = v => Math.round(v * 100) / 100;
function ukur(layar) {
  const O = layar.getBoundingClientRect(), out = [], tekan = [];
  const taruh = (t, x, y, w, h, s) => out.push({t, x: r2(x - O.left), y: r2(y - O.top), w: r2(w), h: r2(h), ...s});
  function bentuk(e, op) {
    const m = e.getScreenCTM(), g = getComputedStyle(e), s = Math.hypot(m.a, m.b), b = e.getBBox(), n = e.tagName.toLowerCase();
    const gaya = {fill: g.fill === 'none' ? null : hex(g.fill), stroke: g.stroke === 'none' ? null : hex(g.stroke), sw: r2(parseFloat(g.strokeWidth) * s), cap: g.strokeLinecap, op: op * +g.opacity};
    const x = m.e + b.x * s, y = m.f + b.y * s;
    if (n === 'path') out.push({t: 'p', d: e.getAttribute('d'), x: r2(x - O.left - b.x), y: r2(y - O.top - b.y), w: r2(b.width * s), h: r2(b.height * s), ...gaya});
    else taruh(n === 'rect' ? 'k' : 'o', x, y, b.width * s, b.height * s, {...gaya, r: n === 'rect' ? r2((+e.getAttribute('rx') || 0) * s) : 0});
  }
  function teks(node, el, op) {
    const g = getComputedStyle(el), baris = []; let m; const re = /\S+/g;
    while ((m = re.exec(node.data))) {
      const rg = document.createRange(); rg.setStart(node, m.index); rg.setEnd(node, m.index + m[0].length);
      const q = rg.getClientRects()[0]; if (!q) continue; const a = baris[baris.length - 1];
      if (a && Math.abs(a.y - q.top) < 3) { a.s += ' ' + m[0]; a.r = q.right; } else baris.push({s: m[0], x: q.left, y: q.top, r: q.right, h: q.height});
    }
    for (const l of baris) taruh('t', l.x, l.y, l.r - l.x, l.h, {s: l.s, size: parseFloat(g.fontSize), weight: +g.fontWeight, font: g.fontFamily.split(',')[0].replace(/"/g, ''), fill: hex(g.color), op, ls: parseFloat(g.letterSpacing) || 0});
  }
  function elemen(e, op) {
    const g = getComputedStyle(e), q = e.getBoundingClientRect(); op *= +g.opacity;
    if (e.tagName.toLowerCase() === 'svg') { e.querySelectorAll('path,rect,circle,ellipse').forEach(x => bentuk(x, op)); return; }
    if (e.dataset.ke) tekan.push({ke: e.dataset.ke, geser: +(e.dataset.geser || 0), x: r2(q.left - O.left), y: r2(q.top - O.top), w: r2(q.width), h: r2(q.height)});
    if (g.display === 'inline') { const f = hex(g.backgroundColor); if (f) for (const k of e.getClientRects()) taruh('k', k.left - 2, k.top, k.width + 4, k.height, {fill: f, r: 5, op}); }
    else if (e !== layar && q.width && q.height) {
      const fill = hex(g.backgroundColor), atas = parseFloat(g.borderTopWidth), kiri = parseFloat(g.borderLeftWidth), bawah = parseFloat(g.borderBottomWidth);
      const r = ['borderTopLeftRadius', 'borderTopRightRadius', 'borderBottomRightRadius', 'borderBottomLeftRadius'].map(k => Math.min(parseFloat(g[k]) || 0, q.width / 2, q.height / 2));
      const semua = atas && kiri, bayang = g.boxShadow !== 'none', i = semua ? atas / 2 : 0;
      if (fill || semua) taruh('k', q.left + i, q.top + i, q.width - 2 * i, q.height - 2 * i, {fill, r, stroke: semua ? hex(g.borderTopColor) : null, sw: atas, op, bayang});
      if (!semua && atas) taruh('k', q.left, q.top, q.width, atas, {fill: hex(g.borderTopColor), op});
      if (!semua && bawah) taruh('k', q.left, q.bottom - bawah, q.width, bawah, {fill: hex(g.borderBottomColor), op});
      if (e.scrollWidth > e.clientWidth + 1 && !['nowrap'].includes(g.whiteSpace)) luber.push(layar.dataset.nama + ': ' + e.textContent.slice(0, 40));
    }
    for (const c of e.childNodes) { if (c.nodeType === 1) elemen(c, op); else if (c.nodeType === 3 && c.data.trim()) teks(c, e, op); }
  }
  const luber = []; elemen(layar, 1);
  return {nama: layar.dataset.nama, gelap: +layar.dataset.gelap, fill: hex(getComputedStyle(layar).backgroundColor), isi: out, tekan, luber};
}
[...document.querySelectorAll('.layar')].map(ukur)
