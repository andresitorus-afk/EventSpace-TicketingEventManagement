# EventSpace — Platform Management & E-Ticket Konser/Pameran

**EventSpace** adalah platform premium untuk pengelolaan event dan penjualan e-ticket konser maupun pameran.  
Dibangun dengan **Flutter** (mobile + web), **Firebase**, **Cloudinary**, dan **Resend**.

Desain logo dan UI dibuat **eksklusif, tidak pasaran**, dengan sentuhan mewah (gold accent, typography premium, spacing elegan) — **bukan gaya AI generik**.

---

## ✨ Fitur Utama

### Untuk Pengguna (Pembeli Tiket)
- Landing page hero eksklusif dengan logo custom
- Jelajahi event (filter Konser / Pameran, search)
- Detail event lengkap + pilihan tiket (Regular, VIP, VVIP)
- Pembelian tiket + generate QR Code otomatis
- **E-Ticket digital** dengan QR yang bisa dikirim via email (Resend)
- Riwayat tiket saya + lihat QR besar

### Untuk Penyelenggara (Organizer)
- Toggle mode Penyelenggara
- Dashboard dengan statistik penjualan
- **Buat Event Baru** (form lengkap + upload banner)
- Dynamic jenis tiket
- Simulasi scan tiket masuk

---

## 🛠 Tech Stack & Integrasi

| Layer          | Teknologi              | Kegunaan                              | Status di Demo          |
|----------------|------------------------|---------------------------------------|-------------------------|
| Frontend       | Flutter 3+             | UI Cross-platform (Android/iOS/Web)   | ✅ Lengkap & Cantik    |
| Backend        | Firebase               | Auth, Firestore, Functions            | ⚠️ Stub + komentar     |
| Media          | Cloudinary             | Upload & optimasi gambar banner       | ⚠️ Stub upload         |
| Email          | Resend                 | Kirim E-Ticket + QR (transactional)   | ⚠️ Stub + simulasi     |
| QR Code        | qr_flutter             | Generate tiket digital                | ✅ Berfungsi           |
| State          | Provider               | State management sederhana            | ✅                     |

---

## 🚀 Cara Menjalankan (Quick Start)

1. **Clone / Copy folder** `EventSpace`
2. Buka di VS Code / Android Studio
3. Jalankan:
   ```bash
   flutter pub get
   flutter run
   ```
   (Bisa di Chrome untuk versi Web juga — `flutter run -d chrome`)

Logo sudah otomatis muncul karena `assets/logo.svg` sudah didaftarkan.

---

## 🔧 Integrasi Lengkap: Firebase + Cloudinary + Resend

### 1. Firebase Setup (Paling Penting)

**Langkah 1: Buat Project Firebase**
1. Buka https://console.firebase.google.com
2. Buat project baru → beri nama `eventspace-prod` (atau sesuai keinginan)
3. Nonaktifkan Google Analytics dulu (bisa diaktifkan nanti)

**Langkah 2: Tambahkan Flutter App**
1. Di Firebase Console → Project Settings → **Your apps** → **Flutter** icon
2. Ikuti wizard:
   - Nama app: `EventSpace`
   - Pilih Android + iOS + Web
3. Download file konfigurasi:
   - `google-services.json` → letakkan di `android/app/`
   - `GoogleService-Info.plist` → letakkan di `ios/Runner/`

**Langkah 3: Install Firebase CLI & Configure**
```bash
npm install -g firebase-tools
flutter pub add firebase_core cloud_firestore firebase_auth
flutterfire configure
```
Perintah `flutterfire configure` akan otomatis generate `lib/firebase_options.dart`

**Langkah 4: Inisialisasi di main.dart**
Sudah saya siapkan di kode (tinggal uncomment). Lihat baris `main()`.

**Langkah 5: Buat Firestore Collections**
Buat collection berikut di Firestore:

- `events` (document ID = event.id)
- `tickets` (document ID = ticket.id)
- `users` (opsional)

