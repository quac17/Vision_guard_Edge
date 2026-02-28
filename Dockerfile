FROM python:3.11-slim

# Thiết lập thư mục làm việc
WORKDIR /app

# Khắc phục lỗi timezone khi cài đặt các package
ENV DEBIAN_FRONTEND=noninteractive
ENV TZ=Asia/Ho_Chi_Minh

# Cài đặt các thư viện hệ thống cần thiết cho Pi
# - libopenblas-dev: Thay thế cho libatlas-base-dev trên Pi OS (Bookworm)
# - libgl1, libglib2.0-0: Cần thiết cho OpenCV
# - alsa-utils, libsdl2-mixer-2.0-0: Hỗ trợ âm thanh cho pygame
# - gcc, python3-dev: Core build tools C/C++ cần thiết để build pynput/evdev 
RUN apt-get update && apt-get install -y \
    libopenblas-dev \
    libgl1 \
    libglib2.0-0 \
    alsa-utils \
    libsdl2-mixer-2.0-0 \
    gcc \
    python3-dev \
    && rm -rf /var/lib/apt/lists/*

# Copy requirements
COPY requirements.txt .

# Cài đặt các thư viện Python
RUN pip install --no-cache-dir -r requirements.txt

# Cài đặt đặc thù tflite-runtime cho môi trường Linux/ARM (Pi 4)
RUN pip install --no-cache-dir tflite-runtime

# Copy mã nguồn dự án vào container
COPY . .

# Chạy chương trình chính
CMD ["python", "hardware-control/main.py"]
