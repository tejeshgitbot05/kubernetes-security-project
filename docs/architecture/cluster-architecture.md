# FinServ Digital - Kubernetes Cluster Architecture

## 1. Project Overview

This document describes the proposed Kubernetes architecture for
FinServ Digital's financial microservices platform.

The architecture separates Development, Staging and Production
into independent Kubernetes clusters.

The objective is to improve security isolation, operational
reliability, scalability and compliance readiness.

## 2. Cluster Topology

Three independent Kubernetes clusters are proposed:

### Development Cluster
- Purpose: Application development and initial testing.
- Independent Kubernetes control plane.
- System node pool for platform components.
- Application node pool for microservices.
- Four namespaces: dev-payments, dev-risk,
  dev-customer and dev-platform.

### Staging Cluster
- Purpose: Integration, performance and pre-production testing.
- Independent Kubernetes control plane.
- System node pool for platform components.
- Application node pool for microservices.
- Four namespaces: staging-payments, staging-risk,
  staging-customer and staging-platform.

### Production Cluster
- Purpose: Live financial microservices and transactions.
- Independent highly available Kubernetes control plane.
- Three control-plane nodes distributed across separate
  availability zones in the proposed production deployment.
- System node pool for platform components.
- Application node pool for financial microservices.
- Optional dedicated node pools for sensitive workloads.
- Four namespaces: prod-payments, prod-risk,
  prod-customer and prod-platform.

## 3. Node Pool Strategy

### System Node Pool
Hosts Kubernetes and essential platform services,
including monitoring agents, DNS and security components.

### Application Node Pool
Hosts business microservices belonging to Payments,
Risk, Customer and Platform domains.

### Production Dedicated Node Pools
Additional pools may be introduced for sensitive,
high-resource or specialised workloads.

Node isolation will be supported through node labels,
taints, tolerations and workload scheduling policies.

## 4. Namespace Hierarchy

Each environment contains four application domains.

Development:
- dev-payments
- dev-risk
- dev-customer
- dev-platform

Staging:
- staging-payments
- staging-risk
- staging-customer
- staging-platform

Production:
- prod-payments
- prod-risk
- prod-customer
- prod-platform

Namespace isolation will be reinforced through RBAC,
NetworkPolicies, ResourceQuotas and Pod Security Standards.

## 5. Network Boundaries

1. External users access applications through HTTPS.
2. A Web Application Firewall (WAF) filters incoming traffic.
3. An external load balancer routes approved traffic.
4. Traffic enters the appropriate environment cluster
   through its ingress layer.
5. Kubernetes Services route traffic to application Pods.
6. NetworkPolicies restrict communication between namespaces.
7. Egress controls restrict outbound workload communication.
8. Development and staging must not have unrestricted
   access to production workloads or databases.

Each environment has an independent network boundary.
Production access is restricted to authorised operators
and approved deployment pipelines.

## 6. High Availability Design

The production architecture proposes:

- Three Kubernetes control-plane nodes.
- Control-plane nodes distributed across three availability zones.
- A load-balanced Kubernetes API endpoint.
- An etcd quorum with three members.
- Multiple worker nodes across availability zones.
- Replicated application workloads.
- Pod anti-affinity and topology spread constraints.
- Health checks and automated workload rescheduling.
- Backups of etcd and persistent application data.

Three etcd members provide quorum when one member is unavailable.
This design requires independent infrastructure and failure domains.

Development and staging may use smaller, cost-optimised
cluster configurations.

## 7. Security Architecture

- Environment-separated Kubernetes clusters.
- Least-privilege RBAC.
- Default-deny NetworkPolicies.
- Pod Security Standards with restricted enforcement.
- HashiCorp Vault for secrets management.
- Trivy for container vulnerability scanning.
- Cosign for container image signing.
- Falco for runtime threat detection.
- Centralised monitoring and audit logging.

## 8. Local Implementation and Limitations

The current student implementation uses a local three-node
Kind cluster named finserv-platform.

The local cluster demonstrates Kubernetes configuration,
namespace isolation and security controls.

It does not represent three independent environment clusters.
It does not provide production-grade control-plane HA,
multi-zone failure tolerance or PCI-DSS certification.

The three-environment architecture described above is
the proposed production design.

## 9. Architecture Summary

The recommended architecture separates development,
staging and production into independent clusters.

Each environment contains four application namespaces.
System and application workloads use separate node pools.
Network boundaries, RBAC and security policies provide
additional protection.

The production environment uses a proposed highly available
control plane distributed across three availability zones.
