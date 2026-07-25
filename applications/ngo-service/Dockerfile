FROM python:3.11.9-slim-bookworm

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

WORKDIR /app

RUN groupadd --system --gid 10001 solidary \
    && useradd --system --uid 10001 --gid solidary \
       --home-dir /nonexistent --shell /usr/sbin/nologin solidary

COPY src/requirements.txt ./requirements.txt

RUN python -m pip install --no-cache-dir --disable-pip-version-check \
      -r requirements.txt \
    && python -m pip check

COPY --chown=10001:10001 src/ ./

USER 10001:10001

EXPOSE 8081

HEALTHCHECK --interval=10s --timeout=3s --start-period=10s --retries=5 \
  CMD ["python", "-c", "import urllib.request; urllib.request.urlopen('http://127.0.0.1:8081/health', timeout=2)"]

CMD ["gunicorn", "--bind", "0.0.0.0:8081", "--workers", "2", \
     "--access-logfile", "-", "--error-logfile", "-", "app:app"]
