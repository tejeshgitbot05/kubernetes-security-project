# FinServ Digital - PCI-DSS v4.0 Control Mapping

## 1. Purpose

This document maps PCI-DSS v4.0 requirements to the security
controls proposed for the FinServ Digital Kubernetes platform.

The document supports the compliance demand scenario B3.1,
where the PCI-DSS audit timeline has been moved forward.

This is a working control-mapping draft. It is not evidence
of PCI-DSS certification or a formal compliance assessment.

## 2. Platform Scope

The platform design covers:

- Development, Staging and Production environments.
- Payments, Risk, Customer and Platform domains.
- Kubernetes namespace isolation.
- Pod Security Standards.
- ResourceQuotas and LimitRanges.
- RBAC and service account controls.
- NetworkPolicies and ingress security.
- HashiCorp Vault secrets management.
- Container image scanning and signing.
- Falco runtime threat detection.
- Kubernetes audit logging and centralised monitoring.

The current implementation uses one local three-node Kind
cluster. The three independent environment clusters described
in the architecture document are a proposed production design.

## 3. PCI-DSS Control Mapping

### Requirement 1 - Install and Maintain Network Security Controls

**Objective:** Restrict and control network traffic.

**Mapped Kubernetes controls:**
- Default-deny NetworkPolicies.
- Explicit ingress and egress allow rules.
- CNI network policy enforcement using Calico or Cilium.
- Ingress controller and Web Application Firewall.
- Environment and namespace network segmentation.

**Implementation status:** Planned. Namespace separation exists,
but the complete NetworkPolicy implementation is pending.

**Evidence required:** NetworkPolicy YAML files, network-flow
diagram and connectivity test results.

### Requirement 2 - Apply Secure Configurations to All System Components

**Objective:** Securely configure infrastructure and software.

**Mapped Kubernetes controls:**
- Pod Security Standards.
- Restricted security contexts.
- Non-root containers.
- Read-only root filesystems.
- Dropped Linux capabilities.
- RuntimeDefault seccomp profiles.
- CIS Kubernetes Benchmark and kube-bench assessments.
- OPA/Gatekeeper admission policies.

**Implementation status:** Partially implemented. PSS labels
and a restricted Pod template have been applied. The current
namespace PSS configuration requires alignment with the
project's environment-specific policy requirements.

**Evidence required:** PSS namespace labels, restricted Pod YAML,
verification output and kube-bench report.

### Requirement 3 - Protect Stored Account Data

**Objective:** Protect stored cardholder and account data.

**Mapped Kubernetes and infrastructure controls:**
- HashiCorp Vault Transit encryption.
- Kubernetes etcd encryption at rest.
- PersistentVolume encryption.
- Controlled access to secrets.
- Secure deletion procedures.

**Implementation status:** Planned. Vault integration and
storage encryption evidence are not yet available.

**Evidence required:** Vault configuration, encryption settings,
storage encryption evidence and access-control policies.

### Requirement 4 - Protect Cardholder Data with Strong Cryptography During Transmission

**Objective:** Protect sensitive information while it is
transmitted across networks.

**Mapped controls:**
- TLS for external application traffic.
- TLS certificates at the ingress layer.
- Mutual TLS between services through a service mesh.
- Secure certificate and key management.

**Implementation status:** Planned.

**Evidence required:** TLS configuration, certificate details,
service-mesh mTLS configuration and connection tests.

### Requirement 5 - Protect All Systems and Networks from Malicious Software

**Objective:** Prevent, detect and respond to malware.

**Mapped controls:**
- Trivy container image vulnerability scanning.
- Falco runtime threat detection.
- Restricted Pod security configuration.
- Container image admission policies.
- Security monitoring and alerting.

**Implementation status:** Tools are installed locally,
but complete scanning pipelines and Falco runtime rules
are pending.

**Evidence required:** Trivy reports, Falco rules, runtime
alerts and admission-policy test results.

### Requirement 6 - Develop and Maintain Secure Systems and Software

**Objective:** Maintain secure application development
and deployment processes.

**Mapped controls:**
- Trivy vulnerability scanning in CI/CD.
- Cosign image signing.
- Admission control for vulnerable or unsigned images.
- Software Bill of Materials generation.
- Dependency scanning.
- Secure Dockerfile and container build practices.

**Implementation status:** Tools are installed, but complete
CI/CD integration and enforcement are pending.

**Evidence required:** Pipeline configuration, Trivy reports,
Cosign verification output, SBOM and admission-policy results.

### Requirement 7 - Restrict Access to System Components by Business Need-to-Know

