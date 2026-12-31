# Upgrade guidelines

These upgrade guidelines only contain instructions for version upgrades which require manual modifications on the user's side.
If the version you want to upgrade to is not listed here, then there is nothing to do for you.
Just upgrade and enjoy.

## 0.165.1 to 0.165.2

The chart now sets a hardened `securityContext` by default: `podSecurityContext` (`runAsNonRoot: true`,
`runAsUser`/`runAsGroup: 65532`, `seccompProfile: RuntimeDefault`) and `targetAllocator.securityContext`
(`allowPrivilegeEscalation: false`, `readOnlyRootFilesystem: true`, all capabilities dropped).
The upstream image already runs as UID 65532 and does not write to its root filesystem, so no change is
needed with the default image. If you use a custom image that must run as root or write to its filesystem,
override these values, or set them to `null` to drop them entirely (an empty map `{}` is merged with the
defaults by Helm and does not remove them):

```yaml
podSecurityContext: null
targetAllocator:
  securityContext: null
```

## 0.165.0 to 0.165.1

`targetAllocator.extraEnvs` is now rendered with the `tpl` function. This allows env values to reference other values,
e.g. a `global` value shared with the collector chart. If you currently use any `{{ }}` syntax in `targetAllocator.extraEnvs`
it will now be rendered. To escape existing instances of {{ }}, use {{` <original content> `}}.

```yaml
global:
  clusterName: my-cluster

targetAllocator:
  extraEnvs:
    - name: OTEL_RESOURCE_ATTRIBUTES
      value: "k8s.cluster.name={{ .Values.global.clusterName }}"
```
