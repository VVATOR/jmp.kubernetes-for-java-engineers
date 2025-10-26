#!/bin/bash
set -e

echo "🔧 Configuring system limits..."

# In /etc/security/limits.conf
if ! grep -q "DefaultLimitNOFILE=1048576" /etc/systemd/system.conf 2>/dev/null; then
  echo "Adding DefaultLimitNOFILE to system.conf..."
  echo "DefaultLimitNOFILE=1048576" | sudo tee -a /etc/systemd/system.conf
  echo "DefaultLimitNOFILE=1048576" | sudo tee -a /etc/systemd/user.conf
fi

if ! grep -q "\* soft nofile 1048576" /etc/security/limits.conf 2>/dev/null; then
  echo "Adding limits to limits.conf..."
  echo "* soft nofile 1048576" | sudo tee -a /etc/security/limits.conf
  echo "* hard nofile 1048576" | sudo tee -a /etc/security/limits.conf
fi

echo "✅ Limits have been set. You’ll need to run 'wsl --shutdown' for them to take effect."
echo

echo "🧹 Removing old minikube..."
minikube delete --all --purge || true

echo "🚀 Starting new minikube..."
minikube start \
  --driver=docker \
  --cpus=4 \
  --memory=10000 \
  --disk-size=30g \
  --extra-config=kubelet.max-open-files=1048576 \
  --docker-opt default-ulimit=nofile=1048576:1048576

echo "➕ Enabling addons..."
minikube addons enable dashboard
minikube addons enable metrics-server

echo "⌛ Waiting for pods to become ready..."
kubectl wait --for=condition=Ready pods --all --all-namespaces --timeout=300s || true

echo "📋 Current pod status:"
kubectl get pods -A

echo "✅ Minikube is ready. You can launch the Dashboard with: minikube dashboard"
minikube dashboard
