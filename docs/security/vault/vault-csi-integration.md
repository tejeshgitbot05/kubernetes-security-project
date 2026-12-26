\# Vault CSI Provider Integration



\## 1. Purpose



This document describes an additional secrets-integration pattern

for the FinServ Digital Kubernetes platform.



The selected pattern is HashiCorp Vault integration through the

Secrets Store CSI Driver and a compatible Vault provider.



This is a design document. The CSI Driver and Vault provider have

not yet been installed or tested in the cluster.



\## 2. Architecture Components



\- Kubernetes application Pod.

\- Secrets Store CSI Driver.

\- Compatible Vault CSI provider.

\- Kubernetes ServiceAccount.

\- Vault Kubernetes authentication.

\- Vault role and domain-specific policy.

\- Vault KV version 2 secrets engine.



\## 3. Secret Retrieval Flow



1\. The application Pod requests a CSI-mounted secret volume.

2\. The CSI Driver invokes the configured Vault provider.

3\. The provider authenticates the workload.

4\. Vault validates the Kubernetes workload identity.

5\. Vault checks the role and attached policy.

6\. Vault returns only authorised secret values.

7\. The CSI Driver mounts the retrieved values as files.

8\. The application reads the mounted files.



\## 4. Example Secret Path



Proposed Payment Gateway Development path:



secrets/data/dev/payments/payment-gateway



This path is illustrative. The actual secret must be created

and approved before integration testing.



\## 5. Security Requirements



\- Use dedicated Kubernetes ServiceAccounts.

\- Enforce domain and environment-specific Vault policies.

\- Use TLS for communication with Vault.

\- Do not store credentials in Git or container images.

\- Restrict access to mounted secret volumes.

\- Avoid exposing secret values in application logs.

\- Configure and test secret rotation.

\- Monitor authentication and secret-access failures.



\## 6. Advantages



\- No Vault Agent sidecar is required.

\- Secrets are exposed to the application through mounted files.

\- Sidecar resource overhead can be reduced.

\- Applications can use file-based secret configuration.



\## 7. Limitations and Considerations



\- The Secrets Store CSI Driver must be installed.

\- A compatible Vault provider must be installed and configured.

\- Kubernetes workload authentication is still required.

\- Applications must read secrets from the mounted path.

\- Rotation behaviour depends on driver and provider configuration.

\- Applications must handle updated secret files correctly.

\- The CSI integration does not automatically guarantee that

&#x20; an application reloads changed credentials.



\## 8. Comparison with Vault Agent Sidecar Injector



| Feature | Vault Agent Injector | Vault CSI Provider |

|---|---|---|

| Delivery method | Agent-rendered files | CSI-mounted files |

| Sidecar | Yes | No Vault Agent sidecar |

| Integration | Pod annotations | CSI volume configuration |

| Authentication | Vault Agent | CSI provider |

| Rotation | Agent renewal and templates | Driver/provider rotation support |

| Resource overhead | Additional Agent container | CSI infrastructure overhead |



\## 9. Selection for FinServ Digital



Vault Agent Sidecar Injector is the primary pattern for this

project because it supports automatic secret rendering and

renewal through the Agent.



Vault CSI Provider is documented as the additional pattern

for workloads that prefer volume-based secret delivery.



The two patterns should be evaluated against application

requirements before production adoption.



\## 10. Implementation Status



Designed:



\- CSI integration architecture.

\- Secret retrieval flow.

\- Security requirements.

\- Integration comparison.



Not implemented or verified:



\- CSI Driver installation.

\- Vault provider installation.

\- Vault authentication for CSI workloads.

\- Secret mounting tests.

\- Secret rotation tests.

\- Application reload tests.
