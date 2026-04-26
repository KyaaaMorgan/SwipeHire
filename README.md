# SwipeHire 🚀
**Aplikasi Pencari Kerja Berbasis Swipe - Flutter MVP**

Aplikasi rekrutmen modern berbasis swipe (seperti Tinder) untuk menghubungkan pencari kerja dan recruiter secara efisien.

---

## 📱 Fitur Utama

### Candidate (Pencari Kerja)
- ✅ Registrasi & Login
- ✅ Profil lengkap (headline, bio, skills, GitHub, lokasi)
- ✅ Swipe job → kanan = tertarik, kiri = skip
- ✅ Animasi swipe card yang smooth
- ✅ Notifikasi match (popup)
- ✅ Daftar match dengan status

### Recruiter
- ✅ Registrasi & Login
- ✅ Buat & kelola lowongan pekerjaan
- ✅ Swipe kandidat dengan analisis match % skill
- ✅ Daftar match dengan action (Interview / Terima / Tolak)
- ✅ Status update kandidat

### Sistem
- ✅ Match dua arah (mutual like = match)
- ✅ Seed data demo (8 lowongan, 3 kandidat, 3 recruiter)
- ✅ Penyimpanan lokal dengan Hive
- ✅ Onboarding screen

---

## 🚀 Cara Menjalankan

### Prerequisites
- Flutter SDK >= 3.0.0
- Dart >= 3.0.0
- Android Studio / VS Code
- Android Emulator atau device fisik

### Instalasi

```bash
# 1. Masuk ke folder project
cd job_seeker_apps

# 2. Install dependencies
flutter pub get

# 3. Jalankan aplikasi
flutter run
```

### Demo Accounts

| Role | Email | Password |
|------|-------|----------|
| Candidate | andi@gmail.com | demo123 |
| Candidate | sari@gmail.com | demo123 |
| Recruiter | hr@gojek.com | demo123 |
| Recruiter | talent@tokopedia.com | demo123 |

> Akun demo bisa juga dibuat langsung via tombol di Login screen

---

## 🗂️ Struktur Project

```
lib/
├── main.dart                          # App entry point
├── models/
│   ├── user_model.dart                # Models: User, Profile, Job, Swipe, Match
│   └── user_model.g.dart              # Hive adapters (generated)
├── providers/
│   ├── auth_provider.dart             # Auth state management
│   ├── swipe_provider.dart            # Swipe logic & matching
│   ├── job_provider.dart              # Job CRUD
│   └── profile_provider.dart         # Profile management
├── services/
│   └── database_service.dart         # Hive local DB + seed data
├── screens/
│   ├── auth/
│   │   ├── login_screen.dart
│   │   └── register_screen.dart
│   ├── shared/
│   │   ├── splash_screen.dart
│   │   ├── onboarding_screen.dart
│   │   └── main_navigation.dart      # Bottom nav shell
│   ├── candidate/
│   │   ├── swipe_screen.dart         # 🃏 Swipe jobs
│   │   ├── matches_screen.dart       # Match list
│   │   └── profile_screen.dart       # Edit profile
│   └── recruiter/
│       ├── recruiter_home_screen.dart # Job management
│       ├── recruiter_swipe_screen.dart # Swipe candidates
│       ├── recruiter_matches_screen.dart
│       ├── recruiter_profile_screen.dart
│       └── create_job_screen.dart    # Post job
├── widgets/
│   ├── app_text_field.dart
│   ├── loading_overlay.dart
│   └── skill_selector.dart           # Searchable skill picker
└── utils/
    └── app_theme.dart                # Colors, typography, theme
```

---

## 🛠️ Tech Stack

| Layer | Technology |
|-------|------------|
| Framework | Flutter 3.x |
| Language | Dart 3.x |
| State Management | Provider |
| Local Storage | Hive + Hive Flutter |
| Swipe UI | flutter_card_swiper |
| Typography | Google Fonts (Poppins) |
| Session | SharedPreferences |

---

## 🔧 Improvements dari MVP Asli

1. **Skill selector dengan search** — Predefined tags + bisa cari
2. **Match % indicator** — Recruiter lihat % kecocokan skill kandidat
3. **Status tracking** — Match bisa diupdate: Interview → Diterima/Tolak
4. **Demo accounts** — Bisa langsung test tanpa daftar
5. **Onboarding** — 3-step onboarding untuk user baru
6. **Seed data** — 8 lowongan nyata dari perusahaan Indonesia
7. **Gradient UI** — Desain modern dengan gradients per card
8. **Job type & exp level** — Filter tambahan pada lowongan

---

## 🚧 Roadmap (Phase 2 & 3)

- [ ] Integrasi GitHub API (tampilkan repo & kontribusi)
- [ ] Filter & search lowongan
- [ ] Chat/messaging setelah match
- [ ] Push notification (Firebase)
- [ ] AI recommendation (suggest jobs berdasarkan profile)
- [ ] Interview scheduling
- [ ] Backend REST API (Node.js / Next.js)
- [ ] MySQL database integration
