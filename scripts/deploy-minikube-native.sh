#!/usr/bin/env bash

set -euo pipefail

APP_NAME="demo-spring-native"
IMAGE_NAME="${APP_NAME}:latest"

if ! command -v minikube >/dev/null 2>&1; then
  echo "minikube is not installed in this WSL environment" >&2
  exit 1
fi

if ! command -v kubectl >/dev/null 2>&1; then
  echo "kubectl is not installed in this WSL environment" >&2
  exit 1
fi

if [[ "$(minikube status --format='{{.Host}}' 2>/dev/null || true)" != "Running" ]]; then
  minikube start
fi

minikube image build -t "${IMAGE_NAME}" -f Dockerfile.native .
kubectl apply -f k8s/native-deployment.yaml
kubectl apply -f k8s/native-service.yaml
kubectl rollout status deployment/${APP_NAME}

echo
echo "Service URL:"
minikube service ${APP_NAME} --url