**Objective:** Enforce least-privilege access.

**Mapped controls:**
- Kubernetes RBAC Roles and RoleBindings.
- Namespace isolation.
- Least-privilege service accounts.
- Vault policies restricting secret access.
- Separate access permissions for engineering personas.

**Implementation status:** Namespace separation exists.
The six-persona RBAC implementation is pending.

**Evidence required:** Role YAML files, RoleBinding YAML files,
access-control matrix and kubectl auth can-i test results.

### Requirement 8 - Identify Users and Authenticate Access

**Objective:** Identify and authenticate users and workloads.

**Mapped controls:**
- OIDC integration for user authentication.
- Kubernetes ServiceAccounts.
- Workload identity.
- Short-lived authentication credentials.
- MFA for administrative access.

**Implementation status:** Planned.

**Evidence required:** Authentication configuration,
ServiceAccount definitions, identity integration and MFA policy.

### Requirement 9 - Restrict Physical Access to Cardholder Data

**Objective:** Prevent unauthorised physical access to systems
and infrastructure containing cardholder data.

**Mapped controls and responsibilities:**
- Physical data-centre access restrictions.
- Cloud-provider facility security.
- Hardware and infrastructure access controls.
- Restricted access to physical servers and storage.

**Implementation status:** Outside the scope of the local
Kind implementation. This requires infrastructure-provider
and organisational security evidence.

**Evidence required:** Data-centre security documentation,
physical access policies and provider assurance reports.

### Requirement 10 - Log and Monitor All Access to System Components

**Objective:** Record and monitor access to critical systems.

**Mapped controls:**
- Kubernetes API server audit logging.
- Falco runtime security alerts.
- Centralised logging using Loki or EFK.
- SIEM integration.
- Monitoring and alert routing.

**Implementation status:** Planned. Audit policy and
runtime monitoring integration remain pending.

**Evidence required:** Audit policy YAML, sample audit logs,
Falco rules, alert records and centralised logging evidence.

### Requirement 11 - Test Security of Systems and Networks Regularly

**Objective:** Identify vulnerabilities through regular testing.

**Mapped controls:**
- kube-bench CIS Kubernetes Benchmark assessment.
- kube-hunter security testing.
- Trivy vulnerability scanning.
- Network policy validation.
- Penetration testing.
- Chaos and resilience testing.

**Implementation status:** Trivy is installed locally.
The remaining security testing and reporting are pending.

**Evidence required:** kube-bench report, kube-hunter results,
vulnerability reports, penetration test records and remediation
evidence.

### Requirement 12 - Support Information Security with Organisational Policies

**Objective:** Maintain security policies and operational
procedures across the organisation.

**Mapped controls and responsibilities:**
- Kubernetes security standards.
- RBAC and access review procedures.
- Incident response playbooks.
- Backup and disaster recovery procedures.
- Developer onboarding and security guidance.
- Change management and security review processes.

**Implementation status:** Partially planned. The architecture
and initial security documentation exist. Operational policies
and incident response documentation remain pending.

**Evidence required:** Security policies, incident response
playbook, access review records, backup procedures and
developer onboarding guide.

## 4. Current Implementation Summary

| Control Area | Current Status |
|---|---|
| Namespace isolation | Implemented locally |
| ResourceQuotas | Implemented locally |
| LimitRanges | Implemented locally |
| Pod Security Standards | Partially implemented |
| Restricted Pod template | Implemented and tested |
| NetworkPolicies | Pending |
| RBAC | Pending |
| Vault integration | Pending |
| TLS and mTLS | Pending |
| Trivy scanning | Tool installed; pipeline pending |
| Cosign signing | Tool installed; pipeline pending |
| Falco monitoring | Pending |
| Audit logging | Pending |
| Centralised observability | Pending |
| Physical security | Infrastructure responsibility |

## 5. Compliance Limitations

Kubernetes controls support PCI-DSS compliance but do not
independently establish PCI-DSS compliance.

The organisation must also address application security,
cardholder data handling, cryptographic key management,
physical security, personnel policies and other applicable
requirements.

The local Kind cluster is a student implementation environment.
It does not demonstrate production-grade high availability,
multi-zone resilience or PCI-DSS certification.

All controls must be implemented, tested and supported
by appropriate evidence before a formal compliance assessment.

## 6. Conclusion

This mapping establishes the relationship between the
FinServ Digital Kubernetes security architecture and
PCI-DSS v4.0 requirements.

Implementation status and evidence will be updated as
the remaining project tasks are completed.

This document is a working compliance deliverable and
must not be interpreted as a certification statement.
