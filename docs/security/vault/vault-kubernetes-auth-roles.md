\# Vault Kubernetes Authentication - Role Mapping



\## 1. Purpose



This document defines how Kubernetes workloads authenticate

to HashiCorp Vault and receive domain-specific policies.



These are proposed role mappings. They have not yet been

configured on a live Vault server.



\## 2. Authentication Method



Use Vault Kubernetes authentication.



Vault validates the Kubernetes ServiceAccount identity

and maps it to a Vault role.



The role attaches the appropriate Vault policy.



\## 3. Payment Gateway Development Example



| Setting | Value |

|---|---|

| Vault role | payments-dev |

| Kubernetes namespace | dev-payments |

| ServiceAccount | payment-gateway |

| Vault policy | payments-dev |

| Secret path | secrets/data/dev/payments/\* |



This mapping matches the Payment Gateway Injector example.



\## 4. Proposed Role and Policy Matrix



| Domain | Environment | Vault role | Vault policy |

|---|---|---|---|

| Payments | Development | payments-dev | payments-dev |

| Payments | Staging | payments-staging | payments-staging |

| Payments | Production | payments-prod | payments-prod |

| Risk | Development | risk-dev | risk-dev |

| Risk | Staging | risk-staging | risk-staging |

| Risk | Production | risk-prod | risk-prod |

| Customer | Development | customer-dev | customer-dev |

| Customer | Staging | customer-staging | customer-staging |

| Customer | Production | customer-prod | customer-prod |

| Platform | Development | platform-dev | platform-dev |

| Platform | Staging | platform-staging | platform-staging |

| Platform | Production | platform-prod | platform-prod |



\## 5. ServiceAccount Binding Requirements



Each Vault role must specify:



\- The exact Kubernetes ServiceAccount name.

\- The exact Kubernetes namespace.

\- The corresponding Vault policy.

\- An appropriate token TTL.

\- The permitted audience, where configured.



Do not use wildcard namespace or ServiceAccount bindings.



Production workloads must use separate identities from

Development and Staging workloads.



\## 6. Kubernetes Authentication Configuration



The Vault administrator must configure:



1\. Vault Kubernetes authentication.

2\. Kubernetes API connectivity and token validation.

3\. The appropriate authentication audience.

4\. Vault roles for approved workloads.

5\. Domain-specific policies.

6\. Token TTL and renewal settings.



The Vault server must securely validate Kubernetes

ServiceAccount tokens.



\## 7. Example Role Configuration



Illustrative Vault CLI command:



&#x20;   vault write auth/kubernetes/role/payments-dev \\

&#x20;     bound\_service\_account\_names=payment-gateway \\

&#x20;     bound\_service\_account\_namespaces=dev-payments \\

&#x20;     policies=payments-dev \\

&#x20;     ttl=1h



This command is a configuration example only.

It must not be executed until the Vault Kubernetes auth

method, server connectivity and required permissions

have been configured.



\## 8. Security Requirements



\- Never share ServiceAccount tokens.

\- Never use Vault root tokens in application Pods.

\- Restrict each role to its approved namespace and identity.

\- Attach only the required domain and environment policy.

\- Use short-lived tokens.

\- Audit authentication failures.

\- Do not grant Production access to Development identities.



\## 9. Implementation Status



Designed:



\- Kubernetes authentication role model.

\- Domain and environment policy mapping.

\- Payment Gateway Development role example.

\- ServiceAccount binding requirements.



Pending:



\- Vault server deployment.

\- Kubernetes authentication setup.

\- Role creation.

\- Policy attachment.

\- Authentication testing.

\- Secret retrieval testing.



No live Vault role has been created or tested as part

of this documentation work.