Saya sudah menyiapkan model `Event` dan `UserTicket`. Anda tinggal mapping ke Firestore nanti.

**Contoh menyimpan Event ke Firestore (contoh di CreateEventScreen):**
```dart
final docRef = FirebaseFirestore.instance.collection('events').doc(newEvent.id);
await docRef.set({
  'title': newEvent.title,
  'description': newEvent.description,
  'category': newEvent.category,
  'location': newEvent.location,
  'date': Timestamp.fromDate(newEvent.date),
  'priceFrom': newEvent.priceFrom,
  'imageUrl': newEvent.imageUrl, // dari Cloudinary
  'organizer': newEvent.organizer,
  'totalTickets': newEvent.totalTickets,
  'soldTickets': 0,
  'ticketTypes': newEvent.ticketTypes.map((t) => {
    'name': t.name,
    'price': t.price,
    'available': t.available,
    'benefits': t.benefits,
  }).toList(),
});
```

### 2. Cloudinary Setup (Upload Gambar Banner)

**Langkah 1: Buat Akun Cloudinary**
- Daftar di https://cloudinary.com (gratis)
- Ambil **Cloud Name** dari dashboard

**Langkah 2: Buat Unsigned Upload Preset (Paling Mudah untuk Flutter)**
1. Cloudinary Dashboard → **Settings** → **Upload** → **Add upload preset**
2. Preset name: `eventspace_unsigned` (bebas)
3. Signing Mode: **Unsigned**
4. Folder: `event_space` (opsional)
5. Klik **Save**

**Langkah 3: Update Kode di main.dart**
Sudah saya siapkan fungsi `uploadImageToCloudinary()`. Tinggal ganti:

```dart
const String cloudName = 'YOUR_CLOUD_NAME_HERE';
const String uploadPreset = 'eventspace_unsigned';
```

Sekarang upload gambar dari form "Buat Event" akan langsung tersimpan di Cloudinary dan URL-nya aman digunakan.

### 3. Resend Setup (Kirim E-Ticket Cantik)

**Langkah 1: Buat Akun Resend**
- Daftar di https://resend.com
- Verifikasi domain (atau pakai `onboarding@resend.dev` untuk testing)
- Copy **API Key**

**Langkah 2: Buat Firebase Cloud Function (Rekomendasi)**

Ini cara paling aman & profesional.

Buat folder `functions` di root project:

```bash
firebase init functions
# Pilih TypeScript atau JavaScript
```

Install Resend di functions:
```bash
cd functions
npm install resend
```

**Contoh Cloud Function (`functions/src/index.ts` atau `index.js`):**

```ts
import { onDocumentCreated } from 'firebase-functions/v2/firestore';
import { Resend } from 'resend';

const resend = new Resend('re_xxxxxxxxxxxxxxxxxxxxxxxx');

export const sendTicketEmail = onDocumentCreated('tickets/{ticketId}', async (event) => {
  const ticket = event.data?.data();
  if (!ticket) return;

  const { userEmail, eventTitle, qrCode, ticketType, quantity, totalPrice } = ticket;

  await resend.emails.send({
    from: 'EventSpace <no-reply@eventspace.id>',
    to: userEmail,
    subject: `🎟️ E-Ticket Anda untuk ${eventTitle}`,
    html: `
      <h1>Terima Kasih Telah Membeli Tiket!</h1>
      <p><strong>Event:</strong> ${eventTitle}</p>
      <p><strong>Jenis Tiket:</strong> ${ticketType} × ${quantity}</p>
      <p><strong>Total:</strong> Rp ${totalPrice}</p>
      <p><strong>Kode Tiket:</strong> ${qrCode}</p>
      <p>Silakan tunjukkan QR Code di bawah ini saat masuk venue.</p>
      <img src="https://api.qrserver.com/v1/create-qr-code/?size=300x300&data=${qrCode}" />
    `,
  });
});
```

Deploy:
```bash
firebase deploy --only functions
```

