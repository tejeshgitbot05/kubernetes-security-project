# Kubernetes Namespace Hierarchy

## 1. Overview

The FinServ Digital Kubernetes platform is logically divided into three environments and four application domains.

The architecture contains 12 namespaces.

## 2. Environment Separation

### Development
- dev-payments
- dev-risk
- dev-customer
- dev-platform

Purpose: Development, integration and initial testing.

### Staging
- staging-payments
- staging-risk
- staging-customer
- staging-platform

Purpose: Pre-production testing and release validation.

### Production
- prod-payments
- prod-risk
- prod-customer
- prod-platform

Purpose: Hosting production financial microservices.

## 3. Application Domain Responsibilities

### Payments
Handles payment processing and transaction services.

### Risk
Handles fraud detection and risk assessment services.

### Customer
Handles customer profiles and customer-related services.

### Platform
Handles shared platform services such as monitoring and supporting infrastructure.

## 4. Security Boundaries

- Each environment has separate namespaces.
- Each application domain has its own namespace.
- RBAC controls access to namespace resources.
- NetworkPolicies restrict communication between workloads.
- ResourceQuotas control resource consumption.
- Pod Security Standards enforce workload security requirements.

## 5. Architecture Summary

Three environments multiplied by four application domains result in 12 namespaces.

Namespace separation provides logical isolation. It does not independently provide complete security isolation; RBAC, NetworkPolicies and workload security controls are also required.
