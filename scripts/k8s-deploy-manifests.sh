#!/bin/bash
# Recreate all k8s resources from manifests
kubectl delete -k ./k8s-manifests   # Delete existing resources
kubectl apply -k ./k8s-manifests