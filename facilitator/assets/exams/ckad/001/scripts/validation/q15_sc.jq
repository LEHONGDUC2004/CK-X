.spec.template.spec as $p | ($p.securityContext // {}) as $ps
| ($p.containers[] | select(.name=="uploader") | .securityContext // {}) as $cs
| def eff($k): if ($cs | has($k)) then $cs[$k] else $ps[$k] end;
  "\(eff("runAsUser"))|\(eff("runAsGroup"))|\($ps.fsGroup)"
