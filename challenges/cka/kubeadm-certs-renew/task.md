# Task

An audit flagged the API server certificate of this kubeadm cluster. Work on `{{CONTROLPLANE}}`.

1. Use **`kubeadm`** to check the expiration of the cluster certificates and save the line for the
   **`apiserver`** certificate (as printed by kubeadm, before renewing) to **`{{OUTFILE}}`**.
2. Renew **only** the `apiserver` certificate with `kubeadm`.
3. Make sure the running kube-apiserver serves the **renewed** certificate.
4. The API server must be healthy afterwards.

Docs: Tasks → Administer a Cluster → Administration with kubeadm → Certificate Management with kubeadm
