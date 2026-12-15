# Upgrade guidelines

These upgrade guidelines only contain instructions for version upgrades which require manual modifications on the user's side.
If the version you want to upgrade to is not listed here, then there is nothing to do for you.
Just upgrade and enjoy.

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
