param(
    [string]$WslDistro = "Ubuntu-22.04"
)

$ErrorActionPreference = "Stop"

$imageName = "demo-spring-native:latest"
$projectPath = "/mnt/f/my-projects/demo-spring"

./mvnw.cmd -Pnative spring-boot:build-image "-Dspring-boot.build-image.imageName=$imageName"

$wslCommand = @"
set -euo pipefail
cd $projectPath
minikube image load $imageName
kubectl apply -f k8s/native-deployment.yaml
kubectl apply -f k8s/native-service.yaml
kubectl rollout status deployment/demo-spring-native
minikube service demo-spring-native --url
"@

wsl.exe -d $WslDistro bash -lc $wslCommand
