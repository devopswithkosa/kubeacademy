# Solution

```bash
ls ~/netpol-options/
cat ~/netpol-options/policy-{{OPEN}}.yaml   # ingress: [{}]  -> every source, every port: too open
cat ~/netpol-options/policy-{{WIDE}}.yaml   # {{WEB_NS}} namespace OR 172.16.0.0/16: too open
cat ~/netpol-options/policy-{{GOOD}}.yaml   # namespace {{WEB_NS}} AND app={{CLIENT}}, TCP 80 only

kubectl -n {{WEB_NS}} get pods --show-labels    # app={{CLIENT}}
kubectl apply -f ~/netpol-options/policy-{{GOOD}}.yaml
```

Verify:

```bash
kubectl -n {{WEB_NS}} exec deploy/{{CLIENT}} -- \
  curl -s -o /dev/null -w '%{http_code}\n' -m 5 http://{{API}}.{{DATA_NS}}     # 200
kubectl -n {{WEB_NS}} run probe --rm -i --restart=Never --image=curlimages/curl:8.10.1 -- \
  curl -s -m 3 http://{{API}}.{{DATA_NS}} || echo blocked                       # blocked
```

**Why:** once any policy selects the `{{API}}` Pods, only traffic that some policy allows
gets in. Policy {{OPEN}} allows every source. Policy {{WIDE}} has two `from` entries — any Pod in
`{{WEB_NS}}` **or** any address in `172.16.0.0/16`. Policy {{GOOD}} puts `namespaceSelector` and
`podSelector` in the **same** `from` entry, so a source must be in `{{WEB_NS}}` **and** carry
`app={{CLIENT}}`, and only on TCP 80. That's the smallest set that still lets the client through.

Docs: https://kubernetes.io/docs/concepts/services-networking/network-policies/#behavior-of-to-and-from-selectors
