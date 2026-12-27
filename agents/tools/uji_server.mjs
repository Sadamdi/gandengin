// Memeriksa server yang sedang berjalan memakai dua akun coba, lalu menghapus keduanya.
//
//   node agents/tools/uji_server.mjs https://alamat-api/api/v1
//   node agents/tools/uji_server.mjs https://alamat-api/api/v1 --agent    termasuk satu tugas AI
//
// Pembuatan akun coba dibatasi per jaringan, jadi jangan dijalankan berulang-ulang.
const [dasar, ...pilihan] = process.argv.slice(2);
if (!dasar) {
  console.error('Pakai: node agents/tools/uji_server.mjs <alamat API sampai /api/v1> [--agent]');
  process.exit(2);
}

const klien = (token) => async (method, alamat, isi) => {
  const res = await fetch(dasar + alamat, {
    method,
    headers: {
      ...(isi !== undefined && { 'content-type': 'application/json' }),
      ...(token && { authorization: `Bearer ${token}` }),
    },
    body: typeof isi === 'string' || isi === undefined ? isi : JSON.stringify(isi),
  });
  return { status: res.status, ...(await res.json().catch(() => ({}))) };
};

let gagal = 0;
function cek(nama, lulus, jawaban) {
  if (!lulus) gagal++;
  console.log(`${lulus ? 'ok    ' : 'GAGAL '}${nama}${lulus ? '' : `  ${JSON.stringify(jawaban).slice(0, 200)}`}`);
}

const tamu = klien();
let r = await tamu('GET', '/health');
cek('server hidup', r.status === 200, r);
r = await tamu('GET', '/me');
cek('tanpa token ditolak', r.status === 401, r);
r = await tamu('GET', '/programs?q=dapur');
cek('pencarian program', r.status === 200 && Array.isArray(r.data?.items), r);

const akun = [];
try {
  for (const name of ['Uji Satu', 'Uji Dua']) {
    r = await tamu('POST', '/auth/guest', { name });
    cek(`akun coba ${name}`, r.status === 201, r);
    if (r.data?.token) akun.push(klien(r.data.token));
  }
  const [satu, dua] = akun;
  if (satu && dua) {
    const komisi = { programName: 'Uji', amount: 1000, status: 'paid', earnedOn: '2026-12-01' };
    r = await satu('POST', '/commissions', komisi);
    cek('mencatat komisi', r.status === 201, r);
    const id = r.data?.id;
    r = await dua('PATCH', `/commissions/${id}`, komisi);
    cek('komisi orang lain tidak bisa diubah', r.status === 404, r);
    r = await dua('DELETE', `/commissions/${id}`);
    cek('komisi orang lain tidak bisa dihapus', r.status === 404, r);
    r = await dua('GET', '/commissions');
    cek('komisi orang lain tidak terlihat', r.status === 200 && r.data.items.length === 0, r);
    r = await satu('POST', '/commissions', '{"rusak":');
    cek('JSON rusak dijawab 400', r.status === 400, r);
    r = await satu('POST', '/commissions', { ...komisi, amount: -5 });
    cek('nilai salah dijawab 400', r.status === 400, r);

    if (pilihan.includes('--agent')) {
      const mulai = Date.now();
      r = await satu('POST', '/runs', { kind: 'find_programs', niche: 'alat masak untuk anak kos' });
      cek('tugas agent diterima', r.status === 202, r);
      const tugas = r.data?.id;
      while (tugas && r.data?.status === 'running' && Date.now() - mulai < 130_000) {
        await new Promise((lanjut) => setTimeout(lanjut, 1500));
        r = await satu('GET', `/runs/${tugas}`);
      }
      cek(`tugas agent selesai, ${((Date.now() - mulai) / 1000).toFixed(1)} detik`, r.data?.status === 'succeeded', r);
      r = await dua('GET', `/runs/${tugas}`);
      cek('tugas orang lain tidak terlihat', r.status === 404, r);
    }
  }
} finally {
  for (const k of akun) {
    r = await k('DELETE', '/me');
    cek('akun coba dihapus', r.status === 200, r);
  }
}
console.log(gagal ? `${gagal} gagal` : 'Semua lulus');
process.exitCode = gagal ? 1 : 0;
