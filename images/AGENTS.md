# Image conventions

Applies to everything under `images/`. One subdirectory per image, containing a
`Dockerfile` and usually a `README.md` documenting deviations from upstream.

## Version tagging

CI derives the image version from the **first line** of the Dockerfile:

```dockerfile
FROM ghcr.io/gchq/cyberchef:11.7.0 AS upstream
```

The tag on that first `FROM` line (here `11.7.0`) becomes the pushed image tag. Keep
the first line a plain `FROM <image>:<version>` and bump it when the underlying
application version changes. On pushes to `main` the image is also tagged `latest`;
PR builds are tagged `<version>-<branch>`.

## Dockerfile rules

- Multi-stage builds: build and patch dependencies must not end up in the final image.
- Minimal runtime base (e.g. alpine, nginx-unprivileged); no package managers,
  compilers, or debug tooling in the final stage.
- Run as a non-root user in the final stage.
- Images are built for linux/amd64 and linux/arm64 — do not assume a single
  architecture (no hardcoded arch-specific binaries or paths).
- Never bake secrets or credentials into build args, layers, or the image.
- Document changes from the upstream image in the directory's `README.md`
  (see `images/cyberchef/` as an example).