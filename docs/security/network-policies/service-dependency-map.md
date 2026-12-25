# FinServ Digital – Service Dependency Map

## 1. Purpose

This document identifies the 20 microservices across four application
domains and records their approved network communication dependencies.

The design follows a zero-trust model: communication is denied by default
and explicitly permitted only when justified.

## 2. Service Inventory

### Payments Domain
1. Payment Gateway
2. Transaction Processor
3. Settlement Engine
4. Refund Service
5. Recurring Payments Scheduler

### Risk and Compliance Domain
6. Fraud Detection Engine
7. AML Screening Service
8. Risk Scoring Engine
9. Compliance Reporting Service
10. Audit Log Aggregator

### Customer Domain
11. User Management Service
12. KYC Verification Service
13. Notification Service (Email/SMS/Push)
14. Customer Support Ticketing
15. Preference Manager

### Platform Domain
16. API Gateway
17. Service Registry
18. Configuration Service
19. Health Monitor
20. Report Generator

## 3. Dependencies Explicitly Defined by the Project Brief

| Source Service | Destination Service | Protocol / Port | Status |
|---|---|---|---|
| Payment Gateway | Transaction Processor | TCP 8443 | Implemented and connectivity-tested in sample environment |
| Payment Gateway | Fraud Detection Engine | TBD | Connection stated; port unspecified; approval required |
| Payment Gateway | Notification Service | TBD | Connection stated; port unspecified; approval required |

## 4. Explicitly Prohibited Example

| Source Service | Destination Service | Status |
|---|---|---|
| Payment Gateway | User Management Service | Not permitted by project example |
| Payment Gateway | Reporting Service | Not permitted by project example |

## 5. Dependencies Requiring Architecture Approval

The project brief does not specify the complete dependency list for the
remaining services.

The following connections must be confirmed before creating application
allow-rules:

- Transaction Processor dependencies
- Settlement Engine dependencies
- Refund Service dependencies
- Recurring Payments Scheduler dependencies
- AML Screening Service dependencies
- Risk Scoring Engine dependencies
- Compliance Reporting Service dependencies
- Audit Log Aggregator dependencies
- User Management Service dependencies
- KYC Verification Service dependencies
- Customer Support Ticketing dependencies
- Preference Manager dependencies
- API Gateway dependencies
- Service Registry dependencies
- Configuration Service dependencies
- Health Monitor dependencies
- Report Generator dependencies

Do not create application allow-rules for these dependencies until the
architecture team confirms the source, destination, protocol, port and
business justification.

## 6. Network Policy Design Rules

1. Default-deny ingress and egress for application namespaces.
2. Permit DNS egress to CoreDNS on UDP/TCP port 53.
3. Every approved application connection must have a matching source
   egress rule and destination ingress rule.
4. Use specific Pod and namespace selectors.
5. External dependencies must use approved specific CIDR ranges.
6. Never use unrestricted 0.0.0.0/0 egress as an application allow-rule.
7. Record the business justification and approved port for every rule.

## 7. Implementation Status

- Service inventory: Documented (20 services).
- Explicit project dependencies: Documented.
- Remaining dependencies: Awaiting architecture approval.
- Default-deny policies: Applied to all 12 application namespaces.
- DNS egress policies: Applied to all 12 application namespaces.
- NetworkPolicy-capable CNI: Calico installed on the separate
  finserv-platform-calico cluster.
- Payment Gateway sample workload: Deployed and Running.
- Transaction Processor sample workload: Deployed and Running.
- Transaction Processor ClusterIP Service: Created and endpoint verified.
- Payment Gateway egress policy: Applied and tested.
- Transaction Processor ingress policy: Applied and tested.
- Approved communication test: Successful over TCP 8443.
- Unauthorized communication test: Blocked as expected.
- Temporary test Pods: Removed after testing.

## 8. Important Implementation Limitations

The current sample workloads demonstrate NetworkPolicy enforcement.
They are not the complete production financial microservices.

The Transaction Processor sample uses Python HTTPServer on TCP port 8443.
The successful connectivity test used HTTP, not HTTPS. TLS encryption
has not been implemented or verified.

The Payment Gateway to Transaction Processor path is the only
application dependency implemented so far.

The Fraud Detection Engine and Notification Service connections remain
pending port confirmation and architecture approval.

NetworkPolicy enforcement was tested on the separate Calico cluster
named finserv-platform-calico. The original finserv-platform cluster
has not been replaced.

Kubernetes API dry-run validation alone does not prove traffic
enforcement. The successful and blocked connectivity tests provide
runtime evidence for the implemented sample path.
