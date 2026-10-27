#!/usr/bin/env bash
source "${KA_LIB:?run via ./lab}/checks.sh"

AS="system:serviceaccount:$NS:$SA"
can() { [[ "$(kubectl auth can-i "$@" --as="$AS" 2>/dev/null)" == yes ]]; }

verbs_only_create() {
  local v
  v=$(jp "clusterrole/$ROLE" "" '{range .rules[*]}{range .verbs[*]}{@}{"\n"}{end}{end}' | sort -u)
  [[ "$v" == create ]]
}
resources_ok() {
  local r
  r=$(jp "clusterrole/$ROLE" "" '{range .rules[*]}{range .resources[*]}{@}{"\n"}{end}{end}' | sort -u | paste -sd, -)
  [[ "$r" == daemonsets,deployments,statefulsets ]]
}
# Does any ClusterRoleBinding hand $ROLE (or anything) to the ServiceAccount?
sa_in_crb() {
  kubectl get clusterrolebindings \
    -o jsonpath='{range .items[*]}{range .subjects[*]}{.kind}/{.namespace}/{.name}{"\n"}{end}{end}' 2>/dev/null |
    grep -qx "ServiceAccount/$NS/$SA"
}

check    "ClusterRole '$ROLE' exists"                          kubectl get clusterrole "$ROLE"
check    "'$ROLE' allows only the verb 'create'"               verbs_only_create
check    "'$ROLE' covers deployments, statefulsets, daemonsets (only)" resources_ok
check    "ServiceAccount '$SA' exists in '$NS'"                kubectl -n "$NS" get serviceaccount "$SA"
check_eq "RoleBinding '$BINDING' references ClusterRole '$ROLE'" "ClusterRole/$ROLE" \
  jp "rolebinding/$BINDING" "$NS" '{.roleRef.kind}/{.roleRef.name}'
check_sh "RoleBinding '$BINDING' binds ServiceAccount $NS/$SA" '
  jp "rolebinding/$BINDING" "$NS" "{range .subjects[*]}{.kind}/{.namespace}/{.name}{\"\\n\"}{end}" |
    grep -qx "ServiceAccount/$NS/$SA"
'
check_sh "$SA can create deployments, statefulsets and daemonsets in '$NS'" '
  can create deployments.apps -n "$NS" && can create statefulsets.apps -n "$NS" && can create daemonsets.apps -n "$NS"
'

guard_sh "$SA cannot create deployments in 'default'"          '! can create deployments.apps -n default'
guard_sh "$SA cannot delete deployments in '$NS'"              '! can delete deployments.apps -n "$NS"'
guard_sh "$SA cannot create pods in '$NS'"                     '! can create pods -n "$NS"'
guard_sh "No ClusterRoleBinding grants rights to $SA"          '! sa_in_crb'

checks_done
