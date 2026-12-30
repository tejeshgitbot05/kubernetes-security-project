# Container Image Scan Findings



## 1\. Scan Details



* Tool: Trivy 0.77.0
* Image: nginxinc/nginx-unprivileged:stable
* Operating system: Debian 13.7
* Scan date: 2026-12-27
* Configuration: trivy.yaml
* Report: nginx-stable-scan.json



## 2\. Scan Result



Status: REJECTED



Total Critical vulnerabilities: 2



| Package | Vulnerability | Installed Version | Fixed Version |

|---|---|---|---|

| libbrotli1 | CVE-2026-111497 | 1.1.0-2+b7 | 1.1.0-2+deb13u1 |

| libxml2 | CVE-2026-6653 | 2.12.7+dfsg+really2.9.14-2.1+deb13u3 | Not reported |



## 3\. Remediation Investigation



* A Debian repository update was available for libbrotli1.
* A temporary container successfully installed the fixed Brotli package.
* The original image remained unchanged.
* The configured Debian repositories did not offer a newer libxml2 package during the investigation.
* No vulnerability exception has been approved.



## 4\. Security Decision



The image is rejected because Critical vulnerabilities remain.



The image must not be signed or deployed until all Critical findings are resolved or formally assessed under an approved exception process.



## 5\. Evidence



The original Trivy JSON report is stored at:



docs/security/image-security/nginx-stable-scan.json



## 6\. Implementation Status



Vulnerability scanning: Tested.



JSON evidence generation: Completed.



Vulnerability remediation: Incomplete.



Image approval: Rejected.



Image signing: Not performed.



\## 7. Updated Sample Image Scan – 2026-12-30



Image: finserv-secure-sample:day7



Tool: Trivy 0.77.0



Operating System: Debian 13.8



Packages scanned: 144



Scan Results:

\- Total vulnerabilities: 76

\- HIGH: 76

\- CRITICAL: 0



Remediation:

\- Removed nginx-module-xslt.

\- Removed nginx-module-njs.

\- Removed libxslt1.1.

\- Removed libxml2.

\- NGINX configuration validation successful.

\- Rebuilt the sample Docker image successfully.



Security Gate:

\- HIGH severity: enabled.

\- CRITICAL severity: enabled.

\- Ignore unfixed: false.

\- Exit code on findings: 1.

\- Result: FAILED because 76 HIGH vulnerabilities remain.



Security Decision:

\- Critical vulnerability count reduced to zero.

\- Image is not approved for deployment.

\- Further vulnerability remediation is required.



Evidence:

\- JSON report: nginx-stable-scan.json

\- Scan date: 2026-12-30

## 8. Remediated Alpine Sample Image Scan - 2026-12-30

Image: finserv-secure-sample:day7-alpine

Base image: nginx/nginx-unprivileged:stable-alpine3.24

Base image digest: sha256:b9d79d7aac95e04034fa9db151ec63d82bf3f9dd5fdeca24407901e1e9ff8509

Tool: Trivy 0.77.0

Operating System: Alpine 3.24.4

Scan Results:

- HIGH: 0
- CRITICAL: 0
- Scope: OS-package vulnerabilities selected by trivy.yaml.
- Result: No HIGH or CRITICAL OS-package findings.

Remediation:

- Replaced the Debian-based NGINX runtime with the unprivileged Alpine image.
- Updated busybox, busybox-binsh and ssl_client from 1.37.0-r31 to 1.37.0-r35.
- Pinned the runtime base image by digest.
- Retained the multi-stage build.
- Retained non-root execution using UID 101.

Runtime Validation:

- Container started successfully.
- HTTP response: 200 OK.
- Expected FinServ Digital HTML content returned.
- Container identity: uid=101(nginx), gid=101(nginx).
- NGINX configuration test: successful.
- Container port: 8080.

SBOM:

- Format: CycloneDX JSON.
- Packages: 70.
- Executables: 124.
- File metadata locations: 1,208.
- File digests: 1,208.
- File: finserv-secure-sample-alpine-sbom.cdx.json.

Evidence:

- JSON report: nginx-alpine-remediated-scan.json
- SBOM: finserv-secure-sample-alpine-sbom.cdx.json

Security Decision:

- The Alpine candidate has no HIGH or CRITICAL OS-package findings under the configured scan.
- This result does not establish that all vulnerability severities or non-OS components are free of vulnerabilities.
- Final deployment approval remains subject to the remaining image and admission-control validation.
