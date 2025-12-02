#!/bin/bash

echo --- Создаем namespace audit-zone ---
kubectl apply -f 01-create-namespace.yaml

echo --- Создаем insecure pods и получаем ошибки PodSecurity Admission ---
kubectl apply -f insecure-manifests

echo --- Создаем secure pods и убеждаемся, что нет ошибок ---
kubectl apply -f secure-manifests

echo --- Чистим за собой ---
kubectl delete -f secure-manifests
kubectl delete -f 01-create-namespace.yaml
