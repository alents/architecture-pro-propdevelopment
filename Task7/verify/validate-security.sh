#!/bin/bash

wait_for_constraints() {
  echo "--- Ожидаем применения ограничений ... ---"

  while true; do
    # получаем кол-во constraints, где enforced=true
    ready=$(kubectl get constraints --all-namespaces -o json \
      | jq '[ .items[].status.byPod[] | select(.enforced==true) ] | length')

    total=$(kubectl get constraints --all-namespaces -o json \
      | jq '.items | length')

    if [[ "$total" -gt 0 && "$ready" -ge "$total" ]]; then
      echo "--- Все ограничения применены. ---"
      break
    fi

    echo "Ограничения применены: $ready / $total"
    sleep 1
  done
}

echo --- Создаем namespace audit-zone ---
kubectl apply -f 01-create-namespace.yaml

echo --- Удаляем pod-security labels, чтобы не мешал PSA ---
kubectl label ns audit-zone \
  pod-security.kubernetes.io/enforce- \
  pod-security.kubernetes.io/warn- \
  pod-security.kubernetes.io/audit-

echo --- Применяем constraint-templates Gatekeeper ---
kubectl apply -f gatekeeper/constraint-templates/
echo --- Ждем готовности templates ---
kubectl wait --for=condition=Established crd/constrainttemplates.templates.gatekeeper.sh --timeout=60s
echo --- Применяем constraints Gatekeeper ---
kubectl apply -f gatekeeper/constraints/

wait_for_constraints

echo --- Создаем insecure pods и получаем ошибки Gatekeeper ---
kubectl apply -f insecure-manifests

echo Создаем secure pods и убеждаемся, что нет ошибок
kubectl apply -f secure-manifests

echo --- Чистим за собой ---
kubectl delete -f secure-manifests
kubectl delete -f gatekeeper/constraints/
kubectl delete -f gatekeeper/constraint-templates/
kubectl delete -f 01-create-namespace.yaml