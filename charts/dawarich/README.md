
# Dawarich Helm Chart

## Usage

Add the Helm repository and install Dawarich:

```bash
helm repo add k8s-at-our-home https://k8s-at-our-homes.github.io/helm-charts/
helm install dawarich k8s-at-our-home/dawarich
```

Or install directly from ghcr.io:

```bash
helm install dawarich oci://ghcr.io/k8s-at-our-homes/helm-charts
```

### Database backup endpoint CA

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

---

### Database backup SSE-C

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

### Redis Configuration

Redis is configured via the `redis` values section. By default, it runs in standalone mode without authentication:

```yaml
redis:
  enabled: true
  replicas: 1
  auth: false
```

### Application Security

The Dawarich application and Sidekiq containers run as non-root UID/GID 1000
with a read-only root filesystem. Writable application paths are backed by
ephemeral storage, including the Rails database schema directory, while
Photon geodata remains on its persistent volume.

Both containers run Rails in production mode. The chart manages an initially
empty `<chart-fullname>-secret`; a pre-install/pre-upgrade Helm hook generates
`secret-key-base` and only fills in the key when it is missing — it never
regenerates an existing key. The key signs sessions and, since Dawarich 1.26,
encryption of 2FA and integration credentials derives from it, so losing it
signs everyone out and can make encrypted data unreadable. Back up the Secret
**before** uninstalling; reinstalling generates a new key.

The hook runs before the chart's own resources are created, so the key exists
before the application Pods start: `helm install --wait` and Argo CD health
gates do not block on a key that never arrives. The Job and its
ServiceAccount, Role and RoleBinding are Helm hooks: they are created for each
install/upgrade, run in order, and deleted when they succeed. The hook is
idempotent — a no-op on every later Helm upgrade and Argo CD sync — and the
key it adds is not removed by Helm upgrades or by Argo CD applying the chart's
empty Secret.

One caveat: a fresh plain `helm install` cannot complete, because the hook
creates the Secret before Helm creates the chart's initially empty Secret
resource, and Helm fails with `AlreadyExists`. Argo CD applies resources with
`kubectl apply`, which updates the existing Secret instead, so GitOps installs
are unaffected. If you hit this with plain Helm, re-running
`helm upgrade --install` completes the release.

When upgrading an installation using the earlier unmanaged Secret hook, first
give the existing Secret to Helm rather than deleting it (which would lose the
key). For a Helm release named `dawarich` in namespace `default`, run:

```bash
kubectl -n default label secret/dawarich-secret app.kubernetes.io/managed-by=Helm --overwrite
kubectl -n default annotate secret/dawarich-secret meta.helm.sh/release-name=dawarich meta.helm.sh/release-namespace=default --overwrite
```

Replace the release name and namespace in both the resource name and the
annotations if yours differ. Any ServiceAccount, Role and RoleBinding left
over from that earlier design are unused now — the chart creates them as hooks
on every install/upgrade — so delete them.

The `hostname` value also sets `DOMAIN`, which production email links need.
Set it to the public hostname of your instance (without a scheme or path).
When switching an existing deployment from development mode, review the
[upstream migration guidance](https://dawarich.app/docs/self-hosting/environment-variables/#switching-an-existing-instance-to-production):
encrypted geocoding settings may need to be entered again, and existing
archives may require preserving the previous encryption key.

**Storage warning:** `/var/app/storage` uses `emptyDir`, not a persistent
volume. Upstream Dawarich uses this directory for Active Storage files,
including uploaded imports, posters, saved videos, and (if enabled) raw-data
archives. These files are lost when the Pod is replaced even though their
database records remain. Back up or migrate this data before upgrading or
replacing Pods; this chart does not currently provide a persistent storage
option for it. Watched-directory imports likewise are not exposed through
a shared, persistent volume in this chart.

---

## Photon Reverse Geocoding

Photon Reverse Geocoding translates coordinates (latitude/longitude) into real-world locations (country, city, street, etc). This process sends your coordinates to a Photon host, which may have privacy implications. To protect your data, you can deploy a local Photon instance using this chart.

### 1. Smart Load Balancer (Default: Enabled)

When `photon.enabled=true`, reverse geocoding is enabled and a proxy intelligently load-balances requests between multiple Photon hosts.

**Public Photon Instances (queried in round-robin):**

If a self-hosted Photon instance is enabled, it is always queried first. If it cannot resolve the location, a public instance is used as fallback. A default set of public hosts is provided and can be overwritten by setting `photon.gateway.hosts`.

### 2. Self-hosted Photon Instance (Default: Enabled)

When `photon.deploy=true`, a local Photon instance is deployed for maximum privacy.

- **Privacy:** Your location data stays private.
- **Resource Usage:** Photon uses OpenSearch, which is memory-intensive (recommended: 64GiB RAM for the full worldwide dataset).
- **Dataset Limiting:** You can restrict the dataset to your home country to reduce resource usage. Note: The local instance will not resolve locations outside the selected dataset.
- **Security:** Photon runs as a non-root user with a read-only root filesystem. Runtime files use ephemeral storage, while geodata persists in `/photon/data`.

**Combining Local and Public Instances:**
Deploying a smaller local Photon instance with public load balancing provides privacy for your home location, while still allowing geocoding for coordinates outside your country.

#### Example Configuration

```yaml
photon:
  enabled: true
  deploy: true
  config:
    country: "NL"  # Limit local data to Netherlands
```
