# FinServ Digital - Developer Onboarding Guide

## 1. Purpose

This guide helps developers deploy, inspect and troubleshoot

applications on the FinServ Digital Kubernetes platform.

It addresses the Developer Revolt scenario B3.2:

1. Developers need beginner-friendly Helm instructions.

2. Developers need access to logs in authorised namespaces.

3. Developers need a simpler and automated secrets-injection process.

The commands in this guide use Kubernetes namespaces established

by the project.

## 2. Platform Namespace Structure

The platform separates workloads into four application domains.

| Environment | Payments | Risk | Customer | Platform |
|---|---|---|---|---|
| Development | dev-payments | dev-risk | dev-customer | dev-platform |
| Staging | staging-payments | staging-risk | staging-customer | staging-platform |
| Production | prod-payments | prod-risk | prod-customer | prod-platform |

Developers must work only in namespaces authorised for their role.

Production access is restricted.

## 3. Prerequisites

Install and configure:

- kubectl

- Helm

- Git

- Access to the approved Kubernetes cluster

- Appropriate Kubernetes permissions

Check kubectl:

    kubectl version --client

Check Helm:

    helm version

Check the current Kubernetes context:

    kubectl config current-context

For this project, the Calico cluster context is:

    kind-finserv-platform-calico

Use the approved context for all project commands.

## 4. Helm Fundamentals for Beginners

### What is Helm?

Helm is a package manager for Kubernetes.

It helps developers install, configure, upgrade and roll back

Kubernetes applications.

### Important Helm terminology

Chart:

A collection of Kubernetes templates and configuration files.

Release:

An installed instance of a Helm chart.

values.yaml:

A configuration file containing values used by chart templates.

Repository:

A location where Helm charts are stored and distributed.

### Example 1: Inspect a Helm chart

    helm show chart ./my-application-chart

This displays chart metadata.

### Example 2: Install a Helm release

    helm install payment-gateway ./my-application-chart  --namespace dev-payments

Replace the example chart path with the approved chart location.

### Example 3: List installed releases

    helm list --namespace dev-payments

### Example 4: Upgrade a release

    helm upgrade payment-gateway ./my-application-chart  --namespace dev-payments

### Example 5: Roll back a release

    helm history payment-gateway --namespace dev-payments

    helm rollback payment-gateway 1  --namespace dev-payments

Replace revision 1 with the approved revision number.

Important:

Do not install or upgrade workloads in Production unless

the deployment has received the required approval.

## 5. Deploying and Inspecting Applications

Check Pods:

    kubectl get pods -n dev-payments

Check Deployments:

    kubectl get deployments -n dev-payments

Check Services:

    kubectl get services -n dev-payments

Describe a Pod:

    kubectl describe pod <pod-name> -n dev-payments

Replace <pod-name> with the actual Pod name.

## 6. Viewing Application Logs

Developers need logs to troubleshoot application failures.

The project Developer ClusterRole includes:

- get Pods

- list Pods

- watch Pods

- get Pods/log

- get Services

- get Deployments

View logs:

    kubectl logs <pod-name> -n dev-payments

Follow live logs:

    kubectl logs -f <pod-name> -n dev-payments

View logs from a specific container:

    kubectl logs <pod-name> -c <container-name> -n dev-payments

### Verified RBAC behaviour

The project tested the finserv-developer ServiceAccount.

| Permission check | Result |
|---|---|
| Read Pod logs in dev-payments | Allowed |
| Read Pod logs in staging-payments | Allowed |
| Read Pod logs in prod-payments | Denied |
| Read Secrets in dev-payments | Denied |

These results demonstrate namespace-level restrictions.

Important limitation:

Kubernetes RBAC grants Pod-log access at namespace scope.

It does not automatically restrict developers to only Pods

they personally created.

Therefore, developers must use authorised development and

staging namespaces. Production logs remain restricted.

## 7. Secrets Management with HashiCorp Vault

### Why Vault?

Applications need credentials such as:

