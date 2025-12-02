#!/bin/bash

# Скрипт создания RoleBinding для пользователей
# ivanov-ak -> developer-read (client-apps-prod)
# petrov-na -> devops-admin (client-apps-prod)

set -e

NAMESPACE="client-apps-prod"

cat > rolebindings.yaml << 'EOF'
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: ivanov-ak-developer-read
  namespace: client-apps-prod
subjects:
- kind: User
  name: ivanov-ak
  apiGroup: rbac.authorization.k8s.io
roleRef:
  kind: Role
  name: developer-read
  apiGroup: rbac.authorization.k8s.io
---
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: petrov-na-devops-admin
  namespace: client-apps-prod
subjects:
- kind: User
  name: petrov-na
  apiGroup: rbac.authorization.k8s.io
roleRef:
  kind: Role
  name: devops-admin
  apiGroup: rbac.authorization.k8s.io
EOF

echo "Применение RoleBinding..."
kubectl apply -f rolebindings.yaml



