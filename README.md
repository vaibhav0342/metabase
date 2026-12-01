# Metabase Kubernetes Setup with AWS RDS SSL (`ap-south-1`)

This repository contains the configuration steps to securely connect **Metabase** running on Kubernetes to an **AWS RDS** database in the `ap-south-1` (Mumbai) region using TLS/SSL verification.

## Prerequisites

* A running **Kubernetes cluster** with `kubectl` configured.
* An **AWS RDS** database instance in `ap-south-1`.
* `curl` and `openssl` installed locally.

## Step 1: Create the Database Credentials Secret

Store your RDS database username and password in a Kubernetes `Secret` without saving sensitive values in your shell history:

```bash
read -rp "Database username: " DB_USER
read -rsp "Database password: " DB_PASS
echo

kubectl create secret generic metabase-db \
  --namespace default \
  --from-literal=username="\$DB_USER" \
  --from-literal=password="\$DB_PASS" \
  --dry-run=client -o yaml | kubectl apply -f -

unset DB_USER DB_PASS
```

## Step 2: Download and Verify the AWS RDS CA Bundle

Download the official AWS RDS certificate bundle for `ap-south-1` and inspect the included root certificates:

```bash
mkdir -p ~/metabase/rds-ca && cd ~/metabase/rds-ca

curl -fSLo ap-south-1-bundle.pem \
  https://amazonaws.com

# Verify certificate count and details
grep -c 'BEGIN CERTIFICATE' ap-south-1-bundle.pem
openssl crl2pkcs7 -nocrl -certfile ap-south-1-bundle.pem | openssl pkcs7 -print_certs -noout
```

### Included Root Certificates (`ap-south-1`)

| Certificate Common Name | Algorithm | Valid Until |
| :--- | :--- | :--- |
| `Amazon RDS ap-south-1 Root CA RSA2048 G1` | RSA 2048 | May 19, 2061 |
| `Amazon RDS ap-south-1 Root CA ECC384 G1` | ECC 384 | May 19, 2121 |
| `Amazon RDS ap-south-1 Root CA RSA4096 G1` | RSA 4096 | May 19, 2121 |

## Step 3: Create the Kubernetes ConfigMap

Store the CA bundle in a `ConfigMap` so it can be mounted into your Metabase pods:

```bash
kubectl create configmap metabase-rds-ca-v1 \
  --namespace default \
  --from-file=rds-root-ca.pem=ap-south-1-bundle.pem \
  --dry-run=client -o yaml | kubectl apply -f -
```

## Step 4: Verify Resources in Kubernetes

Confirm that both the `Secret` and `ConfigMap` exist in your cluster:

```bash
kubectl get secret metabase-db -n default
kubectl get configmap metabase-rds-ca-v1 -n default
```
