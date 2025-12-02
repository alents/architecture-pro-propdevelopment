#!/bin/bash
set -e

# Путь к kubeconfig Minikube
MINIKUBE_KUBECONFIG="$HOME/.kube/config"

# Получаем API сервер и имя кластера
MINIKUBE_IP=$(minikube ip)
API_SERVER=$(kubectl --kubeconfig="$MINIKUBE_KUBECONFIG" config view --minify -o jsonpath='{.clusters[0].cluster.server}')
CLUSTER_NAME=$(kubectl --kubeconfig="$MINIKUBE_KUBECONFIG" config view --minify -o jsonpath='{.contexts[0].context.cluster}')

echo "🌐 API: $API_SERVER"
echo "📋 Cluster: $CLUSTER_NAME"

# Путь к CA на Minikube
MINIKUBE_CA_PATH="/var/lib/minikube/certs/ca.crt"

create_user() {
    local USER_NAME=$1

    kubectl delete csr/${USER_NAME} --ignore-not-found=true
    echo "🔄 Создание $USER_NAME"

    # Генерация ключей
    openssl genrsa -out "${USER_NAME}.key" 2048
    openssl req -new -key "${USER_NAME}.key" -out "${USER_NAME}.csr" \
      -subj "/CN=${USER_NAME}/O=users" -sha256

    # CSR в base64 (без переносов)
    CSR_BASE64=$(base64 -w 0 < "${USER_NAME}.csr")

    # Создание и одобрение CSR
    cat > csr-${USER_NAME}.yaml << EOF
apiVersion: certificates.k8s.io/v1
kind: CertificateSigningRequest
metadata:
  name: ${USER_NAME}
spec:
  request: ${CSR_BASE64}
  signerName: kubernetes.io/kube-apiserver-client
  expirationSeconds: 2592000
  usages:
  - client auth
EOF

    kubectl apply -f csr-${USER_NAME}.yaml
    kubectl certificate approve ${USER_NAME}

    # Ожидание сертификата
    for i in {1..10}; do
        CERT=$(kubectl get csr/${USER_NAME} -o jsonpath='{.status.certificate}')
        if [[ -n "$CERT" ]]; then break; fi
        echo "⏳ Ожидание... ($i/10)"
        sleep 2
    done

    echo "$CERT" | base64 -d > "${USER_NAME}.crt"

    # Копируем CA с Minikube
    minikube ssh -- "sudo cat $MINIKUBE_CA_PATH" > ca.crt

    # Создаем kubeconfig
    kubectl config set-cluster "${CLUSTER_NAME}" \
      --server="$API_SERVER" \
      --certificate-authority=ca.crt \
      --embed-certs=true \
      --kubeconfig="${USER_NAME}.kubeconfig"

    kubectl config set-credentials "${USER_NAME}" \
      --client-certificate="${USER_NAME}.crt" \
      --client-key="${USER_NAME}.key" \
      --embed-certs=true \
      --kubeconfig="${USER_NAME}.kubeconfig"

    kubectl config set-context "${USER_NAME}-context" \
      --cluster="${CLUSTER_NAME}" \
      --user="${USER_NAME}" \
      --namespace=client-apps-prod \
      --kubeconfig="${USER_NAME}.kubeconfig"

    kubectl config use-context "${USER_NAME}-context" \
      --kubeconfig="${USER_NAME}.kubeconfig"

    # Очистка временных файлов
    rm -f "${USER_NAME}".{csr,crt,key} csr-${USER_NAME}.yaml ca.crt

    echo "✅ ${USER_NAME}.kubeconfig готов!"
}

create_user "petrov-na"
create_user "ivanov-ak"
