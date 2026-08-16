FROM python:3.12-slim

WORKDIR /service
COPY requirements.txt ./requirements.txt
RUN pip install --no-cache-dir -r requirements.txt
COPY app ./app
COPY training ./training

ENV SOILSENSE_ENV=production
ENV SOILSENSE_DATABASE_PATH=/var/lib/soilsense/soilsense.db
RUN mkdir -p /var/lib/soilsense

CMD ["sh", "-c", "uvicorn app.main:app --host 0.0.0.0 --port ${PORT:-8000}"]
