# secure_file_transfer

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

# 🔐 Secure File Transfer — Industrial Uplink System

Secure File Transfer is a **temporary encrypted tunnel application** for fast, secure peer-to-peer file exchange over LAN or WAN.

Built with:

- Flutter frontend
- FastAPI backend
- SHA-256 OTP hashing
- QR-based pairing
- Session TTL enforcement
- One-time downloads
- Automatic cleanup
- Industrial-grade UI feedback
- 10-second network timeouts

---

## 🎨 UI System — Dual Theme Architecture

The app ships with two professional visual modes.

### 🔳 Industrial Monochrome (Default)

Command-center design:

- Background: `#080E17`
- Accent: `#00C8FF`
- Platinum text
- Elastic popups
- Scanner grid overlays
- Pulsing status pills
- QR progress rings

---

### 🔵 Cyber Blue Mode

High-energy variant:

- Electric blue highlights
- Neon borders
- Gradient loaders
- Glow scanning line

Theme configuration is centralized in:

lib/main.dart
lib/widgets/industrial_ui.dart


---

## 🔐 Security Model

| Feature | Implementation |
|--------|-------------|
| OTP Code | 5 digits |
| Hashing | SHA-256 |
| Session TTL | 180 seconds |
| Download Policy | One-time |
| Cleanup | Background deletion |
| Upload Limit | 500 MB |
| Timeout | 10 seconds |
| QR | Encoded hashed OTP |
| Sender Polling | `/transfer/status` |

---

## 🚀 Feature Overview

### 📤 Sender Terminal

- Total size validation
- Upload progress
- OTP display
- QR generation
- TTL countdown
- Live status updates
- Expiry detection

---

### 📥 Receiver Terminal

- Manual OTP entry
- QR scanning
- Streaming download
- Progress bar
- Timeout handling
- File type detection
- Gallery refresh
- Professional error banners

---

## 🧠 Backend Responsibilities

FastAPI manages:

- OTP lifecycle
- Hash persistence
- Expiry enforcement
- Status transitions
- File saving
- One-time locking
- QR generation
- Download URLs
- Cleanup scheduling

---

# 📂 Project Structure

---

## 🎯 Flutter Application

secure_file_transfer/
├── android/
├── ios/
├── linux/
├── macos/
├── windows/
├── web/
├── assets/
│   ├── fonts/
│   │   └── Inter_24pt-*.ttf
│   └── icon/
│       └── app_icon.png
├── lib/
│   ├── main.dart
│   ├── widgets/
│   │   └── industrial_ui.dart
│   └── screens/
│       ├── home_screen.dart
│       ├── send_file_screen.dart
│       ├── sender_code_qr_screen.dart
│       └── receive_screen.dart
├── test/
└── pubspec.yaml

---

## 🐍 FastAPI Backend

API/
├── FT/                 # Python virtual environment
├── routes/
│   └── files.py
├── uploads/
├── database.py
├── main.py
├── models.py
├── utils.py
├── requirements.txt
├── .env
└── .gitignore

---

## 🌐 API Routes

| Method | Endpoint |
|------|---------|
POST | /files/upload |
GET | /files/download/{hash} |
GET | /files/transfer/status/{hash} |

---

# ⚙️ Installation & Setup (Windows)

---

## Flutter Frontend

```bash
cd secure_file_transfer
flutter pub get
flutter run
Backend API
Activate environment:

cd API
FT\Scripts\activate
Install packages:

pip install -r requirements.txt
Run server:

uvicorn main:app --host 0.0.0.0 --port 2814
🔐 Environment Configuration (.env)
Example:

DATABASE_URL=sqlite:///./transfer.db
UPLOAD_DIR=uploads
SESSION_TTL=180
AUTO_DELETE_MINUTES=5
🎯 App Icon Generation
Add to pubspec.yaml:

dev_dependencies:
  flutter_launcher_icons: ^0.13.1

flutter_icons:
  android: true
  ios: true
  image_path: assets/icon/app_icon.png
Generate icons:

flutter pub run flutter_launcher_icons
🧪 Debugging & Testing
Flutter verbose mode:

flutter run --verbose
Backend test:

curl http://<IP>:2814/files/transfer/status/<hash>
🔁 Transfer Lifecycle
Sender uploads

OTP created

QR generated

Receiver connects

Download begins

Sender detects completion

TTL expires

Cleanup deletes records

