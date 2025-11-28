| Роль  | Права роли | Группы пользователей |
| --- | --- | --- |
| developer-read | Просмотр Deployments / StatefulSets /Pods/ Services / Ingress / ConfigMap, pods/logs, events. | Разработчики, Тестировщики |
| ops-edit | все права роли `developer-read`, рестарт / пересоздание подов (`delete pods`), масштабирование (update replicas), изменение Deployments / StatefulSets / Services / Ingress / ConfigMap, создание, изменение и удаление ресурсов в namespaces приложения | Инженеры эксплуатации |
| devops-admin | Все права роли `ops-edit`, cоздание и чтение Secret’ов (если требуется для CI/CD), выполнение `exec` в подах, управление Ingress, NetworkPolicy | DevOps-инженеры |
| cluster-security-read | Просмотр содержимого Secret’ов, просмотр всех логов, событий, аудита, чтение и анализ RBAC: `roles`, `clusterroles`, `rolebindings`, `clusterrolebindings`, чтение `serviceaccounts` | Специалисты ИБ |







