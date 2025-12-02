#!/bin/bash
# Скрипт извлекает подозрительные события из audit.log

AUDIT_LOG="audit.log"
OUTPUT_JSON="audit-extract.json"

# Фильтруем события по ключевым словам
jq '
   select(
      ((.user.username|startswith("system:")|not) and
      (.user.username!="kubernetes-admin") and
      (.user.username!="kubernetes-super-admin") and
      (.user.username!="minikube")) and
      ((.objectRef.resource=="secrets" and (.verb=="get" or .verb=="list")) or
      (.objectRef.resource=="pods" and (.requestObject.spec.containers[]?.securityContext?.privileged // false)) or
      (.objectRef.subresource=="exec" and .verb=="create") or
      (.objectRef.name=="audit-policy.yaml") or
      (.verb=="create") and (.objectRef.resource=="rolebindings" or .objectRef.resource=="clusterrolebindings"))
    )' $AUDIT_LOG > $OUTPUT_JSON

echo "Выжимка сохранена в $OUTPUT_JSON"