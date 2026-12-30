# Container Image Security Pipeline



## 1. Purpose



This document defines the container image security pipeline for the FinServ Digital Kubernetes platform.



The pipeline aims to prevent vulnerable, untrusted, unsigned, or improperly built container images from reaching the Kubernetes environments.



## 2. Security Objectives



- Build container images using multi-stage Docker builds.

- Use minimal and trusted base images.

- Pin base images to specific versions and digests.

- Run containers as non-root users.

- Scan images for known vulnerabilities.

- Fail the pipeline when Critical vulnerabilities are detected.

- Sign approved images using Cosign.

- Verify image signatures before deployment.

- Enforce trusted image registries through admission control.



## 3. Image Build Process



1. Developer commits application source code.

2. CI/CD pipeline performs static analysis and tests.

3. Docker builds the container image.

4. Image scanner checks for vulnerabilities.

5. Pipeline rejects images that violate vulnerability policy.

6. Approved images are signed using Cosign.

7. Signed images are pushed to a private container registry.

8. Kubernetes admission control verifies image security requirements.

9. Approved workloads are deployed.



## 4. Image Hardening Standards



- Use multi-stage builds to separate build tools from runtime dependencies.

- Prefer minimal or distroless runtime images.

- Avoid unnecessary packages and utilities.

- Run applications as non-root users.

- Pin base image versions and preferably use immutable digests.

- Do not store passwords, API keys, or tokens inside Dockerfiles.

- Use `.dockerignore` to exclude unnecessary files.

- Use deterministic and reproducible build practices where possible.



## 5. Vulnerability Scanning



Tool: Trivy



The pipeline scans container images for known vulnerabilities.



Policy:



- Critical vulnerabilities: Fail the pipeline.

- High vulnerabilities: Block admission unless an explicitly documented exception is approved.

- Medium and Low vulnerabilities: Record and track for remediation.

- Re-scan images regularly as vulnerability databases change.



## 6. Image Signing



Tool: Cosign



Approved images must be signed before deployment.



Signing process:



1. Build and scan the image.

2. Push the approved image to the registry.

3. Sign the immutable image digest using Cosign.

4. Store the signature with the registry artifact.

5. Verify the signature before allowing deployment.



Example signing command:



    cosign sign --key cosign.key registry.example.com/finserv/payment-gateway@sha256:IMAGE_DIGEST



Example verification command:



    cosign verify --key cosign.pub registry.example.com/finserv/payment-gateway@sha256:IMAGE_DIGEST



These are illustrative commands. Replace the registry, image digest, and key paths with actual values.



## 7. Kubernetes Admission Control



Admission control must enforce:



- Images must originate from approved registries.

- Images must use immutable digest references.

- Images must have valid signatures from trusted signing identities.

- Images with prohibited vulnerability findings must not be deployed.

- Exceptions must be documented and approved.



Policy implementation will use Kyverno or OPA Gatekeeper.



## 8. Pipeline Failure Handling



| Security stage | Failure action |

|---|---|

| Static analysis | Stop pipeline and report findings |

| Image build | Stop pipeline and report build error |

| Trivy scan | Reject images with Critical vulnerabilities |

| Image signing | Stop pipeline if signing fails |

| Signature verification | Reject unverified images |

| Admission control | Deny non-compliant workloads |



Every failure must produce a notification, preserve relevant logs, and identify the remediation required.



## 9. Security Tools



| Tool | Purpose |

|---|---|

| Docker | Container image building |

| Trivy | Vulnerability scanning |

| Cosign | Image signing and verification |

| Kyverno or Gatekeeper | Kubernetes admission control |

| Private OCI registry | Storage of approved images |



## 10. Implementation Status



This document defines the intended security pipeline.



Actual registry integration, CI/CD execution, image signing, and admission enforcement must be tested separately before being marked operational.


## Cosign and Kyverno Signature Verification Test

### Test Environment
- Registry: Docker Hub
- Repository: tejeshdocker05/kyverno-signature-test
- Image digest: sha256:b7f3d86d6e84fc17718c48bcde1450807faa2d56704205c697b4bd5df7b9e29f
- Signature tool: Cosign
- Admission policy: Kyverno ImageValidatingPolicy
- Test namespace: dev-platform

