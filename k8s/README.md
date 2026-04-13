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
