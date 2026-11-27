# Effective security settings of container "agent": a field set on the container overrides the pod's.
.spec.template.spec as $p | ($p.securityContext // {}) as $ps
| ($p.containers[] | select(.name=="agent") | .securityContext // {}) as $cs
| def eff($k): if ($cs | has($k)) then $cs[$k] else $ps[$k] end;
  {runAsUser: eff("runAsUser"), runAsNonRoot: eff("runAsNonRoot"),
   ape: $cs.allowPrivilegeEscalation, drop: ($cs.capabilities.drop // []), rofs: $cs.readOnlyRootFilesystem}
