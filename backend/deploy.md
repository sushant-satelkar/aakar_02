# AAKAR — Backend Deployment Guide (EC2 Ubuntu)

## Prerequisites
- AWS account
- EC2 t2.medium or larger (DeepFace is CPU-intensive; t3.medium recommended)
- Ubuntu 22.04 LTS

---

## Step 1 — Launch EC2 Instance

1. Go to AWS Console → EC2 → Launch Instance
2. Choose **Ubuntu Server 22.04 LTS**
3. Instance type: **t3.medium** (2 vCPU, 4GB RAM minimum)
4. Security Group — open these ports:
   | Port | Protocol | Source |
   |------|----------|--------|
   | 22   | TCP (SSH) | Your IP |
   | 8000 | TCP (FastAPI) | 0.0.0.0/0 |
5. Create/select a key pair (.pem file)

---

## Step 2 — Connect to EC2

```bash
chmod 400 your-key.pem
ssh -i your-key.pem ubuntu@YOUR_EC2_PUBLIC_IP
```

---

## Step 3 — Install Python & Dependencies

```bash
# Update system
sudo apt update && sudo apt upgrade -y

# Install Python 3.10+
sudo apt install -y python3.10 python3.10-pip python3.10-venv git

# Create project directory
mkdir ~/aakar-backend && cd ~/aakar-backend

# Clone or copy your backend files
# Option A: git clone
git clone https://github.com/YOUR_REPO/aakar-backend.git .
# Option B: scp from your local machine
# scp -i your-key.pem main.py requirements.txt ubuntu@YOUR_IP:~/aakar-backend/

# Create virtual environment
python3.10 -m venv venv
source venv/bin/activate

# Install dependencies (this downloads DeepFace + models ~2GB, takes 5-10 min)
pip install --upgrade pip
pip install -r requirements.txt
```

---

## Step 4 — Pre-download DeepFace Models (Recommended)

```bash
# Run this once to cache models so first API call is fast
python3 -c "
from deepface import DeepFace
import numpy as np
# Create a dummy white image to trigger model download
import cv2
img = np.ones((100, 100, 3), dtype=np.uint8) * 255
cv2.imwrite('/tmp/test.jpg', img)
try:
    DeepFace.analyze('/tmp/test.jpg', actions=['emotion'], enforce_detection=False)
except:
    pass
print('Models downloaded.')
"
```

---

## Step 5 — Run the Server

### Development (foreground):
```bash
uvicorn main:app --host 0.0.0.0 --port 8000
```

### Production (background with systemd):
```bash
# Create service file
sudo nano /etc/systemd/system/aakar-backend.service
```

Paste this content:
```ini
[Unit]
Description=AAKAR Emotion Detection API
After=network.target

[Service]
User=ubuntu
WorkingDirectory=/home/ubuntu/aakar-backend
ExecStart=/home/ubuntu/aakar-backend/venv/bin/uvicorn main:app --host 0.0.0.0 --port 8000 --workers 2
Restart=always
RestartSec=5

[Install]
WantedBy=multi-user.target
```

```bash
# Enable and start
sudo systemctl daemon-reload
sudo systemctl enable aakar-backend
sudo systemctl start aakar-backend
sudo systemctl status aakar-backend
```

---

## Step 6 — Test the API

```bash
# Health check
curl http://YOUR_EC2_IP:8000/

# Test emotion detection (replace face.jpg with a real face image)
curl -X POST "http://YOUR_EC2_IP:8000/analyze-emotion" \
  -F "image=@face.jpg" \
  -F "user_id=test_user"
```

### Interactive API docs:
```
http://YOUR_EC2_IP:8000/docs
```

---

## Step 7 — Update Flutter Config

In `lib/app_config.dart`:
```dart
static const String deepFaceApiUrl = 'http://YOUR_EC2_IP:8000';
```

---

## Estimated Costs
| Instance | vCPU | RAM | Cost/month |
|----------|------|-----|------------|
| t2.micro | 1 | 1GB | ~$8 (too slow) |
| t3.medium | 2 | 4GB | ~$30 ✅ Recommended |
| t3.large | 2 | 8GB | ~$60 (faster) |

> **Tip:** Stop the EC2 when not using it to save cost. Use Elastic IP so the address doesn't change on restart.

---

## Troubleshooting

| Issue | Fix |
|-------|-----|
| `No space left on device` | DeepFace models need ~2GB. Use t3.medium+ |
| `Connection refused` | Check port 8000 is open in Security Group |
| Port 8000 blocked by firewall | `sudo ufw allow 8000` |
| Slow first request | Pre-download models in Step 4 |
| `ModuleNotFoundError` | Activate venv: `source venv/bin/activate` |
