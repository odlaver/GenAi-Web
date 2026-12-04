# ORI

Situs katalog sneaker dan streetwear. Tiap produk bisa dilihat dalam 3D, dicek keasliannya lewat ID produk, lalu dimasukkan ke keranjang. Ini prototipe tugas kuliah, jadi harga, ID produk, verifikasi, dan pesanan semuanya simulasi.

Versi live: <https://ori.kalri.fun>, jalan di VPS dengan Docker dan nginx.

Dibuat oleh Raid Fadhil Khairi (2417052004) dan R. Revaldo Vabiansyah (2417052021).

## Jalankan dengan Docker

Yang perlu ada: Docker dan Docker Compose.

```bash
cp .env.example .env            # lalu isi POSTGRES_PASSWORD dan ORI_API_PASSWORD
docker compose up -d --build    # build image, lalu nyalakan app dan db
docker compose ps               # tunggu sampai keduanya (healthy)
```

Setelah itu buka <http://127.0.0.1:4173>.

Password boleh apa saja, asal huruf dan angka saja, misalnya hasil `openssl rand -hex 24`. Kalau salah satu masih kosong, compose tidak mau jalan.

### Isinya

- `app`: dibangun dari `Dockerfile`. Kode di-build dengan Vite, lalu disajikan `vite preview` di port 4173, termasuk route `/api/*`.
- `db`: PostgreSQL 16. Saat pertama kali nyala, tabel, data produk, dan data demo dibuat otomatis dari `db/*.sql`. Datanya disimpan di volume `pgdata`.

Port 4173 hanya dibuka ke `127.0.0.1`. Database tidak punya port ke luar, jadi cuma bisa diakses app lewat jaringan internal compose.

### Perintah lain

| Keperluan | Perintah |
|---|---|
| Lihat log | `docker compose logs -f app` |
| Masuk ke database | `docker compose exec db psql -U ori -d ori` |
| Update setelah ganti kode | `git pull && docker compose up -d --build` |
| Matikan | `docker compose down` |
| Matikan dan hapus data | `docker compose down -v` |

### Akun admin

```bash
docker compose exec \
  -e DATABASE_URL="postgresql://ori:<POSTGRES_PASSWORD>@db:5432/ori?sslmode=disable" \
  app node scripts/db.mjs admin
```

Email dan password admin diambil dari `ADMIN_EMAIL` dan `ADMIN_PASSWORD` di `.env`.

## Jalankan tanpa Docker

```bash
npm ci
npm run dev        # http://localhost:5173
```

Tanpa `DATABASE_URL`, situs tetap jalan dalam mode lokal tanpa database. Kalau mau pakai database sendiri, salin `.env.example` ke `.env.local`, isi `DATABASE_URL`, lalu jalankan `npm run db:setup`. Detailnya ada di [`docs/BACKEND.md`](docs/BACKEND.md).

## Kode untuk coba verifikasi

| Asli | Palsu |
|---|---|
| `ORI-NK-AF1-001`, `ORI-AD-SMB-001`, `ORI-NB-550-001` | `ORI-XXXX-999` |

## Model 3D

Semua sepatu, hoodie, dan kaos dibuat dari kode, bukan dari file 3D.

- `src/three/shoe.js` menyusun sepatu: bentuk dasar, panel, jahitan, tali, sol, dan logo.
- `src/three/models.js` berisi bentuk sembilan model sepatu.
- `src/three/apparel.js` untuk hoodie dan kaos.
- `src/three/textures.js` membuat tekstur kulit, suede, kanvas, rajut, dan mesh.

Tampilan tiap produk diatur lewat `model3D` di `src/data/products.json`: nama model beserta warnanya, path file `.glb`, atau `null` kalau cukup foto.

## Foto produk

Foto di `public/img/products/` dan `public/og.webp` dirender dari model 3D yang sama. Setelah mengubah model atau warna, jalankan `npm run dev`, buka `/render.html`, lalu klik **Download all**. Tambahkan `?only=ORI-NK-AF1-001` untuk satu produk saja.

## Struktur folder

```text
src/
├── three/          model 3D dan pencahayaan studio
├── components/     rak sepatu, viewer 3D, kartu produk, navbar
├── pages/          beranda, katalog, produk, verifikasi, keranjang, checkout, akun
├── data/           products.json
├── api.js          pemanggil /api, dengan cadangan mode lokal
└── store.js        keranjang, wishlist, pesanan, stok
api/                endpoint backend: produk, stok, pesanan, verifikasi, akun, admin
db/                 schema, data produk, data demo, akun ori_api
scripts/db.mjs      setup database, data demo, akun admin
```

`vercel.json` mengarahkan semua route ke `index.html`, jadi link `/verify/:kode` dari QR tetap jalan setelah halaman di-refresh.
