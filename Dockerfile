# --- build : dépendances compilées dans une image jetable ---
FROM python:3.13-alpine AS build
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir --prefix=/install -r requirements.txt

# --- runtime : image minimale, sans outils de build ni cache ---
FROM python:3.13-alpine
ENV PYTHONDONTWRITEBYTECODE=1 PYTHONUNBUFFERED=1
RUN apk upgrade --no-cache \
 && pip uninstall -y pip setuptools wheel 2>/dev/null; \
    adduser -D -u 10001 appuser
WORKDIR /app
COPY --from=build /install /usr/local
COPY --chown=appuser:appuser main.py .
USER appuser
EXPOSE 4000
CMD ["python", "main.py"]
