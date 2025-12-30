FROM python:3.9-slim

WORKDIR /app
RUN pip install flask minio clamd

COPY server.py .

CMD ["python", "server.py"]