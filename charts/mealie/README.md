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
