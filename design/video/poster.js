// Poster enam setengah detik yang bisa diulang: persetujuan digeser, Kait melompat.
const klip = DATA.klip.find((k) => k.nama === 'setuju');
const layar = document.querySelector('.hp img'), kait = document.querySelector('.kait');
const jari = document.createElement('div');
jari.style.cssText = 'position:absolute;width:15%;aspect-ratio:1;border-radius:50%;background:#10241C55;border:3px solid #FFFFFFAA;transform:translate(-50%,-50%)';
const lama = layar.cloneNode();
lama.style.cssText = 'position:absolute;inset:0';
layar.parentNode.append(lama, jari);
kait.style.transformOrigin = '48% 88%';

const alamat = (f) => `${DATA.rekaman}/setuju/${String(f).padStart(4, '0')}.png`;
const TITIK = DATA.poster;

window.gambar = async (t) => {
  const i = TITIK.findLastIndex(([d]) => t >= d);
  const [d0, f0] = TITIK[i], [d1, f1] = TITIK[i + 1] ?? [d0 + 1, f0];
  const f = Math.round(f0 + ((f1 - f0) * (t - d0)) / (d1 - d0));
  layar.src = alamat(f);
  // Setengah detik terakhir memudar ke bingkai pertama supaya sambungannya halus.
  lama.src = alamat(TITIK[0][1]);
  lama.style.opacity = Math.max(0, (t - 6) / 0.5);
  await Promise.all([layar.decode(), lama.decode()]);
  const s = klip.sentuh.find(([n]) => n === f);
  jari.style.display = s ? '' : 'none';
  if (s) Object.assign(jari.style, { left: `${(s[1] / 390) * 100}%`, top: `${(s[2] / 844) * 100}%` });
  const x = (t - DATA.posterLompat) / 0.8;
  const tinggi = x > 0 && x < 1 ? Math.sin(x * Math.PI) * 26 : 0;
  kait.style.transform = `translateY(${-tinggi}px) rotate(${3 * Math.sin((t * 4 * Math.PI) / 6.5)}deg)`;
};
