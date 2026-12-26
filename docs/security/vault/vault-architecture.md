# FinServ Digital - HashiCorp Vault Integration Architecture

## 1. Purpose

This document defines the secrets-management architecture for the
FinServ Digital Kubernetes platform.

The design uses HashiCorp Vault to protect application credentials,
API keys, certificates and other sensitive configuration.

This is an architecture and implementation specification.
Vault deployment and live application integration are not yet
claimed as completed.

## 2. Architecture Objectives

- Centralise application secrets in HashiCorp Vault.
- Avoid storing plaintext credentials in Git repositories.
- Avoid distributing long-lived Vault tokens to applications.
- Authenticate workloads using Kubernetes ServiceAccounts.
- Enforce least-privilege access through Vault policies.
- Separate access by application domain and environment.
- Maintain an auditable record of Vault operations.
- Reduce manual secrets-injection steps for developers.

## 3. Application Domains and Environments

The platform contains four application domains:

| Domain | Development | Staging | Production |
|---|---|---|---|
| Payments | dev-payments | staging-payments | prod-payments |
| Risk | dev-risk | staging-risk | prod-risk |
| Customer | dev-customer | staging-customer | prod-customer |
| Platform | dev-platform | staging-platform | prod-platform |

Each domain receives its own Vault policy boundaries.
Development, staging and production access must remain separate.

## 4. High-Level Architecture

Application Pod
    |
    | Kubernetes ServiceAccount JWT
    v
Vault Kubernetes Authentication
    |
    | Authentication and role validation
    v
Vault Policy Enforcement
    |
    | Domain and environment-specific permissions
    v
Vault KV v2 Secrets Engine
    |
    | Approved secret data
    v
Vault Agent Sidecar
    |
    | Rendered secret files in shared memory volume
    v
Application Container

The application reads the rendered secret file.
The application does not need a long-lived Vault token.

## 5. Secret Storage Design

Use a KV version 2 secrets engine named secrets.

Proposed path structure:

