
# FinServ Digital – Network Flow Diagram

## 1. Network Architecture

The diagram represents the intended 20-microservice architecture and distinguishes implemented communication from proposed or unapproved paths.

```mermaid
flowchart TD
    Client["External Client"]
    APIGW["API Gateway - Proposed entry"]

    subgraph Payments["Payments Domain"]
        PG["Payment Gateway"]
        TP["Transaction Processor"]
        SE["Settlement Engine"]
        RS["Refund Service"]
        RPS["Recurring Payments Scheduler"]
    end

    subgraph Risk["Risk and Compliance Domain"]
        FDE["Fraud Detection Engine"]
        AML["AML Screening Service"]
        RSE["Risk Scoring Engine"]
        CR["Compliance Reporting Service"]
        ALA["Audit Log Aggregator"]
    end

    subgraph Customer["Customer Domain"]
        UM["User Management Service"]
        KYC["KYC Verification Service"]
        NS["Notification Service"]
        CST["Customer Support Ticketing"]
        PM["Preference Manager"]
    end

    subgraph Platform["Platform Domain"]
        SR["Service Registry"]
        CS["Configuration Service"]
        HM["Health Monitor"]
        RG["Report Generator"]
    end

    DNS["CoreDNS - UDP/TCP 53"]
    EXT["Approved External APIs - Specific CIDRs"]
    DENY["Default Deny - Ingress and Egress"]

    Client -. "Proposed" .-> APIGW
    APIGW -. "Dependencies TBD" .-> PG

    PG -->|"TCP 8443 - Implemented and tested"| TP
    PG -. "Port TBD - Approval pending" .-> FDE
    PG -. "Port TBD - Approval pending" .-> NS

    DENY -. "Applied to all 12 namespaces" .-> Payments
    DENY -. "Applied to all 12 namespaces" .-> Risk
    DENY -. "Applied to all 12 namespaces" .-> Customer
    DENY -. "Applied to all 12 namespaces" .-> Platform

    Payments -. "DNS UDP/TCP 53 - Allowed" .-> DNS
    Risk -. "DNS UDP/TCP 53 - Allowed" .-> DNS
    Customer -. "DNS UDP/TCP 53 - Allowed" .-> DNS
    Platform -. "DNS UDP/TCP 53 - Allowed" .-> DNS

    Payments -. "CIDRs pending approval" .-> EXT
```

## 2. Implemented Runtime Test Environment

- Kubernetes cluster: finserv-platform-calico
- CNI: Calico
- Namespace: dev-payments
- Payment Gateway: Sample Deployment
- Transaction Processor: Sample Deployment
- Service: transaction-processor (ClusterIP)
- Application port: TCP 8443

## 3. Runtime Validation

| Communication | Result |
|---|---|
| Payment Gateway to Transaction Processor | Allowed |
| Unauthorized Pod to Transaction Processor | Blocked |
| DNS resolution | Successful |
| Unapproved external egress test | Blocked |

## 4. Important Limitations

- The successful application test used HTTP, not HTTPS.
- TLS encryption has not been implemented or verified.
- Fraud Detection Engine and Notification Service ports remain TBD.
- Other microservice dependencies require architecture approval.
- External CIDR ranges remain unapproved.
- The diagram represents the intended architecture, not a claim that all 20 production microservices have been deployed.
- NetworkPolicy enforcement was tested on the separate Calico cluster.
