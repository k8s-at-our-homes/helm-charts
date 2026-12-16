# Immich

## How to use

Add repository by running:

```bash
helm repo add k8s-at-our-home https://k8s-at-our-homes.github.io/helm-charts/
helm install immich k8s-at-our-home/immich
```

Or get the chart from ghcr.io:

```bash
helm install immich oci://ghcr.io/k8s-at-our-homes/helm-charts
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

## Animal detection

Set `machineLearning.animals.enabled: true` to run the [immich-animals](https://github.com/rtp4jc/immich-animals) sidecar next to the machine-learning container. Dogs and cats then show up in the People tab. You don't need to change any Immich settings: the sidecar takes over the machine-learning service port and forwards everything else to the ML container on `upstreamPort`.

After enabling or disabling, run **Administration → Job Queues → Face Detection → Refresh** (not Reset). Pet names are lost when you disable it.

See `machineLearning.animals` in `values.yaml` for the sidecar's options.
