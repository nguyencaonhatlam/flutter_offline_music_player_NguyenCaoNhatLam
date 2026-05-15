# 🎵 Simple Offline Music Player

Ứng dụng nghe nhạc offline được xây dựng bằng Flutter cho phép người dùng phát và quản lý các file nhạc có sẵn trên thiết bị.
Dự án giúp thực hành quản lý phát nhạc, truy cập bộ nhớ thiết bị, quản lý playlist và thiết kế giao diện người dùng trong Flutter.

---

# 📌 Chức năng chính

## 🎧 Phát nhạc

* Phát / Tạm dừng nhạc
* Chuyển bài tiếp theo / trước đó
* Tua bài hát
* Chế độ phát ngẫu nhiên (Shuffle)
* Chế độ lặp (Repeat Off / Repeat All / Repeat One)
* Phát nhạc nền khi thoát ứng dụng
* Điều chỉnh âm lượng

---

## 📂 Quản lý thư viện nhạc

* Quét và lấy danh sách nhạc từ bộ nhớ thiết bị
* Hiển thị thông tin bài hát:

  * Tên bài hát
  * Ca sĩ
  * Album
  * Thời lượng
  * Ảnh album
* Tìm kiếm bài hát
* Lọc theo ca sĩ hoặc album

---

## 📜 Quản lý Playlist

* Tạo playlist cá nhân
* Thêm / xoá bài hát khỏi playlist
* Lưu playlist cục bộ
* Danh sách bài hát đã phát gần đây

---

## 💾 Lưu trạng thái ứng dụng

* Ghi nhớ bài hát cuối cùng
* Lưu vị trí phát nhạc
* Lưu chế độ shuffle / repeat
* Lưu mức âm lượng

---

## 🎨 Giao diện người dùng

* Giao diện tối hiện đại theo phong cách Spotify
* Mini Player ở cuối màn hình
* Màn hình phát nhạc toàn màn hình
* Thiết kế responsive, dễ sử dụng

---

# 🛠 Công nghệ sử dụng

* Flutter
* Dart
* `just_audio`
* `audio_service`
* `provider`
* `shared_preferences`
* `on_audio_query`
* `permission_handler`
* `path_provider`
* `rxdart`

---

# 📁 Cấu trúc project

```bash id="qj8gxr"
lib/
├── models/
├── providers/
├── services/
├── screens/
├── widgets/
├── utils/
└── main.dart
```

---

# 🚀 Cài đặt và chạy project

## 1️⃣ Clone project

```bash id="cxxn42"
git clone https://github.com/your-username/flutter_music_player.git
cd flutter_music_player
```

---

## 2️⃣ Cài dependencies

```bash id="fs2od0"
flutter pub get
```

---

## 3️⃣ Chạy ứng dụng

```bash id="2e5rj7"
flutter run
```

---

# 📱 Quyền truy cập cần thiết

## Android

Ứng dụng yêu cầu:

* Quyền truy cập bộ nhớ
* Quyền truy cập file âm thanh
* Quyền chạy phát nhạc nền

Cấu hình tại:

```xml id="b6zn3f"
android/app/src/main/AndroidManifest.xml
```

---

## iOS

Cấu hình tại:

```xml id="tbx1u0"
ios/Runner/Info.plist
```

---

# 🎵 Thêm file nhạc để test

Có thể:

* Chép nhạc trực tiếp vào điện thoại
* Hoặc thêm file vào thư mục:

```bash id="4iv0z4"
assets/audio/sample_songs/
```

---

## Định dạng hỗ trợ

* MP3
* WAV
* FLAC
* AAC / M4A
* OGG

---

# 📸 Ảnh minh hoạ

Tạo thư mục `screenshots/` và thêm ảnh giao diện:

* Home Screen
* Now Playing Screen
* Mini Player
* Playlist Screen
* Search Screen
* Settings Screen

Ví dụ:

```bash id="5tb80x"
screenshots/
├── home.png
├── now_playing.png
├── playlist.png
└── settings.png
```

---

# 🧪 Kiểm thử

## Các chức năng đã test

* Phát nhạc
* Phát nhạc nền
* Shuffle & Repeat
* Tạo playlist
* Xin quyền truy cập
* Tua bài hát
* Hiển thị metadata

---

## Các định dạng đã test

* MP3
* WAV
* FLAC
* AAC


