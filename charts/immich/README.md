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

## Animal detection

Set `machineLearning.animals.enabled: true` to run the [immich-animals](https://github.com/rtp4jc/immich-animals) sidecar next to the machine-learning container. Dogs and cats then show up in the People tab. You don't need to change any Immich settings: the sidecar takes over the machine-learning service port and forwards everything else to the ML container on `upstreamPort`.

After enabling or disabling, run **Administration → Job Queues → Face Detection → Refresh** (not Reset). Pet names are lost when you disable it.

See `machineLearning.animals` in `values.yaml` for the sidecar's options.
