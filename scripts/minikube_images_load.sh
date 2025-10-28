#!/bin/bash
minikube image ls
minikube image load songs-service:latest
minikube image load resources-service:latest
minikube image ls