### Signed Image Test
- Generated a new Cosign key pair.
- Updated the Kyverno policy with the corresponding public key.
- Signed the image using the Cosign private key.
- Verified the signature locally using the public key.
- Kyverno PolicyReport result: PASS.
- Message: success.
- Errors: 0.
- Failures: 0.

### Unsigned Image Test
- Tested an unsigned image digest.
- Kyverno PolicyReport result: FAIL.
- Message: no signatures found.

### Implementation Status
Cosign signing and Kyverno signature verification were successfully tested.
The policy currently uses Audit mode. Enforce-mode blocking has not yet been validated.

## 11. Final Sample Image Build and Runtime Validation

### Build Details
- Image: finserv-secure-sample:day7
- Build method: Docker multi-stage build
- Build result: Successful
- Runtime base image: nginxinc/nginx-unprivileged:mainline
- Builder image: debian:trixie-slim
- Image ID: sha256:a38e720ec17f2fc7defa3aa06ba399554fe56334bcda1bc03ae7be5f5b5f6290
- Configured container user: 101

### Package Reduction
The following unused packages were removed:
- libxml2
- libxslt1.1
- nginx-module-xslt
- nginx-module-njs

NGINX configuration validation:
- Result: PASSED

### Vulnerability Scan
- Tool: Trivy 0.77.0
- Scan date: 2026-12-30
- Operating system: Debian 13.8
- Packages scanned: 144
- Total vulnerabilities: 76
- HIGH: 76
- CRITICAL: 0

Security gate:
- Result: FAILED
- Reason: 76 HIGH vulnerabilities remain.

### Runtime Validation
- Container startup: PASSED
- HTTP response: 200 OK
- Non-root execution: PASSED
- Runtime UID: 101
- Application content verification: PASSED

### Final Security Assessment
The sample image builds and runs successfully.
The Critical vulnerability count has been reduced to zero.

However, the image does not pass the configured HIGH and CRITICAL vulnerability gate.

Production approval remains pending further vulnerability remediation.

Cosign and Kyverno signature verification have been tested separately.
Kyverno Enforce-mode blocking remains unvalidated.
## 12. Trusted Registry Admission Policy Test

### Test Environment
- Kubernetes context: kind-finserv-platform-calico
- Admission controller: Kyverno 1.20.0
- Policy: require-trusted-image-registries
- Test namespace: dev-customer
- Validation mode: Audit

### Test Execution
An untrusted image from GitHub Container Registry was submitted:

- Image: ghcr.io/example/test:latest
- Pod: registry-audit-test
- Pod creation result: Admitted

### Kyverno PolicyReport Evidence
- Trusted registry policy: FAIL
- Policy message: Application images must come from the trusted Docker Hub registry.
- Signature policy: FAIL
- Signature message: Image does not have a digest.
- Total failures: 2

### Assessment
Kyverno detected both policy violations in its background scan.
The Pod was admitted because the policies are configured in Audit mode.
The temporary test Pod was subsequently deleted.

This test demonstrates policy detection, not Enforce-mode admission blocking.

## 13. Software Bill of Materials (SBOM)

### SBOM Generation
- Tool: Syft 1.58.0
- Image: finserv-secure-sample:day7
- Format: CycloneDX JSON
- Output file: docs/security/image-security/finserv-secure-sample-sbom.cdx.json
- Packages identified: 159
- Executables identified: 821

The generated SBOM records software components and associated metadata for the sample container image.

The SBOM must be retained alongside the corresponding image build and scan evidence.


## 14. Security Pipeline Failure and Remediation Matrix

| Pipeline stage | Tool | Failure condition | Failure action | Notification | Remediation |
|---|---|---|---|---|---|
| Source analysis | Static analysis tool | Security or code-quality violations | Stop pipeline | CI/CD notification | Fix reported source-code issues |
| Unit and integration tests | Test framework | Test failures | Stop pipeline | CI/CD test report | Correct code and rerun tests |
| Container build | Docker | Build failure or invalid configuration | Stop pipeline | Build logs and CI/CD notification | Correct Dockerfile or build configuration |
| Vulnerability scanning | Trivy | HIGH or CRITICAL vulnerabilities | Fail security gate | Publish scan report and notify development team | Upgrade or remove vulnerable packages and rescan |
| SBOM generation | Syft | SBOM generation failure | Stop release pipeline | CI/CD notification | Correct image access or generation errors |
| Image signing | Cosign | Signing failure | Stop release pipeline | CI/CD notification | Verify signing configuration and credentials |
| Signature verification | Kyverno and Cosign | Missing or invalid image signature | Detect in Audit; deny only after validated Enforce configuration | PolicyReport and security notification | Sign the approved image and verify its digest |
| Registry validation | Kyverno | Image from an unapproved registry | Detect in Audit; deny only after validated Enforce configuration | PolicyReport and security notification | Move image to an approved registry |
| Deployment validation | Kubernetes and Kyverno | Admission policy violation | Follow configured admission action | Deployment and policy event | Correct the manifest or obtain an approved exception |
| Post-deployment validation | Health checks and monitoring | Application health-check failure | Trigger investigation and rollback procedure where configured | Operations alert | Investigate, restore service and verify recovery |

