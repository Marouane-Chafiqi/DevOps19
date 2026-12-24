#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
ctx=$(kubectl config current-context)
case "$ctx" in
  minikube) minikube image build -t spring-demo:1.0 app ;;
  kind-*)   docker build -t spring-demo:1.0 app
            kind load docker-image spring-demo:1.0 --name "${ctx#kind-}" ;;
  *) echo "Script prevu pour Minikube ou Kind."; exit 1 ;;
esac
k() { kubectl -n lab2 "$@"; }
sql() { k exec "$1" -- sh -c "mysql -uroot -p\"\$MYSQL_ROOT_PASSWORD\" -e '$2'"; }

kubectl create namespace lab2 --dry-run=client -o yaml | kubectl apply -f -
k create secret generic mysql-pass --from-literal=password=SuperSecret123 --dry-run=client -o yaml | k apply -f -
k delete deployment mysql-deploy --ignore-not-found --cascade=foreground
k apply -f k8s/storage.yaml

echo "== Test de persistance =="
k apply -f k8s/mysql-test.yaml
k wait --for=condition=Ready pod/mysql-test --timeout=300s
sql mysql-test "CREATE DATABASE IF NOT EXISTS testdb;"
k delete pod mysql-test
k apply -f k8s/mysql-test.yaml
k wait --for=condition=Ready pod/mysql-test --timeout=300s
sql mysql-test "SHOW DATABASES;"
k delete pod mysql-test

echo "== MySQL + Spring Boot =="
k apply -f k8s/mysql.yaml
k rollout status deployment/mysql-deploy --timeout=300s
k apply -f k8s/app.yaml
k rollout status deployment/spring-demo --timeout=300s
echo "OK : kubectl -n lab2 port-forward svc/spring-service 8080:80"
