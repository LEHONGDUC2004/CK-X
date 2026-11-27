# Input: Deployment JSON. Output: "<kind>|<path>|<port>|<initialDelay>|<period>" for probe $p of container web.
.spec.template.spec.containers[] | select(.name=="web") as $c
| ($c[$p] // {}) as $pr
| ($pr.httpGet // $pr.tcpSocket // {}) as $h
| (if ($h.port|type)=="string" then ([$c.ports[]? | select(.name==$h.port) | .containerPort][0]) else $h.port end) as $port
| "\(if $pr.httpGet then "http" elif $pr.tcpSocket then "tcp" else "none" end)|\($h.path // "")|\($port)|\($pr.initialDelaySeconds // 0)|\($pr.periodSeconds // 10)"
