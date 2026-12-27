FROM python:3.12-slim
WORKDIR /app
COPY bot-cabang.py .
ENV NAMA_CABANG=railway-bot
CMD ["python3", "bot-cabang.py"]
