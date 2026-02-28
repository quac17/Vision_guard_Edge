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
sudo usermod -aG docker pi4  # Thay 'pi4' bằng tên user đang đăng nhập của bạn
```

*🔥 LƯU Ý QUAN TRỌNG: Để quyền `usermod` vừa cấp có hiệu lực lền Docker, bạn bắt buộc phải **Đăng xuất (Logout) rồi Đăng nhập lại** HĐH Raspberry, hoặc đơn giản nhất là cứ thêm chữ `sudo` trước mọi lệnh docker ở Bước 2.*

**Bước 2: Clone Code và Chạy**
Tại thư mục gốc của dự án (`Vision_Guard_Edge`), bạn chỉ cần gõ 1 lệnh duy nhất (nhớ thêm `sudo` nếu gặp lỗi Permission Denied):
```bash
sudo docker compose up -d --build
```
Hệ thống sẽ tự động tải các components cần thiết (chỉ lâu ở lần đầu tiên), thiết lập môi trường Python 3.11, và tự động gọi file `hardware-control/main.py`.

**Bước 3: Tương tác và Xem kết quả nhận diện**
Vì chương trình yêu cầu bạn bấm phím (Space, c) để điều khiển (nếu mất UI), bạn không dùng lệnh xem log thông thường mà cần "gắn" (attach) Terminal của bạn vào bên trong Docker bằng lệnh sau:
```bash
docker attach vision_guard_edge
```
*(Để thoát ra khỏi màn hình này mà không làm tắt chương trình, nhấn tổ hợp phím `Ctrl + P`, sau đó `Ctrl + Q`. Nếu bạn nhấn tổ hợp phím `Ctrl + C`, chương trình bên trong Docker sẽ dừng).*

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

- Nhấn **Space** tại cửa sổ Terminal (hoặc cửa sổ Camera) để chụp ảnh điểm danh.
- Nhấn **c** để chuyển đổi chế độ On-Bus / Off-Bus.
- Đóng cửa sổ Camera hoặc nhấn **Ctrl+C** ở Terminal để thoát chương trình.

## ⚙️ Cấu hình

### File cấu hình

- `iot-integration/config.yaml`: Cấu hình ThingsBoard (nếu có sử dụng IoT platform)
- `hardware-control/camera_utils.py`: Cấu hình độ trễ, số lượng ảnh chụp, pin chân GPIO
- `ai-recognition/recognizer.py`: Cấu hình ngưỡng nhận diện `threshold`. Mức mặc định hiện tại là `0.45` do đang sử dụng thuật toán **Cosine Distance**. Hạ mức này xuống nếu muốn hệ thống khắt khe hơn (khó nhận diện hơn nhưng tránh nhận nhầm).

### Biến môi trường (`.env`)

- `API_BASE_URL`: Chỉnh sửa địa chỉ backend (Mặc định: `http://localhost:8000`)
- *(Có thể gán bằng cách copy file `.env` vào cùng thư mục chạy lệnh Docker).*

## 🧪 Kiểm tra và gỡ lỗi

### Kiểm tra camera phần cứng

```bash
python3 -c "import cv2; cap = cv2.VideoCapture(0); ret, frame = cap.read(); print('Camera hoạt động:' if ret else 'Lỗi camera')"
```

### Kiểm tra mô hình AI trong Docker

```bash
docker exec -it vision_guard_edge python -c "import tflite_runtime.interpreter as tflite; print('TFLite version:', tflite.__version__)"
```

### Kiểm thử độ chính xác (Accuracy Benchmark) & Hiệu năng hệ thống (Metrics)

Hệ thống có trang bị sẵn công cụ đo lường tự động độ ăn CPU, RAM và độ chính xác của Model (bằng khoảng cách Cosine và Majority Voting). Để chạy test dựa trên thư mục ảnh `test_data/`:
```bash
# Chạy nếu không dùng docker
python ai-recognition/run_test.py

# Nếu dùng docker
docker exec -it vision_guard_edge python /app/ai-recognition/run_test.py
```
*(Sau khi test xong, máy sẽ tự động đổ 2 file CSV báo cáo thông số vào thư mục `test_reports/`)*

## 🤝 Đóng góp

1. Fork repository
2. Tạo branch mới (`git checkout -b feature/AmazingFeature`)
3. Commit thay đổi (`git commit -m 'Add some AmazingFeature'`)
4. Push lên branch (`git push origin feature/AmazingFeature`)
5. Mở Pull Request

## 📄 Giấy phép

Dự án này được phát triển cho mục đích học tập và nghiên cứu. Vui lòng không sử dụng cho mục đích thương mại mà không có sự cho phép.
