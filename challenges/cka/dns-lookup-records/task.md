# Task

In namespace `{{NS}}` there is a Pod `{{POD}}` and a Service `{{SVC}}` in front of it.

Using a temporary Pod with image **`busybox:1.36`** in namespace `{{NS}}`:

1. Run `nslookup` for the Service's **fully qualified domain name** and save the output to
   **`{{SVC_FILE}}`**
2. Run `nslookup` for the **Pod DNS record** of `{{POD}}` (the name built from its IP address)
   and save the output to **`{{POD_FILE}}`**

The files must be on the host you are working on (not inside a Pod).

Docs: Concepts → Services, Load Balancing, and Networking → DNS for Services and Pods
