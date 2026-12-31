# Pod Security Standards – Exemption Register

## Application namespaces

| Namespace group | Policy | Exception status |
|---|---|---|
| dev-* | Privileged enforce, Baseline audit/warn | Development policy tier |
| staging-* | Baseline | No approved exemption recorded |
| prod-* | Restricted | No approved exemption recorded |

## System namespaces requiring review

| Namespace | Reason for review | Status |
|---|---|---|
| kube-system | Kubernetes control-plane components | Review required |
| kube-public | Kubernetes system namespace | Review required |
| kube-node-lease | Node lease management | Review required |
| kyverno | Policy engine components | Review required |
| local-path-storage | Storage provisioner | Review required |
| calico-system | Network plugin components | Review required |
| tigera-operator | Calico operator components | Review required |

## Formal Pod Security Admission exemptions

No formal exemptions have been verified or approved.

## Approval requirements

Any future exemption must document:
- Namespace or resource scope
- Technical justification
- Risk assessment
- Compensating security controls
- Owner and approval date
- Review or expiry date
