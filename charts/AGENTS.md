# Chart conventions

Applies to everything under `charts/`. Read the root `AGENTS.md` first for validation
commands, version-bump rules, and CI behavior.

## Standard chart structure

```
charts/<chart>/
├── Chart.yaml      # apiVersion v2, name, version, kubeVersion; dependencies if any
├── README.md       # installation and usage instructions
├── values.yaml     # default configuration
├── templates/      # Kubernetes manifests
│   ├── _helpers.tpl
│   └── ...
└── .helmignore
```

Every chart must have `Chart.yaml` (apiVersion v2, name, version), `values.yaml`, a
`templates/` directory (at least a Deployment and a Service where the application
needs them), and a `README.md`.

## Creating a new chart

1. Copy the structure of a similar existing chart for consistency.
2. Set name, version, description, and `kubeVersion` in `Chart.yaml`.
3. Configure `values.yaml` for the application.
4. Write the templates and a `README.md` with installation instructions and a values
   table.

## Label tiers

Goal: a chart-only change must never roll a workload unless the workload's own
container image changes. Chart metadata (`.Chart.Version`, `helm.sh/chart`) must never
appear in selectors or pod template labels.

Expose three label helpers per component:

- **`selectorLabels`** — immutable selectors only: `app.kubernetes.io/name` (the actual
  application name, not the chart name unless they are the same thing),
  `app.kubernetes.io/instance` (release name), `app.kubernetes.io/component` (stable
  role such as `frontend`, `backend`, `database`, `resolver`, `device-plugin`),
  `app.kubernetes.io/part-of`. Use for `spec.selector.matchLabels` and
  `volumeClaimTemplates[].metadata.labels`.
- **`podLabels`** — `spec.template.metadata.labels`: everything from `selectorLabels`
  plus `app.kubernetes.io/version` from the component's own image tag (or the upstream
  chart's app version when this chart wraps a dependency that owns the image). Never
  add `helm.sh/chart` here.
- **`objectLabels`** — top-level `metadata.labels` on every rendered object: everything
  from `podLabels` plus `app.kubernetes.io/managed-by` (`.Release.Service`) and
  `helm.sh/chart` (`<name>-<version>` with `+` replaced by `_`). This is the only place
  `helm.sh/chart` may appear.

File layout: shared chart-wide helpers in `templates/_helpers.tpl`, component-specific
helpers in `templates/<component>/_helpers.tpl`. Prefer explicit per-component helpers
over heavily parameterized reuse when the latter obscures the rendered labels.

Checklist before finishing:

- Selectors and pod template labels contain no chart-derived values.
- Pod template labels are unchanged when only the chart version changes.
- Every top-level rendered object gets `objectLabels` (or the largest safe subset).

## Workload defaults

- Resource requests and limits on every container.
- Liveness and readiness probes where the application supports them.
- `securityContext`: `runAsNonRoot`, drop capabilities, `readOnlyRootFilesystem` where
  feasible; `privileged`, `hostNetwork`, and `hostPath` only when genuinely required,
  with a comment explaining why.
- Persistent data via PVCs (or `volumeClaimTemplates` for StatefulSets), never
  ephemeral storage for durable state.
- Follow patterns already used in similar charts in this repo rather than introducing
  new conventions.