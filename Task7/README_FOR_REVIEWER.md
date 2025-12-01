1. Устанавливаем GateKeeper
```shell
kubectl apply -f https://raw.githubusercontent.com/open-policy-agent/gatekeeper/release-3.16/deploy/gatekeeper.yaml
```
2. Дожидаемся поднятия GateKeeper 
```shell
kubectl -n gatekeeper-system get pods -w
```
3. Проверяем работу политик PodSecurity Admission
```shell
chmod +x ./verify/verify-admission.sh
./verify/verify-admission.sh
```
4. Проверяем работу политик GateKeeper
```shell
chmod +x ./verify/validate-security.sh
./verfy/validate-security.sh
```