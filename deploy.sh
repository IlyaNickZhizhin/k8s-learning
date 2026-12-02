#!/usr/bin/env bash
# Usage: bash deploy.sh [release] [namespace] [extra helm args...]
#   bash deploy.sh                                   -> release "microservices" in "k8s-learning"
#   bash deploy.sh --set songs.replicaCount=3        -> defaults + extra helm args
#   bash deploy.sh task3.1.2 something-new --set songs.replicaCount=3 --set resources.replicaCount=1
set -euo pipefail

RELEASE="microservices"
NAMESPACE="k8s-learning"
# Release and namespace are optional: an argument starting with "-" is a helm flag, not a positional value.
if [[ $# -gt 0 && "$1" != -* ]]; then RELEASE="$1"; shift; fi
if [[ $# -gt 0 && "$1" != -* ]]; then NAMESPACE="$1"; shift; fi
# Whatever is left goes to helm.

echo Building app...
./gradlew :resources-service:bootJar
#./gradlew :songs-service:bootJar - for now this should be done manually with following commands
  # 1. docker build -t ilyazhizhin/songs-image:1.1.0 ./songs-service
  # 2. docker push ilyazhizhin/songs-image:1.1.0

echo Building images, adding them to minikube...
#minikube image build -t songs-image:1.0.0 ./songs-service
minikube image build -t resources-image:1.0.0 ./resources-service

echo "Deploying helm release '$RELEASE' to namespace '$NAMESPACE'..."
# upgrade --install: installs the release if it doesn't exist, upgrades it otherwise.
# Chart templates take namespace from .Values.namespace, so keep it equal to the release namespace.
helm upgrade --install "$RELEASE" helm/microservices \
  --namespace "$NAMESPACE" --create-namespace \
  --set namespace="$NAMESPACE" \
  "$@"
