#!/usr/bin/env bash

set -euo pipefail

APP_NAME="demo-spring"
IMAGE_NAME="${APP_NAME}:latest"
JAR_FILE="target/demo-spring-0.0.1-SNAPSHOT.jar"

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

if [[ ! -f "${JAR_FILE}" ]]; then
  if ! command -v java >/dev/null 2>&1; then
    echo "Missing ${JAR_FILE} and no Java runtime is installed in WSL to build it" >&2
    echo "Build the jar on Windows with ./mvnw.cmd package or install Java in WSL" >&2
    exit 1
  fi

  if [[ ! -x "./mvnw" ]]; then
    chmod +x ./mvnw
  fi

  ./mvnw package
fi

minikube image build -t "${IMAGE_NAME}" .
kubectl apply -f k8s/deployment.yaml
kubectl apply -f k8s/service.yaml
kubectl rollout status deployment/${APP_NAME}

echo
echo "Service URL:"
minikube service ${APP_NAME} --url
