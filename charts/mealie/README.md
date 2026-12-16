# Mealie

## How to use

Add repository by running:

```bash
helm repo add k8s-at-our-homes https://k8s-at-our-homes.github.io/helm-charts/
helm install mealie k8s-at-our-homes/mealie
```

Or get the chart from ghcr.io:

```bash
helm install mealie oci://ghcr.io/k8s-at-our-homes/helm-charts/mealie
```

## Database backup SSE-C

S3-compatible backup endpoints can use SSE-C with Barman Cloud Plugin 0.16.0
or later. Set `database.backups.s3.sseCustomerKey` to a Secret reference whose
value is a base64-encoded 32-byte AES key:

```yaml
database:
  backups:
    s3:
      sseCustomerKey:
        name: s3-sse-c
        key: key
```

Keep the key secret and unchanged; it is required to decrypt existing backups.

## Database backup endpoint CA

For an S3-compatible backup endpoint using a custom CA, set `database.backups.s3.endpointCA`
to a Secret reference:

```yaml
database:
  backups:
    s3:
      endpointCA:
        name: s3-ca
        key: ca.crt
```
