.spec.template.spec as $p | ($p.securityContext // {}) as $ps
| ($p.containers[] | select(.name=="heartbeat") | .securityContext // {}) as $cs
| def eff($k): if ($cs | has($k)) then $cs[$k] else $ps[$k] end;
  {rofs: $cs.readOnlyRootFilesystem, user: eff("runAsUser"), nonroot: eff("runAsNonRoot"), seccomp: (eff("seccompProfile").type // null)}
