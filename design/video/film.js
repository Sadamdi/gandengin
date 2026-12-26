// Film ini fungsi murni dari waktu: gambar(t) selalu menghasilkan bingkai yang
// sama, jadi bisa dirender per potong lalu disambung.
const HIJAU = '#0B4B36', JINGGA = '#FF7A3D', KRIM = '#F3F6F1', TINTA = '#10241C', PUTIH = '#FFF6E9';
const $ = (id) => document.getElementById(id);
const W = innerWidth, H = innerHeight, tegak = H > W;

const jepit = (x, a = 0, b = 1) => Math.min(b, Math.max(a, x));
const maju = (t, mulai, lama) => jepit((t - mulai) / lama);
const keluar = (x) => 1 - (1 - x) ** 4;
const masuk = (x) => x ** 3;
const lentur = (x) => (x === 0 || x === 1 ? x : 1 + 2.7 * (x - 1) ** 3 + 1.7 * (x - 1) ** 2);
const campur = (a, b, x) => a + (b - a) * x;

// Ukuran untuk 1080 x 1920 dan 1920 x 1080.
const T = tegak
  ? { besar: 104, kiri: 72, atas: 128, lebar: 936, hp: 640, hpX: 220, hpY: 486 }
  : { besar: 112, kiri: 130, atas: 390, lebar: 900, hp: 448, hpX: 1240, hpY: 56 };
for (const [nama, nilai] of Object.entries(T)) document.documentElement.style.setProperty(`--${nama}`, `${nilai}px`);

// Potongan rekaman: [detik film, nomor bingkai rekaman]. Di antaranya lurus.
const KLIP = DATA.klip, AKHIR = DATA.akhir;
const KATA = [
  { mulai: 0.15, akhir: 2.35, warna: PUTIH, besar: true, baris: ['Kamu bikin', 'kontennya.', '*Siapa cari', '*brand-nya?'] },
  { mulai: 4.7, akhir: 8.2, warna: PUTIH, baris: ['Suruh agent', 'yang mencari.'] },
  { mulai: 8.4, akhir: 11.3, warna: PUTIH, baris: ['Lengkap dengan', 'alasannya.'] },
  { mulai: 11.7, akhir: 13.8, warna: TINTA, baris: ['Emailnya', 'tertahan.'] },
  { mulai: 14, akhir: 16.8, warna: TINTA, baris: ['Sampai kamu', 'geser.'], ganti: DATA.kunci, ke: PUTIH },
  { mulai: 17.2, akhir: 20.1, warna: TINTA, baris: ['Naskahnya', 'diperiksa.'] },
  { mulai: 20.25, akhir: 22.15, warna: TINTA, baris: ['Kamu betulkan', 'kalimatnya.'] },
  { mulai: 22.3, akhir: AKHIR - 0.1, warna: TINTA, baris: ['Baru kamu', 'rekam.'] },
];

// Latar berganti lewat lingkaran yang membesar, dari titik yang punya arti.
const tengahHp = [T.hpX + T.hp / 2, T.hpY + T.hp * 1.08];
const cincinGeser = [T.hpX + T.hp * 0.86, T.hpY + T.hp * 1.915];
const LATAR = [
  { mulai: -9, warna: HIJAU, dari: tengahHp },
  { mulai: 11.4, warna: JINGGA, dari: tengahHp },
  { mulai: DATA.kunci, warna: HIJAU, dari: cincinGeser },
  { mulai: 16.95, warna: KRIM, dari: tengahHp },
  { mulai: AKHIR, warna: HIJAU, dari: tengahHp },
];

const kata = KATA.map((k) => {
  const el = document.createElement('div');
  el.className = 'kata';
  let urut = 0;
  for (const baris of k.baris) {
    const b = el.appendChild(document.createElement('span'));
    b.className = 'baris';
    if (baris[0] === '*') b.style.color = JINGGA;
    for (const potong of baris.replace('*', '').split(/(?<= )/)) {
      const s = b.appendChild(document.createElement('span'));
      s.textContent = potong;
      s.urut = urut++;
    }
  }
  if (k.besar) Object.assign(el.style, tegak ? { top: '460px', fontSize: '146px' } : { top: '250px', fontSize: '138px', width: '1300px' });
  $('film').insertBefore(el, $('hp'));
  return { ...k, el, potong: [...el.querySelectorAll('.baris span')] };
});