- secrets/data/dev/payments/*
- secrets/data/staging/payments/*
- secrets/data/prod/payments/*

- secrets/data/dev/risk/*
- secrets/data/staging/risk/*
- secrets/data/prod/risk/*

- secrets/data/dev/customer/*
- secrets/data/staging/customer/*
- secrets/data/prod/customer/*

- secrets/data/dev/platform/*
- secrets/data/staging/platform/*
- secrets/data/prod/platform/*

These are proposed secret paths.
Actual secret names and application dependencies require confirmation
from the application architecture team.

Example secret categories:

- Database credentials
- External API credentials
- Application signing keys
- Service-specific credentials

Do not put actual passwords, private keys or API tokens in this
architecture document.

## 6. Vault Authentication

Use Vault Kubernetes authentication.

Each workload must use a dedicated Kubernetes ServiceAccount
with the minimum permissions required.

Authentication flow:

1. A Pod starts with its assigned ServiceAccount.
2. Vault Agent obtains the Pod's Kubernetes identity token.
3. Vault validates the token using Kubernetes authentication.
4. Vault maps the authenticated identity to a Vault role.
5. The Vault role attaches the appropriate domain policy.
6. Vault Agent retrieves only the permitted secrets.
7. Vault Agent renders secrets into a shared memory-backed volume.
8. The application reads the rendered files.

Do not use static Vault root tokens in application Pods.

Production workloads must not reuse development identities.

## 7. Vault Policy Boundaries

Each application domain must have separate policies.

Proposed policy files:

- payments-dev.hcl
- payments-staging.hcl
- payments-prod.hcl
- risk-dev.hcl
- risk-staging.hcl
- risk-prod.hcl
- customer-dev.hcl
- customer-staging.hcl
- customer-prod.hcl
- platform-dev.hcl
- platform-staging.hcl
- platform-prod.hcl

Policy principles:

- Payments identities must not read Risk secrets.
- Risk identities must not read Customer secrets.
- Development identities must not read Production secrets.
- Staging identities must not read Production secrets.
- Applications must not receive secret-management administration
  privileges.
- Secret deletion and policy modification must be restricted to
  authorised administrators.

For KV v2, policies must distinguish data and metadata API paths.
The policy files will be maintained separately under k8s/vault.

## 8. Primary Integration Pattern: Vault Agent Sidecar Injector

The primary integration pattern is the Vault Agent Sidecar Injector.

Components:

- Vault Agent Injector admission webhook.
- Application Pod.
- Vault Agent sidecar container.
- Shared memory-backed volume.
- Kubernetes ServiceAccount.
- Vault Kubernetes authentication role.

Expected behaviour:

1. The application Pod includes Vault Agent Injector annotations.
2. The injector adds the Vault Agent sidecar and shared volume.
3. The Agent authenticates to Vault using the workload identity.
4. The Agent retrieves authorised secrets.
5. The Agent renders secret values into files.
6. The application reads the files from the shared volume.
7. The Agent renews or re-renders secrets according to configuration.

Security requirements:

- Use a memory-backed volume for rendered secrets.
- Do not write secret values to container images or Git.
- Restrict volume access to the required containers.
- Use TLS for Vault communication.
- Configure appropriate token TTL and renewal behaviour.
- Ensure applications handle secret rotation correctly.
- Never expose secret values in application logs.

## 9. Additional Integration Pattern: Vault CSI Provider

The additional pattern is the Vault CSI integration.

The Secrets Store CSI Driver and a compatible Vault provider
mount authorised secrets into application Pods as files.

Expected flow:

1. The Pod requests a CSI-mounted secret volume.
2. The CSI driver invokes the configured Vault provider.
3. The provider authenticates the workload.
4. Vault authorises access using the assigned policy.
5. The secret is mounted into the Pod filesystem.
6. The application reads the mounted file.

Advantages:

- No Vault Agent sidecar is required.
- Secrets are delivered through the volume interface.
- It can reduce per-Pod sidecar resource overhead.

Considerations:

- CSI driver and Vault provider installation are required.
- Rotation behaviour must be configured and tested.
- Applications must handle updated mounted files.
- The integration still requires correct workload authentication
  and Vault policy enforcement.

## 10. Security and Audit Controls

- Enable Vault audit devices before handling real application secrets.
- Restrict Vault administrative access.
- Use TLS for Vault API communication.
- Protect Vault storage and recovery material.
- Use short-lived authentication tokens.
- Rotate application credentials according to policy.
- Monitor denied authentication and secret-access requests.
- Avoid logging secret values.
- Back up Vault storage securely and test recovery procedures.
- Separate administrative duties from application identities.

## 11. Developer Revolt Scenario - B3.2

The project scenario identifies three developer complaints.

### Complaint 1: Developers do not know Helm

Response:

- Add a beginner-friendly Helm explanation to the onboarding guide.
- Document chart structure and environment values files.
- Provide copyable deployment, upgrade and rollback examples.
- Explain how developers verify deployment status.

### Complaint 2: Developers cannot view their own Pod logs

The existing Developer ClusterRole already grants get access
to pods/log.

The current live RBAC checks show:

- dev-payments Pod logs: allowed.
- staging-payments Pod logs: allowed.
- prod-payments Pod logs: denied.
- dev-payments Secrets: denied.

These checks use the finserv-developer ServiceAccount identity.

The current permissions are namespace-scoped, not individual-Pod
ownership-scoped. This limitation must be explained in the guide.

### Complaint 3: Secrets injection requires five manual steps

Response:

- Use Vault Agent Sidecar Injector annotations in the application
  Deployment template.
- Associate the Pod with the correct ServiceAccount.
- Configure the Vault role and domain-specific policy.
- Render secrets into the shared volume automatically.
- Document the application file path and rotation behaviour.

This reduces manual secret retrieval steps without granting
developers direct access to production credentials.

## 12. Implementation Status and Limitations

Completed:

- Application domain and namespace inventory verified.
- Existing Developer ClusterRole inspected.
- Developer Pod log permissions tested in development and staging.
- Developer Secret access denial tested in development.
- Developer Production log access denial tested.
- Vault directory structure inspected.

Not yet implemented or verified:

- Vault server deployment.
- KV v2 secrets engine configuration.
- Kubernetes authentication configuration.
- Vault policy HCL files.
- Vault Agent Injector installation.
- Vault CSI Driver and provider installation.
- Live application secret injection.
- Vault audit-device configuration.
- Secret rotation and recovery testing.

This document describes the intended architecture.
It does not claim that Vault is operational or that PCI-DSS
certification has been achieved.

## 13. References

- Project brief, Section A5: Secrets Management with HashiCorp Vault.
- Project brief, Section A5.1: Vault Integration Patterns with Kubernetes.
- Project brief, Day 6: Secrets Management Architecture.
- Project brief, Scenario B3.2: The Developer Revolt.
