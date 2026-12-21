# Security-Hardened Kubernetes Platform for Financial Microservices

## Project Overview

This project designs a security-hardened Kubernetes platform for FinServ Digital, a financial services organisation.

The objective is to replace an insecure legacy VM-based environment with a secure, scalable and observable Kubernetes platform.

## Business Context

* Organisation: FinServ Digital
* Microservices: 20
* Daily transactions: 180,000
* Active users: 2.4 million
* Compliance target: RBI-regulated environment and PCI-DSS Level 1 requirements

## Project Objectives

1. Design separate Kubernetes environments for development, staging and production.
2. Implement namespace and domain isolation.
3. Configure least-privilege RBAC for six personas.
4. Implement zero-trust NetworkPolicies.
5. Integrate HashiCorp Vault for secrets management.
6. Implement runtime threat detection using Falco.
7. Design secure CI/CD with Trivy and Cosign.
8. Implement Kubernetes Pod Security Standards.
9. Design centralised monitoring and observability.
10. Configure Horizontal Pod Autoscaling.
11. Prepare PCI-DSS mapping and operational documentation.

## Application Domains

* Payments
* Risk
* Customer
* Platform

## Technology Stack

* Windows PowerShell
* Git and GitHub
* Kubernetes
* kubectl
* Helm
* HashiCorp Vault
* Falco
* Trivy
* Cosign
* Prometheus
* Grafana
* Kyverno

## Repository Structure

* docs/: Architecture, security, compliance and operations documentation.
* k8s/: Kubernetes manifests and security configurations.
* helm/: Helm chart templates and environment values.
* Dockerfiles/: Container build definitions.
* scripts/: Validation and automation scripts.

## Implementation Approach

This repository contains the platform design, configuration manifests,
security policies, documentation and validation evidence.

A running production Kubernetes cluster and actual PCI-DSS certification
are not claimed by this project.

## Project Status

Day 1 - Workspace and repository structure created.

Local three-node Kubernetes cluster (Kind) created and verified.

Git repository initialized; GitHub remote connection pending.

