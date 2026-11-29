#!/usr/bin/env bash
set -euo pipefail

echo Building app...
./gradlew :resources-service:bootJar
#./gradlew :songs-service:bootJar - for now this should be done manually with following commands
  # 1. docker build -t ilyazhizhin/songs-image:1.1.0 ./songs-service
  # 2. docker push ilyazhizhin/songs-image:1.1.0

echo Building images, adding them to minikube...
#minikube image build -t songs-image:1.0.0 ./songs-service
minikube image build -t resources-image:1.0.0 ./resources-service

RELEASE="${RELEASE:-task3.1.1}"
NAMESPACE="${NAMESPACE:-k8s-learning}"

echo "Deploying helm release '$RELEASE' to namespace '$NAMESPACE'..."
# upgrade --install: installs the release if it doesn't exist, upgrades it otherwise.
# Chart templates take namespace from .Values.namespace, so keep it equal to the release namespace.
# Extra arguments are passed to helm, e.g.: bash deploy.sh --set songs.replicaCount=3
helm upgrade --install "$RELEASE" helm/microservices \
  --namespace "$NAMESPACE" --create-namespace \
  --set namespace="$NAMESPACE" \
  "$@"