- Database passwords

- API keys

- Application signing keys

- Service credentials

These values must not be committed to Git or embedded

inside container images.

Vault provides centralised secrets management.

### Proposed primary integration

The project selects Vault Agent Sidecar Injector.

Expected workflow:

1. The application Deployment uses an approved ServiceAccount.

2. Vault Agent Injector adds the Agent to the Pod.

3. The Agent authenticates through Kubernetes authentication.

4. Vault checks the workload's role and policy.

5. The Agent retrieves authorised secrets.

6. Secrets are rendered into a shared memory-backed volume.

7. The application reads the secret files.

### Developer responsibilities

- Use the approved ServiceAccount.

- Include the approved Vault annotations in the Deployment.

- Use the approved secret path.

- Read credentials from the injected file.

- Never print credentials in application logs.

- Never commit secrets to Git.

### Example annotation

    vault.hashicorp.com/agent-inject: "true"

    vault.hashicorp.com/role: "payments-dev"

    vault.hashicorp.com/agent-inject-secret-app-config: "secrets/data/dev/payments/payment-gateway"

This is an illustrative Development configuration.

The Vault server, Injector, authentication role and secret

must be configured before this workflow can operate.

Developers must not retrieve Production secrets manually.

## 8. Additional Secrets Integration

The project also documents Vault CSI Provider integration.

This approach uses the Secrets Store CSI Driver and a

compatible Vault provider to mount authorised secrets

as files inside application Pods.

It is an alternative to the Agent Sidecar pattern.

The CSI components have not yet been installed or tested.

## 9. Security Rules

Developers must follow these rules:

1. Never store passwords or API keys in Git.

2. Never request unrestricted Secret access.

3. Never use Production credentials in Development.

4. Never share Kubernetes ServiceAccount tokens.

5. Never expose secret values in application logs.

6. Use only approved namespaces.

7. Follow the deployment approval process.

8. Report suspicious access-denied events to the platform team.

## 10. Troubleshooting

### Problem: Pod is not starting

    kubectl describe pod <pod-name> -n dev-payments

Inspect Pod events and container status.

### Problem: Application logs are unavailable

    kubectl auth can-i get pods/log -n dev-payments

If access is denied, contact the platform administrator.

### Problem: Helm release is not visible

    helm list -n dev-payments

Verify the namespace and release name.

### Problem: Vault secret injection fails

Check:

- Vault server availability.

- Injector webhook availability.

- ServiceAccount configuration.

- Vault Kubernetes authentication.

- Vault role and attached policy.

- Secret path and secret existence.

- Pod events and Agent logs.

Do not solve an access-denied problem by granting

unrestricted permissions.

## 11. Developer Revolt Scenario B3.2 - Resolution

Complaint 1: Helm knowledge is assumed.

Resolution:

This guide introduces Helm terminology and provides

beginner-friendly deployment, inspection and rollback examples.

Complaint 2: Developers cannot view their Pod logs.

Resolution:

The existing Developer ClusterRole includes pods/log access.

Development and Staging access was verified.

Production access remains denied.

Limitation:

Current RBAC is namespace-scoped, not individual-Pod-scoped.

Complaint 3: Secret injection requires manual steps.

Resolution:

The proposed Vault Agent Sidecar Injector automates

authentication, retrieval and file rendering.

Implementation remains pending until Vault infrastructure

and application integration are configured.

## 12. Implementation Status

Completed:

- Developer onboarding guide drafted.

- Helm basics and command examples documented.

- Existing Pod-log permissions verified.

- Development Secret access denial verified.

- Production Pod-log access denial verified.

- Vault Agent Injector workflow documented.

- CSI integration documented.

Pending:

- Vault server deployment.

- Vault Kubernetes authentication configuration.

- Vault policy loading and role assignment.

- Vault Agent Injector installation.

- Live secret injection testing.

- CSI Driver and provider installation.

This guide describes the intended workflow and current

verified permissions. It does not claim that Vault

integration is operational.
