# FinServ Digital - Day 4 RBAC Test Results



## 1. Objective



Verify Role-Based Access Control permissions for all six

personas using kubectl auth can-i.



## 2. Developer Tests



| Test | Development | Staging | Production |

|---|---|---|---|

| List Pods | Yes | Yes | No |

| Read Pod logs | Yes | Yes | No |

| Execute inside Pods | Yes | Yes | No |

| Read Secrets | No | No | No |



All four development and staging namespaces were checked.

All four production namespaces were checked.



Result: PASS



## 3. Namespace Administrator Tests



Identity:

system:serviceaccount:dev-platform:finserv-namespace-admin



| Test | Expected | Observed |

|---|---|---|

| Full access in dev-platform | Yes | Yes |

| Full access in prod-payments | No | No |

| Get cluster Nodes | No | No |



Result: PASS



Note: Currently assigned only to dev-platform.



## 4. CI/CD Service Account Tests



Identity:

system:serviceaccount:dev-platform:finserv-cicd



| Test | Expected | Observed |

|---|---|---|

| Create Deployment in dev-payments | Yes | Yes |

| Create Deployment in dev-platform | Yes | Yes |

| Create ConfigMap in dev-payments | Yes | Yes |

| Create Service in dev-payments | Yes | Yes |

| Create Deployment in staging-payments | No | No |

| Create Deployment in prod-payments | No | No |

| Read Secrets in dev-payments | No | No |



Result: PASS



## 5. Security Auditor Tests



Identity:

system:serviceaccount:prod-platform:finserv-security-auditor



| Test | Expected | Observed |

|---|---|---|

| List namespaces | Yes | Yes |

| List ClusterRoles | Yes | Yes |

| Create ClusterRoles | No | No |

| List NetworkPolicies across namespaces | Yes | Yes |

| Create NetworkPolicies in prod-payments | No | No |

| Read Secrets in prod-payments | No | No |



Result: PASS



## 6. Monitoring Service Account Tests



Identity:

system:serviceaccount:prod-platform:finserv-monitoring



| Test | Expected | Observed |

|---|---|---|

| List Pod metrics across all 12 namespaces | Yes | Yes |

| Read Secrets across all 12 namespaces | No | No |

| Read ConfigMaps across all 12 namespaces | No | No |



Result: PASS



## 7. Platform Administrator Test



Identity:

Group: finserv:platform-admins



| Test | Expected | Observed |

|---|---|---|

| Full cluster permission check | Yes | Yes |



Verification command:



kubectl auth can-i '\*' '\*' --as=platform-admin-test --as-group=finserv:platform-admins



Note: This verifies the RBAC group binding using impersonation.

Actual identity-provider group membership and MFA are separate

integration tasks.



## 8. Overall Result



All recorded permission checks produced the expected results.



The tests demonstrate:

- Namespace isolation.

- Developer restrictions from production.

- CI/CD separation from staging and production.

- Auditor read-only permissions.

- Monitoring metrics access without Secrets or ConfigMaps.

- Namespace Administrator isolation.



## 9. Environment Limitations



- Testing was performed on a local Kind Kubernetes cluster.

- Metrics Server uses --kubelet-insecure-tls for this local lab only.

- Production identity-provider integration and MFA are not configured here.

- Host-level audit log integration is outside Kubernetes RBAC.


