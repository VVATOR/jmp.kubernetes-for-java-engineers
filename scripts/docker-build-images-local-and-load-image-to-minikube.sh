#!/bin/bash
docker build -t songs-service:latest ./songs-service
docker build -t resources-service:latest ./resources-service

minikube image load songs-service:latest
minikube image load resources-service:latest