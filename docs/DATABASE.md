# Rancangan database

Tabelnya dibuat oleh `backend/db/migrations/`. Jalankan `pnpm --filter @gandengin/backend db:migrate` setelah menarik perubahan. Bentuk datanya mengikuti [kontrak API](API_CONTRACT.md).

```mermaid
erDiagram
  users ||--o{ sessions : punya
  users ||--o{ runs : memberi
  users ||--o{ proposals : punya
  users ||--o{ scripts : punya
  users ||--o| connections : menghubungkan
  runs ||--|{ run_steps : berisi
  proposals ||--o{ approvals : diajukan
  approvals ||--o| deliveries : menghasilkan

  users { text id PK
    text email UK
    text password_hash }
  sessions { text token_hash PK
    text user_id FK
    timestamptz expires_at }
  runs { text id PK
    text user_id FK
    text kind
    text status
    jsonb input
    jsonb result
    int attempts
    timestamptz locked_at }
  run_steps { text id PK
    text run_id FK
    int position
    text tool
    text status
    text summary }
  proposals { text id PK
    text user_id FK
    text program_id
    text recipient_email
    text subject
    text body
    text status
    int version }
  approvals { text id PK
    text proposal_id FK
    text status
    text content_hash
    text reason
    jsonb preview
    timestamptz decided_at }
  deliveries { text id PK
    text approval_id FK, UK
    text mode
    text status
    text provider_message_id }
  scripts { text id PK
    text user_id FK
    text program_id
    jsonb scenes
    jsonb findings
    int version }
  connections { text user_id PK, FK
    text account_email
    text encrypted_token
    text scopes }
  oauth_states { text state_hash PK
    text user_id FK
    timestamptz expires_at }
```

Run agent dan render video memakai antrean berbasis database. Worker mengambil baris dengan kunci lease sehingga restart server dapat mengambil kembali pekerjaan yang belum selesai. Langkah agent lama dihapus saat lease kedaluwarsa, lalu tugas dimulai ulang dari awal untuk menghindari data langkah yang setengah selesai.

## Aturan yang dijaga database

- `deliveries.approval_id` unik, jadi satu persetujuan hanya bisa menghasilkan satu pengiriman meskipun tombol ditekan dua kali.
- Hanya satu persetujuan `pending` untuk tiap proposal (indeks unik parsial).
- Perubahan memakai `where id = ... and version = ...`. Jika tidak ada baris yang berubah, jawab `CONFLICT`.
- Setiap kueri data pribadi menyertakan `user_id`. Data milik orang lain dijawab `NOT_FOUND`.
- Program dari registri tidak disalin ke database. Yang disimpan cukup `program_id`.
