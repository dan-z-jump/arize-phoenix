FROM python:3.11-slim

# Prevent Python from writing .pyc files and buffering stdout/stderr
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

RUN pip install --no-cache-dir --upgrade pip \
    && pip install --no-cache-dir arize-phoenix

# Phoenix UI and OTLP (default ports)
EXPOSE 6006 4317 4318

# Start Phoenix server listening on all interfaces
CMD ["phoenix", "serve", "--host", "0.0.0.0"]

