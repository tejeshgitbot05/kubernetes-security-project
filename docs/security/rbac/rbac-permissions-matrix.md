# FinServ Digital - Kubernetes RBAC Permissions Matrix



## 1. Purpose



This document defines the Role-Based Access Control (RBAC)

permissions implemented for the FinServ Digital Kubernetes

platform across development, staging, and production.



The design follows the principle of least privilege.



## 2. Namespace Structure



| Environment | Namespaces |

|---|---|

| Development | dev-payments, dev-risk, dev-customer, dev-platform |

| Staging | staging-payments, staging-risk, staging-customer, staging-platform |

| Production | prod-payments, prod-risk, prod-customer, prod-platform |



## 3. RBAC Personas



### 3.1 Platform Administrator



- Cluster-wide administrative permissions.

- Can manage cluster resources and RBAC.

- Uses ClusterRole and ClusterRoleBinding.

- Bound to group: finserv:platform-admins.

- Group membership and MFA must be managed through the identity provider.

- Intended for a small, controlled administrator group.



### 3.2 Namespace Administrator



- Full permissions inside assigned namespace.

- Can manage workloads, Services, ConfigMaps, and Secrets.

- Cannot access other namespaces.

- Cannot access cluster-scoped resources.

- Current implementation: dev-platform.

- The Role and RoleBinding can be replicated for other assigned namespaces when required.



### 3.3 Developer



- Can view Pods, Services, and Deployments in development and staging.

- Can view Pod logs in development and staging.

- Can execute commands inside Pods in development and staging.

- Cannot access production workloads.

- Cannot read Secrets in any namespace.



### 3.4 CI/CD Service Account



- Can create and update Deployments, Services, and ConfigMaps.

- Bound separately to the four development namespaces.

- Cannot access staging or production through these bindings.

- Cannot access Secrets.



### 3.5 Security Auditor



- Read-only access across namespaces.

- Can view Pods, Services, Namespaces, NetworkPolicies, and RBAC resources.

- Cannot create or modify ClusterRoles.

- Cannot create NetworkPolicies.

- Cannot read Secrets.

- Host and node audit-log access requires a separate audit logging backend and integration.



### 3.6 Monitoring Service Account



- Can view Pod and Node resources.

- Can read Pod and Node metrics through the metrics.k8s.io API.

- Has metrics visibility across all 12 namespaces.

- Cannot read Secrets or ConfigMaps.



## 4. Permission Matrix



| Persona | Development | Staging | Production | Cluster Scope |

|---|---|---|---|---|

| Platform Administrator | Full | Full | Full | Full |

| Namespace Administrator | Full in dev-platform only | No | No | No |

| Developer | Read, logs, exec | Read, logs, exec | No access | No |

| CI/CD | Deploy workloads and manage ConfigMaps/Services | No | No | No |

| Security Auditor | Read-only | Read-only | Read-only | Selected read-only resources |

| Monitoring | Metrics and resource visibility | Metrics and resource visibility | Metrics and resource visibility | Nodes and metrics API |



## 5. Service Accounts



| Service Account | Namespace |

|---|---|

| finserv-cicd | dev-platform |

| finserv-developer | dev-platform |

| finserv-namespace-admin | dev-platform |

| finserv-security-auditor | prod-platform |

| finserv-monitoring | prod-platform |



## 6. Verification



Permissions were checked using:



kubectl auth can-i



Verified results include:



- Developer can list Pods in development and staging.

- Developer cannot list Pods in production.

- Developer can execute inside Pods in development and staging.

- Developer cannot execute inside Pods in production.

- Developer cannot read Secrets across all 12 namespaces.

- Namespace Administrator has full access in dev-platform only.

- Security Auditor has read-only access to selected cluster resources.

- Monitoring can list Pod metrics across all 12 namespaces.

- Monitoring cannot read Secrets or ConfigMaps across all 12 namespaces.



## 7. Security Limitations and Operational Notes



- Platform Administrator group membership and MFA are external identity-provider responsibilities.

- Namespace Administrator is currently configured only in dev-platform.

- Metrics Server provides Kubernetes resource metrics; it is not a replacement for a complete Prometheus and Grafana monitoring stack.

- The Metrics Server configuration uses --kubelet-insecure-tls for the local Kind lab only. This must not be carried into production.

- Kubernetes RBAC does not itself grant access to host-level audit log files. A separate audit logging solution is required.



## 8. Conclusion



The RBAC implementation separates administrative, development,

deployment, auditing, and monitoring responsibilities.



Permission verification demonstrates namespace isolation,

production restrictions, and protection of sensitive resources.


