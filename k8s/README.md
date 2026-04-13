# Minikube deployment from WSL

This project is on a Windows drive and mounted into WSL. Run the deployment from WSL so `minikube`, `kubectl`, and the image build all use the same Linux-side environment.

Example project path in WSL:

```bash
cd /mnt/f/my-projects/demo-spring
```

One-command deploy:

```bash
./scripts/deploy-minikube.sh
```

What the script does:

```bash
# If target/demo-spring-0.0.1-SNAPSHOT.jar is missing, the script
# tries to build it in WSL. Otherwise it reuses the existing jar.
minikube image build -t demo-spring:latest .
kubectl apply -f k8s/deployment.yaml
kubectl apply -f k8s/service.yaml
kubectl rollout status deployment/demo-spring
minikube service demo-spring --url
```

## GraalVM native image on Minikube

Theo tài liệu chính thức của Spring Boot, để build native image bằng Maven cần có `org.graalvm.buildtools:native-maven-plugin`, dùng profile `native`, và có thể build native image bằng Maven/buildpacks. Theo tài liệu GraalVM chính thức, image `ghcr.io/graalvm/native-image-community:<java-version>` là base image phù hợp để compile native executable trong container. Nguồn:
- [Spring Boot native image guide](https://docs.spring.io/spring-boot/how-to/native-image/developing-your-first-application.html)
- [GraalVM container images](https://www.graalvm.org/dev/getting-started/container-images/)

Flow phù hợp nhất với môi trường Windows + WSL + Minikube của project này là build trực tiếp bên trong Minikube bằng `Dockerfile.native`, không phụ thuộc Docker Desktop trên Windows.

1. Trong WSL:

```bash
cd /mnt/f/my-projects/demo-spring
chmod +x mvnw scripts/deploy-minikube-native.sh
./scripts/deploy-minikube-native.sh
```

2. Script sẽ chạy các bước này:

```bash
minikube image build -t demo-spring-native:latest -f Dockerfile.native .
kubectl apply -f k8s/native-deployment.yaml
kubectl apply -f k8s/native-service.yaml
kubectl rollout status deployment/demo-spring-native
minikube service demo-spring-native --url
```

Manual commands if needed:

```bash
cd /mnt/f/my-projects/demo-spring
chmod +x mvnw scripts/deploy-minikube.sh
minikube start
# If WSL does not have Java, build once on Windows:
#   .\mvnw.cmd package
minikube image build -t demo-spring:latest .
kubectl apply -f k8s/deployment.yaml -f k8s/service.yaml
kubectl get pods,svc
minikube service demo-spring --url
```
