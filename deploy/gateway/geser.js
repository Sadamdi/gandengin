// Contoh kecil dari gerbang izin di aplikasi: lepas sebelum sampai cincin, kaitnya kembali.
const wadah = document.querySelector('.geser');
const kait = wadah.querySelector('input');
const kata = wadah.querySelector('.geser-kata');
const hasil = document.querySelector('.geser-hasil');
const awal = kata.textContent;

function atur() {
  const beres = kait.value >= 96;
  wadah.classList.toggle('beres', beres);
  kata.style.opacity = beres ? 1 : Math.max(0, 1 - kait.value / 45);
  kata.textContent = beres ? 'Izin tercatat' : awal;
  hasil.textContent = beres ? 'Begitu caranya. Di aplikasi, baru setelah ini suratnya diproses.' : '';
}

function lepas() {
  if (kait.value < 96) kait.value = 0;
  atur();
}

kait.addEventListener('input', atur);
kait.addEventListener('pointerup', lepas);
kait.addEventListener('blur', lepas);
