# Microproyecto 2 - Clasificador de imágenes en AKS

Despliegue de una API de clasificación de imágenes (Flask + Keras ResNet50)
en Azure Kubernetes Service (AKS).

## Arquitectura
- Clúster AKS `aks-mp2` en Spain Central, 2 nodos Standard_D2s_v4
- Imagen Docker publicada en Docker Hub: `TU_USUARIO_DOCKERHUB/kubermatic-dl:v1`
- Deployment + Service tipo LoadBalancer (puerto 80 -> 5000)

## Archivos
| Archivo | Descripción |
|---|---|
| `app.py` | API Flask con endpoint `/predict` |
| `requirements.txt` | Dependencias con versiones fijas |
| `Dockerfile` | Imagen de la aplicación |
| `deploy.yaml` | Deployment y Service de Kubernetes |

## Construir y publicar la imagen
```bash
docker build -t TU_USUARIO_DOCKERHUB/kubermatic-dl:v1 .
docker push TU_USUARIO_DOCKERHUB/kubermatic-dl:v1
```

## Desplegar en AKS
```bash
az aks get-credentials -g rg-mp2-v2 -n aks-mp2
kubectl apply -f deploy.yaml
kubectl get pods
kubectl get svc kubermatic-dl-deployment
```

## Probar
```bash
curl -X POST -F "img=@horse.jpeg" http://<EXTERNAL-IP>/predict
```

## Evidencias
Capturas en la carpeta `evidencias/`:
- Pods en `Running`
- Servicio con `EXTERNAL-IP`
- Respuesta JSON de `/predict`

## Referencia
https://opensource.com/article/20/9/deep-learning-model-kubernetes