const suasana = Object.fromEntries(Object.entries(DATA.maskot).map(([nama, isi]) => {
  const g = document.createElement('div');
  g.innerHTML = isi;
  $('maskot').append(g);
  return [nama, g];
}));
$('qr').firstChild.src = DATA.qr;
if (tegak) $('akhir').classList.add('tegak');

function latar(t) {
  let i = LATAR.findLastIndex((l) => t >= l.mulai);
  const kini = LATAR[i], x = maju(t, kini.mulai, 0.7);
  $('dasar').style.background = LATAR[Math.max(0, i - 1)].warna;
  const c = $('lingkaran');
  c.setAttribute('cx', kini.dari[0]);
  c.setAttribute('cy', kini.dari[1]);
  c.setAttribute('r', campur(0, Math.hypot(W, H), i === 0 ? 1 : x < 1 ? 1 - (1 - x) ** 2.2 : 1));
  c.setAttribute('fill', kini.warna);
}

function tulisan(t) {
  for (const k of kata) {
    const tampil = t >= k.mulai && t <= k.akhir;
    k.el.style.display = tampil ? '' : 'none';
    if (!tampil) continue;
    k.el.style.color = k.ganti && t > k.ganti + 0.12 ? k.ke : k.warna;
    for (const s of k.potong) {
      const naik = keluar(maju(t, k.mulai + s.urut * 0.07, 0.5));
      const pergi = masuk(maju(t, k.akhir - 0.28, 0.28));
      s.style.transform = `translateY(${115 * (1 - naik) - 115 * pergi}%)`;
    }
  }
}

function logo(t) {
  const el = $('logo'), akhir = t > AKHIR - 1;
  const mulai = akhir ? AKHIR + 0.2 : 2.4;
  const tampil = akhir ? t >= mulai : t >= mulai && t < 4.75;
  el.style.display = tampil ? '' : 'none';
  if (!tampil) return;
  const p = maju(t, mulai, 0.95), pergi = akhir ? 0 : masuk(maju(t, 4.4, 0.35));
  const besar = akhir ? (tegak ? 260 : 220) : tegak ? 560 : 520;
  const x = akhir ? (tegak ? W / 2 : 366) : W / 2, y = akhir ? (tegak ? 430 : 320) : H / 2 - 40;
  // Badan logo tidak tepat di tengah kotaknya, jadi digeser setengah unit.
  Object.assign(el.style, { width: `${besar}px`, left: `${x - besar * 0.48}px`, top: `${y - besar / 2}px`, transform: `scale(${1 - pergi}) rotate(${-40 * pergi}deg)` });
  const cincin = keluar(jepit(p / 0.5)), kait = lentur(jepit((p - 0.35) / 0.65));
  // Begitu utuh, cincin digambar tanpa putus supaya sambungannya tidak terlihat.
  $('cincin').setAttribute('stroke-dasharray', cincin < 1 ? `${cincin} 1` : 'none');
  $('kait').setAttribute('transform', `translate(0 ${-90 * (1 - kait)})`);
  $('kait').style.opacity = p > 0.35 ? 1 : 0;
  $('celah').setAttribute('stroke', HIJAU);
  $('silang').innerHTML = kait > 0.9 ? DATA.silang : '';
}

function lompat(x) {
  if (x <= 0 || x >= 1) return [0, 1];
  if (x < 0.2) return [0, 1 - 0.12 * Math.sin((x / 0.2) * (Math.PI / 2))];
  if (x < 0.65) {
    const u = (x - 0.2) / 0.45;
    return [26 * Math.sin(u * Math.PI), 0.88 + 0.12 * u + 0.06 * Math.sin(u * Math.PI)];
  }
  const s = (x - 0.65) / 0.35;
  return [0, 1 - 0.14 * Math.sin(s * 2 * Math.PI) * (1 - s)];
}