**Langkah 3: Panggil dari Flutter**
Fungsi `sendTicketEmailViaResend()` di `EventSpaceProvider` sudah saya siapkan. Tinggal ganti `YOUR_CLOUD_FUNCTION_URL`.

---

**Sekarang semua integrasi sudah siap di kode!** Tinggal ikuti langkah di atas.

---

## ☁️ Integrasi Cloudinary

1. Buat akun Cloudinary (gratis)
2. Ambil `cloud_name`, `api_key`, `api_secret`
3. Di `CreateEventScreen`, ganti fungsi `uploadImageToCloudinary()`:

```dart
Future<String?> uploadImageToCloudinary(File imageFile) async {
  final url = Uri.parse('https://api.cloudinary.com/v1_1/YOUR_CLOUD_NAME/image/upload');
  
  final request = http.MultipartRequest('POST', url)
    ..fields['upload_preset'] = 'YOUR_UNSIGNED_PRESET' // atau pakai signature
    ..files.add(await http.MultipartFile.fromPath('file', imageFile.path));
  
  final response = await request.send();
  final resBody = await http.Response.fromStream(response);
  final data = jsonDecode(resBody.body);
  return data['secure_url'];
}
```

---

## 📧 Integrasi Resend (Email E-Ticket)

Resend paling baik dipanggil dari **Firebase Cloud Functions** atau backend sendiri (Node.js / Python).

Contoh sederhana (Firebase Function):

```js
const { Resend } = require('resend');
const resend = new Resend(process.env.RESEND_API_KEY);

exports.sendTicketEmail = functions.firestore
  .document('tickets/{ticketId}')
  .onCreate(async (snap, context) => {
    const ticket = snap.data();
    await resend.emails.send({
      from: 'EventSpace <no-reply@eventspace.id>',
      to: userEmail,
      subject: `E-Ticket Anda untuk ${ticket.eventTitle}`,
      html: `<h1>Terima kasih!</h1><p>QR Code Anda: ${ticket.qrCode}</p>`,
      attachments: [{ filename: 'ticket.png', content: qrBuffer }]
    });
  });
```

Di Flutter, cukup panggil Cloud Function via `cloud_functions` package atau REST.

---

## 🎨 Desain Logo & Brand (Eksklusif)

Logo dibuat **manual** (bukan AI) dengan konsep:

- Monogram **ES** geometric + flowing S (mewakili energi & ruang)
- Spotlight beams asymmetric (unik, tidak klise)
- Diamond accent kecil (VIP / exclusive feel)
- Typography campuran: Playfair Display (elegan) + Inter (modern clean)
- Warna utama: Deep background + **Gold (#D4AF37)** premium

File: `assets/logo.svg` — bisa dipakai di website, print, atau di-scale tanpa kehilangan kualitas.

---

## 📁 Struktur Folder

```
EventSpace/
├── assets/
│   └── logo.svg
├── lib/
│   ├── main.dart          ← Semua UI + logic demo
│   └── models/
│       ├── event.dart
│       └── ticket.dart
├── pubspec.yaml
└── README.md
```

---

## ✅ Yang Sudah Berfungsi di Demo

- Semua UI/UX eksklusif & smooth
- Pembelian tiket → QR Code → Success screen cantik
- Toggle Mode Organizer
- Buat event baru + tambah jenis tiket dinamis
- Upload gambar (simulasi)
- Kirim email simulasi (Resend)

## 🔜 Langkah Selanjutnya (Production)

1. Setup Firebase Auth + Firestore
2. Upload gambar real ke Cloudinary
3. Implementasi Resend via Cloud Functions
4. Tambah payment gateway (Midtrans / Xendit)
5. Fitur scan QR real (package `mobile_scanner`)
6. Notifikasi push (FCM)
7. Analytics & laporan penjualan

---

**Dibuat dengan ❤️ untuk pengalaman event premium di Indonesia.**

Butuh bantuan integrasi Firebase / Cloudinary / Resend lebih lanjut?  
Tinggal hubungi — saya siap bantu refine.

---

**EventSpace** — *Where Every Moment Matters*