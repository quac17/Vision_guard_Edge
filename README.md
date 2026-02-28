# Vision Guard Edge

**Hệ thống nhận diện khuôn mặt thời gian thực trên Raspberry Pi sử dụng AI và IoT**

## 📋 Giới thiệu

Vision Guard Edge là một hệ thống nhúng thông minh được thiết kế để nhận diện khuôn mặt người dùng ngay tại thiết bị biên (edge device) - Raspberry Pi. Hệ thống sử dụng mô hình AI nhẹ **MobileFaceNet** để trích xuất đặc trưng khuôn mặt và so sánh với cơ sở dữ liệu cục bộ, giúp bảo vệ quyền riêng tư và giảm độ trễ.

### 🚀 Tính năng chính

- **Nhận diện khuôn mặt thời gian thực**: Sử dụng camera USB hoặc camera Pi tích hợp
- **AI trên thiết bị**: Mô hình MobileFaceNet chạy trực tiếp trên Raspberry Pi
- **Bảo vệ quyền riêng tư**: Không gửi ảnh lên cloud, chỉ gửi vector đặc trưng (embeddings)
- **Cơ sở dữ liệu cục bộ**: Lưu trữ vector đặc trưng trong file JSON
- **Giao diện điều khiển**: Sử dụng phím tắt để chụp ảnh, chuyển chế độ và thoát
- **Phản hồi âm thanh**: Phát âm thanh thông báo khi nhận diện thành công hoặc thất bại
- **Tích hợp IoT**: Gửi dữ liệu nhận diện lên nền tảng IoT (ThingsBoard)

## 🛠️ Yêu cầu hệ thống

### Phần cứng

- Raspberry Pi 4 Model B (4GB hoặc 8GB RAM)
- Camera USB hoặc Raspberry Pi Camera Module
- Loa ngoài (để phát âm thanh)
- Card MicroSD 16GB trở lên

### Phần mềm

- **Hệ điều hành**: Raspberry Pi OS (64-bit) - Bullseye hoặc Bookworm
- **Python**: 3.9 trở lên
- **Thư viện Python**:
  ```bash
  sudo apt update
  sudo apt install python3-opencv python3-numpy python3-pynput python3-pygame
  ```

## 📂 Cấu trúc dự án
```
Vision_guard_Edge/
│   ├── ai-recognition/
│   │   ├── models/
│   │   │   └── mobilefacenet.tflite  # Mô hình AI
│   │   ├── local_db/
│   │   │   └── face_embeddings.json  # Cơ sở dữ liệu vector
│   │   ├── recognizer.py             # Logic nhận diện
│   │   └── api_client.py             # Giao tiếp với backend
│   ├── hardware-control/
│   │   ├── dataset/
│   │   │   ├── raw/                  # Ảnh gốc (bị ignore)
│   │   │   └── processed/            # Ảnh đã xử lý (bị ignore)
│   │   ├── sound/                    # File âm thanh mp3
│   │   ├── camera_utils.py           # Logic chụp và điều khiển camera
│   │   ├── image_processor.py        # Tiền xử lý ảnh (bắt khuôn mặt)
│   │   └── main.py                   # Điểm vào chính để chạy thiết bị
│   ├── docker-compose.yml            # Cấu hình khởi động Docker
│   ├── Dockerfile                    # Kịch bản build Docker image
│   ├── requirements.txt              # Danh sách thư viện Python
│   └── README.md                     # Tài liệu này
```

## 🚀 Hướng dẫn cài đặt và chạy (Khuyến nghị dùng Docker)

Việc chạy trực tiếp trên Raspberry Pi OS có thể gặp xung đột thư viện phần cứng (đặc biệt là lỗi thiếu `libatlas-base-dev` trên bản Pi OS mới). Do đó, sử dụng **Docker** là cách chuẩn nhất và dễ dàng nhất.

