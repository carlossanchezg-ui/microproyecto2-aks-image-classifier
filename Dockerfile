# syntax=docker/dockerfile:1
# Clasificador de imágenes (Microproyecto 2, punto 2).
# Etapa 1: descarga los pesos de torchvision y exporta el modelo a ONNX.
# Etapa 2: sirve el modelo con ONNX Runtime y FastAPI, sin PyTorch.
#
# Para fijar la imagen base con el número exacto:
#   docker build --build-arg PYTHON_IMAGE=python:3.14.X-slim-trixie ...
ARG PYTHON_IMAGE=python:3.14-slim-trixie

FROM ${PYTHON_IMAGE} AS exportar
ARG MODELO=mobilenet_v3_large
ARG PESOS=IMAGENET1K_V2
WORKDIR /trabajo
COPY requirements-exportar.txt .
RUN pip install --no-cache-dir --index-url https://download.pytorch.org/whl/cpu \
        torch==2.15.0 torchvision==0.29.2 \
 && pip install --no-cache-dir -r requirements-exportar.txt
COPY exportar_modelo.py .
RUN MODELO=${MODELO} PESOS=${PESOS} SALIDA=/modelo python exportar_modelo.py

FROM ${PYTHON_IMAGE}
LABEL org.opencontainers.image.title="clasificador-imagenes" \
      org.opencontainers.image.description="Clasificador de imágenes (ONNX Runtime + FastAPI) · Microproyecto 2" \
      org.opencontainers.image.source="https://github.com/TU_USUARIO/microproyecto2-aks-image-classifier"
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    DIR_MODELO=/modelo
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt \
 && useradd --uid 10001 --no-create-home --shell /usr/sbin/nologin clasificador
COPY --from=exportar /modelo /modelo
COPY app/ /app/
USER 10001
EXPOSE 5000
CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "5000", "--workers", "1"]