// Maskot menemani: bingung di awal, bekerja, menunggu, lalu senang.
function maskot(t) {
  const el = $('maskot');
  const b = [
    { a: 0.5, z: 2.45, s: 'bingung', x: tegak ? 700 : 1500, y: tegak ? 1500 : 760, u: tegak ? 420 : 420 },
    { a: AKHIR + 0.6, z: 99, s: 'selesai', x: tegak ? W / 2 : 1700, y: tegak ? 1640 : 760, u: tegak ? 380 : 300, lompat: [AKHIR + 1.1, AKHIR + 2.6] },
  ].find((m) => t >= m.a && t < m.z);
  el.style.display = b ? '' : 'none';
  if (!b) return;
  for (const [nama, g] of Object.entries(suasana)) g.style.display = nama === b.s ? '' : 'none';
  const datang = lentur(maju(t, b.a, 0.55)), pergi = masuk(maju(t, b.z - 0.25, 0.25));
  const mulai = b.lompat?.findLast((l) => t >= l) ?? 99;
  const [tinggi, lurus] = lompat(maju(t, mulai, 0.76));
  const miring = b.s === 'bingung' ? 5 * Math.sin((t - b.a) * 3) : 0;
  Object.assign(el.style, {
    width: `${b.u}px`, left: `${b.x - b.u / 2}px`, top: `${b.y - b.u / 2}px`, transformOrigin: '48% 90%',
    transform: `translateY(${(1 - datang + pergi) * 520 - (tinggi * b.u) / 200}px) rotate(${miring}deg) scale(${2 - lurus}, ${lurus})`,
  });
}

function bingkai(t) {
  const k = KLIP.findLast((k) => t >= k.titik[0][0]) ?? KLIP[0];
  const i = Math.max(0, k.titik.findLastIndex(([d]) => t >= d));
  const [d0, f0] = k.titik[i], [d1, f1] = k.titik[i + 1] ?? [d0 + 1, f0];
  return [k, Math.round(campur(f0, f1, jepit((t - d0) / (d1 - d0))))];
}

let terpasang = '';
async function hp(t) {
  const el = $('hp'), tampil = t > 4.45 && t < AKHIR + 0.4;
  el.style.display = tampil ? '' : 'none';
  if (!tampil) return;
  const datang = keluar(maju(t, 4.5, 0.9)), pergi = masuk(maju(t, AKHIR - 0.05, 0.4));
  // Setiap ganti cerita, HP berputar tipis seperti dibalik ke sisi berikutnya.
  let putar = 24 * (1 - datang);
  for (const batas of [11.5, 17]) {
    const x = t - batas;
    if (x > -0.3 && x < 0) putar = -78 * masuk((x + 0.3) / 0.3);
    if (x >= 0 && x < 0.6) putar = 78 * (1 - keluar(x / 0.6));
  }
  const apung = Math.sin(t * 1.3) * 5;
  Object.assign(el.style, {
    left: `${T.hpX}px`, top: `${T.hpY}px`,
    transform: `perspective(2400px) translateY(${(1 - datang) * 1500 + pergi * 1700 + apung}px) rotateY(${putar}deg)`,
  });
  const [k, f] = bingkai(t);
  const alamat = `${DATA.rekaman}/${k.nama}/${String(f).padStart(4, '0')}.png`;
  if (alamat !== terpasang) {
    $('layar').src = terpasang = alamat;
    await $('layar').decode();
  }
  const gelap = k.gelap?.some(([a, z]) => f >= a && f < z);
  $('bilah').style.color = gelap ? PUTIH : TINTA;
  const s = k.sentuh.find(([n]) => n === f);
  $('jari').style.display = s ? '' : 'none';
  if (s) Object.assign($('jari').style, { left: `${(s[1] / 390) * 100}%`, top: `${(s[2] / 844) * 100}%` });
}

function akhir(t) {
  $('akhir').style.display = t >= AKHIR + 0.3 ? '' : 'none';
  if (t < AKHIR + 0.3) return;
  const a = keluar(maju(t, AKHIR + 0.8, 0.6)), b = lentur(maju(t, AKHIR + 1.2, 0.55));
  if (tegak) $('akhir').style.paddingTop = '210px'; else Object.assign($('akhir').style, { justifyContent: 'start', padding: '100px 0 0 300px', gap: '150px' });
  $('tulisan').style.cssText = `opacity:${a};transform:translateY(${60 * (1 - a)}px)`;
  $('qr').style.transform = `scale(${b})`;
}

window.gambar = async (t) => {
  latar(t);
  tulisan(t);
  logo(t);
  maskot(t);
  akhir(t);
  await hp(t);
};
