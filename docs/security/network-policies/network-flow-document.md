# FinServ Digital – Network Flow Document

## 1. Objective

This document describes the intended network communication model for the
20 FinServ Digital microservices across development, staging and production.

The design uses Kubernetes NetworkPolicies and a zero-trust approach.
All application traffic is denied by default unless explicitly authorised.

## 2. Network Architecture

The platform contains four application domains:

- Payments
- Risk and Compliance
- Customer
- Platform

Each domain has separate namespaces in development, staging and production.

NetworkPolicy enforcement has been implemented and tested on the separate
Kind cluster named finserv-platform-calico, using Calico as its CNI.

The original finserv-platform cluster remains separate and has not been
replaced.

## 3. Confirmed Communication Requirements

### 3.1 Payment Gateway to Transaction Processor

- Source: Payment Gateway
- Destination: Transaction Processor
- Protocol: TCP
- Destination port: 8443
- Direction: Payment Gateway egress and Transaction Processor ingress
- Status: Implemented and connectivity-tested in the sample environment.
- Rationale: Required payment transaction processing communication.

The Payment Gateway uses the transaction-processor ClusterIP Service.
The Service endpoint was verified as 192.168.193.136:8443 during testing.

The sample Transaction Processor uses Python HTTPServer. The successful
test used HTTP over TCP 8443. HTTPS/TLS encryption has not been implemented
or verified.

### 3.2 Payment Gateway to Fraud Detection Engine

- Source: Payment Gateway
- Destination: Fraud Detection Engine
- Protocol and port: TBD
- Status: Connection explicitly stated; port requires confirmation.
- Rationale: Fraud screening for payment activity.
- Implementation: Pending architecture approval.

### 3.3 Payment Gateway to Notification Service

- Source: Payment Gateway
- Destination: Notification Service
- Protocol and port: TBD
- Status: Connection explicitly stated; port requires confirmation.
- Rationale: Payment-related notifications.
- Implementation: Pending architecture approval.

## 4. Prohibited Communication Examples

The project brief explicitly states that:

- Payment Gateway must not communicate with User Management Service.
- Payment Gateway must not communicate with Reporting Service.

These paths must not be included in allow-rules.

## 5. DNS Communication

All application namespaces require DNS resolution.

- Source: Application Pods in the 12 application namespaces.
- Destination: CoreDNS Pods in kube-system.
- Destination selector: k8s-app=kube-dns
- Protocols: UDP and TCP
- Destination port: 53
- Policy direction: Egress
- Status: DNS policies applied to all 12 application namespaces.
- Validation: DNS resolution of kubernetes.default.svc.cluster.local
  succeeded from a test Pod.

Rationale: Services need DNS to resolve Kubernetes service names.

## 6. External Network Access

External access must be restricted to approved destination CIDR ranges.

Examples of possible external dependencies:

- Payment processor APIs
- Banking APIs
- Approved notification providers

The actual CIDR ranges are not provided in the project brief and must be
obtained from the relevant service owners or providers.

No unrestricted 0.0.0.0/0 application egress rule will be created.

Status: Pending external dependency and CIDR approval.

An attempted external connection to 1.1.1.1 was blocked by the default-deny
egress policy during the earlier test.

## 7. Default-Deny Security Model

Default-deny policies are applied to all 12 application namespaces.

Each policy:

- Selects all Pods in its namespace.
- Denies ingress unless explicitly allowed.
- Denies egress unless explicitly allowed.

DNS egress is separately allowed as an exception.

Status: Applied and verified on the Calico cluster.

## 8. Application Communication Policy Requirements

For every approved service-to-service connection:

1. Create an egress rule in the source namespace.
2. Create a matching ingress rule in the destination namespace.
3. Use precise namespace and Pod selectors.
4. Restrict the destination port and protocol.
5. Document the business reason for the connection.
6. Validate the NetworkPolicy manifest.
7. Test permitted and prohibited traffic at runtime.

### 8.1 Implemented Payment Communication

Two application-specific NetworkPolicies are applied in dev-payments:

- allow-payment-gateway-to-transaction-processor
  - Selects Payment Gateway Pods.
  - Allows egress to Transaction Processor Pods on TCP 8443.

- allow-payment-gateway-ingress
  - Selects Transaction Processor Pods.
  - Allows ingress from Payment Gateway Pods on TCP 8443.

Both policies use the application labels:
- app=payment-gateway
- app=transaction-processor

### 8.2 Runtime Test Results

| Test | Expected Result | Observed Result |
|---|---|---|
| Payment Gateway to Transaction Processor | Allowed | Successful HTTP response |
| Unauthorized test Pod to Transaction Processor | Blocked | Connection timed out |
| DNS resolution | Allowed | Successful |
| Unapproved external egress test | Blocked | Connection timed out |

The temporary unauthorized test Pod was deleted after testing.

Application-specific allow-rules for other services remain pending because
their complete dependencies, ports and labels require confirmation.

## 9. Environment Isolation

The platform has separate namespaces for development, staging and production.

Cross-environment communication is not permitted by default.

Any required cross-environment connection must be separately reviewed,
documented and explicitly authorised.

## 10. Validation and Enforcement Status

| Control | Status |
|---|---|
| 12 default-deny policies | Applied on Calico cluster |
| 12 DNS egress policies | Applied on Calico cluster |
| Service inventory | 20 services documented |
| Known payment dependencies | Documented |
| Payment Gateway sample workload | Running |
| Transaction Processor sample workload | Running |
| Transaction Processor ClusterIP Service | Created and endpoint verified |
| Payment Gateway egress policy | Applied and tested |
| Transaction Processor ingress policy | Applied and tested |
| Approved traffic test | Successful |
| Unauthorized traffic test | Blocked |
| Remaining service dependencies | Pending approval |
| External CIDR allow-rules | Pending approval |
| Policy-capable CNI | Calico installed on separate cluster |
| Actual traffic enforcement tests | Successful for implemented sample path |

## 11. Implementation Limitations

The original finserv-platform cluster uses kindnet and is not the cluster
used for the successful NetworkPolicy enforcement tests.

A separate cluster named finserv-platform-calico was created with Calico.
Runtime traffic tests were performed on that cluster.

The current sample workloads demonstrate NetworkPolicy enforcement.
They are not the complete production financial microservices.

The Transaction Processor sample uses Python HTTPServer on TCP port 8443.
The successful connectivity test used HTTP, not HTTPS. TLS encryption
has not been implemented or verified.

Only the Payment Gateway to Transaction Processor application path has
been implemented and tested.

The Fraud Detection Engine and Notification Service connections remain
pending port confirmation and architecture approval.

The tests demonstrate the implemented sample path only. They do not prove
that every service dependency or every namespace has been tested for all
possible traffic combinations.

This document does not claim PCI-DSS certification or production readiness.

## 12. Security Rationale

The design reduces unnecessary communication between microservices,
limits lateral movement, and supports least-privilege network access.

It also supports investigation of unauthorised traffic attempts and
provides documented evidence for security review.

The current implementation provides runtime evidence for the tested
NetworkPolicy controls, while unapproved dependencies remain restricted
until their requirements are confirmed.