### Tính năng của bản Docker:
- Tự động khắc phục toàn bộ lỗi thư viện TFLite và OpenCV trên nền tảng Pi 4 (ARM64).
- Mapping trực tiếp Camera USB/Pi Camera (`/dev/video0`) và thiết bị âm thanh vào trong container mà không suy hao tốc độ.
- Tự động khởi động lại chương trình nhận diện nếu Pi 4 bị cúp điện và bật lại.

### Các bước chạy với Docker:

**Bước 1: Cài đặt Docker (Nếu Pi của bạn chưa có)**
Mở Terminal trên Pi và chạy lệnh:
```bash
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh
sudo usermod -aG docker pi  # Thay 'pi' bằng tên user của bạn
```
*Lưu ý: Sau khi chạy lệnh usermod, bạn nên khởi động lại Pi (sudo reboot) để quyền được áp dụng.*

**Bước 2: Clone Code và Chạy**
Tại thư mục gốc của dự án (`Vision_Guard_Edge`), bạn chỉ cần gõ 1 lệnh duy nhất:
```bash
docker compose up -d --build
```
Hệ thống sẽ tự động tải các components cần thiết (chỉ lâu ở lần đầu tiên), thiết lập môi trường Python 3.11, và tự động gọi file `hardware-control/main.py`.

**Bước 3: Xem log hệ thống**
Để xem chương trình đang in ra log gì (ai đang được điểm danh), dùng lệnh:
```bash
docker logs -f vision_guard_edge
```

---

## 🏃 Hướng dẫn sử dụng thủ công (Không dùng Docker)

Nếu bạn vẫn muốn chạy thủ công từng bước để debug:

### 1. Cài đặt thư viện hệ thống
```bash
sudo apt update
sudo apt install -y libopenblas-dev libgl1 libglib2.0-0 alsa-utils libsdl2-mixer-2.0-0
```

### 2. Cài đặt thư viện Python
```bash
pip install -r requirements.txt
```

### 3. Chạy chương trình
```bash
python hardware-control/main.py
```

- Nhấn **Space** tại cửa sổ Terminal để chụp ảnh điểm danh.
- Nhấn **c** tại Terminal để chuyển đổi chế độ On-Bus / Off-Bus.
- Nhấn **q** để thoát chương trình.

## ⚙️ Cấu hình

### File cấu hình

- `edge-device-pi4/iot-integration/config.yaml`: Cấu hình ThingsBoard
- `edge-device-pi4/hardware-control/camera_utils.py`: Cấu hình camera
- `edge-device-pi4/ai-recognition/utils.py`: Cấu hình nhận diện

### Biến môi trường

- `CAMERA_INDEX`: Chỉ số camera (mặc định 0)
- `RAW_DIR`: Thư mục lưu ảnh gốc
- `PROCESSED_DIR`: Thư mục lưu ảnh đã xử lý

## 🧪 Kiểm tra và gỡ lỗi

### Kiểm tra camera

```bash
python3 -c "import cv2; cap = cv2.VideoCapture(0); print(cap.read())"
```

### Kiểm tra kết nối IoT

```bash
python3 edge-device-pi4/iot-integration/thingsboard_client.py
```

### Kiểm tra mô hình AI

```bash
python3 -c "import tensorflow as tf; print(tf.__version__)"
```

## 🤝 Đóng góp

1. Fork repository
2. Tạo branch mới (`git checkout -b feature/AmazingFeature`)
3. Commit thay đổi (`git commit -m 'Add some AmazingFeature'`)
4. Push lên branch (`git push origin feature/AmazingFeature`)
5. Mở Pull Request

## 📄 Giấy phép

Dự án này được phát triển cho mục đích học tập và nghiên cứu. Vui lòng không sử dụng cho mục đích thương mại mà không có sự cho phép.

## 👨‍💻 Tác giả

- **Nhóm 1 - Lớp AIoT K26**
- **Giảng viên**: ThS. Nguyễn Văn