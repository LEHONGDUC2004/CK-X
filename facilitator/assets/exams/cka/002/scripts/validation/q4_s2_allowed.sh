#!/bin/bash
. "$(dirname "$0")/_lib.sh"
kubectl get networkpolicy default-deny -n db4 >/dev/null 2>&1 || fail "NetworkPolicy default-deny not found, so db4 is not isolated"
kubectl get netpol allow-app -n db4 -o json 2>/dev/null | ckx_jq -e '(.spec.podSelector | . == {matchLabels:{app:"db"}} or . == {matchExpressions:[{key:"app",operator:"In",values:["db"]}]}) and (.spec.ingress // [] | length>0) and all(.spec.ingress[]?;
  (.ports // [] | length>0 and all(.port==5432 and (.protocol // "TCP")=="TCP" and .endPort==null))
  and (.from // [] | length>0 and all((.podSelector // {})=={} and (.namespaceSelector | . != null and ([(.matchLabels // {}), (.matchExpressions // [])]
    | . == [{team:"app"},[]] or . == [{},[{key:"team",operator:"In",values:["app"]}]])))))' >/dev/null \
    || fail "allow-app must select the Pods app=db and allow only namespaces labeled team=app, only on TCP port 5432"
for _ in 1 2 3; do [[ $(kubectl exec client -n app4 -- curl -s -m 5 http://db.db4:5432 2>/dev/null) == db-ok ]] && exit 0; sleep 3; done
fail "the client in namespace app4 (team=app) cannot reach db.db4:5432"
