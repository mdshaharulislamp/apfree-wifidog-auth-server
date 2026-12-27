FROM python:3.12-slim
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY portal.py .
ENV PORTAL_DB=/data/portal.db LOG_DB=/data/logs.db TRACE_LOG=/data/trace.log PYTHONUNBUFFERED=1
VOLUME /data
CMD ["python", "portal.py"]