### Implementation Notes

- Trivy HIGH and CRITICAL findings currently fail the configured vulnerability gate.
- Syft SBOM generation has been completed for the sample image.
- Cosign signing and signature verification have been tested.
- Kyverno trusted-registry and signature policies currently operate in Audit mode.
- Actual CI/CD notification integration and production rollback automation have not yet been demonstrated.
- Enforce-mode admission blocking must be validated before claiming that non-compliant images are blocked.


## 15. Init Container Trusted Registry Validation

### Test Configuration
- Policy: require-trusted-image-registries
- Namespace: dev-customer
- Validation mode: Audit
- Main container: nginx:1.27
- Init container: ghcr.io/example/test:latest

### Observed Results
- Pod admission: Allowed
- Trusted registry policy: FAIL
- Signature policy: FAIL
- Evidence source: Kubernetes Pod events
- Event reason: PolicyViolation

Kyverno reported that the application image did not originate from the trusted Docker Hub registry.

The signature policy also reported that the main container image did not have a digest reference.

### Assessment
The trusted-registry policy successfully evaluated the init-container image.
The Pod was admitted because the policy uses Audit mode.
The temporary test Pod was deleted after evidence collection.

Init-container evaluation has therefore been demonstrated. Ephemeral-container evaluation has not yet been independently tested.


## 16. Remediated Alpine Image Build and Validation

### Image Build
- Image: finserv-secure-sample:day7-alpine
- Runtime base: nginx/nginx-unprivileged:stable-alpine3.24
- Runtime base digest: sha256:b9d79d7aac95e04034fa9db151ec63d82bf3f9dd5fdeca24407901e1e9ff8509
- Build method: Multi-stage Docker build
- Builder: debian:trixie-slim
- Runtime operating system: Alpine 3.24.4
- Runtime user: UID 101 (nginx)
- Container port: 8080

### Vulnerability Remediation
The initial Alpine candidate scan identified three HIGH-severity BusyBox CVEs affecting busybox, busybox-binsh and ssl_client.

The image build was updated to install the patched Alpine packages:
- busybox: 1.37.0-r31 to 1.37.0-r35
- busybox-binsh: 1.37.0-r31 to 1.37.0-r35
- ssl_client: 1.37.0-r31 to 1.37.0-r35

The rebuilt image was scanned using Trivy 0.77.0 and the project trivy.yaml configuration.

Result:
- HIGH: 0
- CRITICAL: 0
- Scan report: nginx-alpine-remediated-scan.json

This result applies to the configured HIGH and CRITICAL OS-package vulnerability scan.

### Runtime Validation
- Container startup: successful
- HTTP request to localhost:8082: 200 OK
- Expected FinServ Digital HTML content: verified
- Runtime identity: uid=101(nginx), gid=101(nginx)
- NGINX configuration test: successful

### Updated SBOM
- Tool: Syft 1.58.0
- Format: CycloneDX JSON
- Image: finserv-secure-sample:day7-alpine
- Packages: 70
- Executables: 124
- File metadata locations: 1,208
- File digests: 1,208
- Output: finserv-secure-sample-alpine-sbom.cdx.json

### Assessment
The Alpine sample image passed the configured HIGH and CRITICAL OS-package vulnerability scan and the recorded runtime checks.

The original Debian scan and SBOM remain historical evidence for the earlier image. They must not be used as scan or SBOM evidence for the Alpine image.

The Alpine image is a validated sample candidate. Production admission enforcement and complete CI/CD integration remain separate validation tasks.
