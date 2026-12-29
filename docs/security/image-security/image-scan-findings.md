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



\## Updated HIGH and CRITICAL Severity Gate Test



Date: 2026-12-29



Image: nginxinc/nginx-unprivileged:stable



Trivy configuration:

\- HIGH severity: enabled

\- CRITICAL severity: enabled

\- Ignore unfixed: false

\- Exit code on findings: 1



Scan results:

\- Total vulnerabilities: 154

\- HIGH: 152

\- CRITICAL: 2



Gate validation:

\- PowerShell LASTEXITCODE: 1

\- Result: FAILED as expected.

\- Conclusion: Trivy correctly returns a non-zero exit code when HIGH or CRITICAL vulnerabilities are detected.
