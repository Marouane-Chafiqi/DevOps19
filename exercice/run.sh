#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
k() { kubectl -n lab2 "$@"; }
show() { k exec deploy/mysql-ex -- sh -c 'mysql -uroot -p"$MYSQL_ROOT_PASSWORD" demo -e "SELECT * FROM products;"'; }

kubectl get storageclass standard   # existe deja sur Minikube et Kind
k create secret generic mysql-ex-pass --from-literal=password=ExoPass123 --dry-run=client -o yaml | k apply -f -
k apply -f mysql.yaml
k rollout status deployment/mysql-ex --timeout=300s
k delete job insert-products --ignore-not-found
k apply -f job.yaml
k wait --for=condition=complete job/insert-products --timeout=300s
echo "== Avant suppression =="; show
k delete pod -l app=mysql-ex
k rollout status deployment/mysql-ex --timeout=300s
echo "== Apres redeploiement =="; show
