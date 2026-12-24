# Lab Volumes, PV, PVC

## Installation (Linux, macOS, Git Bash)
    minikube start
    ./install.sh
    ./exercice/run.sh

## Test de l'API (second terminal pour les requêtes)
    kubectl -n lab2 port-forward svc/spring-service 8080:80

Bash :
    curl -X POST localhost:8080/users -H "Content-Type: application/json" -d '{"name":"Alice"}'
    curl localhost:8080/users

PowerShell :
    Invoke-RestMethod -Method Post http://localhost:8080/users -ContentType application/json -Body '{"name":"Alice"}'
    Invoke-RestMethod http://localhost:8080/users

Puis : kubectl -n lab2 delete pod -l app=spring-demo
Relancer le port-forward et le GET : Alice doit être présente.

## StorageClass fast-ssd (Minikube)
Remplace l'exemple AWS de l'énoncé, qui ne fonctionne pas en local.
Créer fast.yaml :

    apiVersion: storage.k8s.io/v1
    kind: StorageClass
    metadata: {name: fast-ssd}
    provisioner: k8s.io/minikube-hostpath
    reclaimPolicy: Delete
    ---
    apiVersion: v1
    kind: PersistentVolumeClaim
    metadata: {name: pvc-dynamic}
    spec:
      accessModes: [ReadWriteOnce]
      storageClassName: fast-ssd
      resources: {requests: {storage: 5Gi}}

Puis : kubectl -n lab2 apply -f fast.yaml
Sur Kind : provisioner rancher.io/local-path et volumeBindingMode: WaitForFirstConsumer
(le PVC reste Pending tant qu'aucun pod ne l'utilise).

## Diagnostic
    kubectl get pv
    kubectl -n lab2 get pvc
    kubectl -n lab2 describe pvc pvc-mysql

## Rapport (à compléter avec vos observations)
- État du PV et du PVC :
- testdb après suppression du pod :
- products après redéploiement :

## Nettoyage
    kubectl delete namespace lab2
    kubectl delete pv pv-mysql
    kubectl delete storageclass fast-ssd --ignore-not-found
Ne ScreenShots
<img width="427" height="232" alt="image" src="https://github.com/user-attachments/assets/19a85550-51b0-4679-a672-c6385b36570b" />

