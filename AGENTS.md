# k8s-at-our-homes charts

Helm charts and custom container images for a home Kubernetes cluster. Charts are
published to GHCR as OCI artifacts and via a Helm repo index; images are published to
GHCR.

## Layout

- `charts/<chart>/` — one directory per chart (adguard, csi-addons, cyberchef, dawarich,
  gatus, generic-device-plugin, home-assistant, immich, mealie, opentherm-monitor)
- `images/<image>/` — custom container images, one directory per image with a `Dockerfile`
- `.github/workflows/` — CI: chart build (pull requests), image build (PRs and main),
  chart release (main)
- `.devcontainer/` — dev container definitions; the `opencode/` container has its own
  README covering the optional `AGENT_ENV_HOME` persistent config
- `renovate.json` — dependency automation

Chart-specific conventions live in `charts/AGENTS.md`; image conventions live in
`images/AGENTS.md`. Read those before working in those directories.

## Conventions

- PR titles must start with `[product-name]`, e.g. `[home-assistant] Add MQTT support`.
- Commit messages: imperative mood ("Add X", not "Added X"), prefixed with
  `[product-name]` when relevant.
- Keep changes small and focused; prefer automating anything repeatable over
  doing it by hand.
- Comment the *why*, not the *what*.

## Chart changes

Validate only the charts you modified:

```bash
# Build chart dependencies (charts with a dependencies: section, e.g. dawarich, gatus, immich)
helm dependency build charts/<chart>

# Render and lint
helm template <chart> charts/<chart>
helm lint charts/<chart>
```

Validate rendered manifests against Kubernetes schemas with kubeconform, including
CRDs from the public catalog:

```bash
helm template <chart> charts/<chart> | \
  kubeconform -summary -verbose \
  -schema-location default \
  -schema-location 'https://raw.githubusercontent.com/datreeio/CRDs-catalog/main/{{.Group}}/{{.ResourceKind}}_{{.ResourceAPIVersion}}.json'
```

**Always increment `version` in `Chart.yaml` when modifying an existing chart.** CI
fails the chart build if the version is unchanged compared to `main`. Brand-new charts
are exempt.

Update the chart's `README.md` when values or usage change.

## Image changes

Build only the images you modified:

```bash
docker build images/<image>/ -t test-<image>
```

## Dependencies and version updates

- Renovate owns all dependency updates: chart dependencies in `Chart.yaml`, image tags
  in `values.yaml`, and GitHub Actions versions. Do not update dependencies manually
  outside of Renovate PRs; Renovate bumps the chart `version` itself for those updates.
- If an external resource (Helm repo, container registry, URL) is blocked or
  unreachable, do not try to work around it. Skip the task or stop and ask for access.

## CI contract

- `chart-build.yaml` (pull request): for each changed chart — dependency build,
  template, lint, version-change check, then push to
  `oci://ghcr.io/<repo>/<chart>` as `<version>-<branch>`.
- `image-build.yaml` (PRs and pushes to main): multi-platform (linux/amd64,
  linux/arm64) build of each changed image; see `images/AGENTS.md` for tagging.
- `release.yaml` (push to main): chart-releaser publishes the Helm repo index and
  GitHub Releases, then pushes the packaged charts to `oci://ghcr.io/<repo>`.

## Security defaults

- Never hardcode secrets (passwords, tokens, API keys) in `values.yaml`, templates,
  Dockerfiles, or workflows. Use Kubernetes Secrets, an `existingSecret` pattern, or
  an external secret store.
- Least privilege for workloads: `runAsNonRoot`, dropped Linux capabilities,
  `readOnlyRootFilesystem` where feasible. `privileged`, `hostNetwork`, `hostPID`, and
  broad `hostPath` mounts only when the workload genuinely requires them, with a
  comment explaining why.
- Set resource requests and limits on every container; add liveness/readiness probes
  where the application supports them.
- Prefer HTTPS for external endpoints; pin GitHub Actions to a major version tag or
  commit SHA.

## Related

These `AGENTS.md` files are the single source of truth for agent guidance. GitHub
Copilot reads `AGENTS.md` natively and prefers it over `.github/` instruction files,
so no Copilot-specific instruction files are kept.