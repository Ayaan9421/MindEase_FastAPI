# Use slim Python base
FROM python:3.10-slim

# Set working directory
WORKDIR /app

# Install system dependencies: git (for Whisper), ffmpeg (audio processing), build tools
RUN apt-get update && apt-get install -y \
    git \
    ffmpeg \
    build-essential \
 && rm -rf /var/lib/apt/lists/*

# Copy only requirements first (caches Docker layers)
COPY requirements.txt .

# Install Python dependencies
RUN pip install --no-cache-dir -r requirements.txt

# Install CPU-only PyTorch + torchaudio for Whisper
RUN pip install torch==2.9.0+cpu torchaudio --index-url https://download.pytorch.org/whl/cpu

# Copy app source code
COPY . .

# Set Cloud Run port
ENV PORT=8080

# Start FastAPI with Uvicorn
CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8080", "--workers", "1"]
