# Task

The Deployment `secure-site` in namespace `{{NS}}` serves HTTPS. Its nginx configuration
comes from the ConfigMap `secure-site-nginx` and currently accepts **TLSv1.2 and TLSv1.3**. The
certificate is in the Secret `secure-site-tls`, and the Service `secure-site` exposes it on
port 443.

1. Change the ConfigMap `secure-site-nginx` so that nginx accepts **only TLSv1.3**, and make
   sure the running Pods use the new configuration
2. On `{{CONTROLPLANE}}`, add the ClusterIP of the Service `secure-site` to `/etc/hosts` with the
   name **`{{HOST}}`**
3. Verify:

```bash
curl -vk --tls-max 1.2 https://{{HOST}}   # must fail
curl -vk --tlsv1.3 https://{{HOST}}      # must work
```

Docs: Concepts → Configuration → ConfigMaps
