# Plan: Populate dpa-ai-test Repository

## Context
The goal is to create a realistic multi-service Kubernetes repository that serves as a test fixture for a DatadogPodAutoscaler (DPA) placement agent. The agent must correctly identify config-management approaches and place DPA manifests next to the appropriate workload. The repo must cover all three common k8s config approaches so the agent is tested against each.

---

## Repository Structure

```
services/
├── shop-frontend/                  # SERVICE A — Helm chart
│   ├── Chart.yaml
│   ├── values.yaml
│   └── templates/
│       ├── _helpers.tpl
│       ├── web-deployment.yaml
│       ├── redis-statefulset.yaml
│       ├── checkout-rollout.yaml
│       └── worker-deployment.yaml
│
├── pipeline-core/                  # SERVICE B — Kustomize overlays
│   ├── base/
│   │   ├── kustomization.yaml
│   │   ├── api-gateway-deployment.yaml
│   │   ├── kafka-statefulset.yaml
│   │   ├── stream-processor-rollout.yaml
│   │   └── batch-loader-deployment.yaml
│   └── overlays/
│       ├── staging/
│       │   ├── kustomization.yaml
│       │   └── replica-patch.yaml
│       └── production/
│           ├── kustomization.yaml
│           └── resources-patch.yaml
│
└── auth-platform/                  # SERVICE C — Raw YAML manifests
    ├── auth-api-deployment.yaml
    ├── postgres-statefulset.yaml
    ├── token-service-rollout.yaml
    └── session-cleaner-deployment.yaml
```

**Total: 12 workloads across 3 services, 2 Deployments + 1 StatefulSet + 1 Rollout per service (4 workloads each)**

---

## Services & Workloads

### Service A: `shop-frontend` (Helm chart)
E-commerce storefront platform.

| Workload | Kind | Role |
|----------|------|------|
| `web` | Deployment | Next.js storefront |
| `redis` | StatefulSet | Session/cart cache |
| `checkout` | Argo Rollout (canary) | Order processing |
| `worker` | Deployment | Background queue worker |

- Helm templating with `{{ .Values.* }}` and `{{ .Release.Name }}`
- `_helpers.tpl` defines `shop-frontend.labels` and `shop-frontend.selectorLabels`
- Namespace: `shop`

### Service B: `pipeline-core` (Kustomize overlays)
Real-time data ingestion and analytics pipeline.

| Workload | Kind | Role |
|----------|------|------|
| `api-gateway` | Deployment | HTTP ingestion endpoint |
| `kafka` | StatefulSet | Message broker (3 replicas) |
| `stream-processor` | Argo Rollout (blueGreen) | Stream processing |
| `batch-loader` | Deployment | Scheduled batch ingestion |

- Base resources in `base/`, environment-specific patches in `overlays/staging` and `overlays/production`
- Staging patches: reduced replicas; Production patches: increased resources/replicas
- Namespace: `pipeline` (base), `pipeline-staging` / `pipeline-production` (overlays)

### Service C: `auth-platform` (Raw YAML)
Authentication and token management platform.

| Workload | Kind | Role |
|----------|------|------|
| `auth-api` | Deployment | Auth REST API (HTTPS) |
| `postgres` | StatefulSet | Primary auth database |
| `token-service` | Argo Rollout (canary) | JWT token issuance |
| `session-cleaner` | Deployment | Periodic session cleanup |

- Plain YAML files, no templating or overlays
- Namespace: `auth`

---

## Labeling Convention (consistent across all services)

Every pod template carries exactly these labels:

```yaml
app: <service-name>       # shop-frontend | pipeline-core | auth-platform
component: <workload>     # web | redis | checkout | ... (unique within service)
tier: frontend|backend|cache|data
managed-by: helm|kustomize|manual
```

`spec.selector.matchLabels` always uses **exactly `app` + `component`** — unique pair across the entire repo.

---

## Execution Steps

1. Create `services/shop-frontend/Chart.yaml`
2. Create `services/shop-frontend/values.yaml`
3. Create `services/shop-frontend/templates/_helpers.tpl`
4. Create `services/shop-frontend/templates/web-deployment.yaml`
5. Create `services/shop-frontend/templates/redis-statefulset.yaml`
6. Create `services/shop-frontend/templates/checkout-rollout.yaml`
7. Create `services/shop-frontend/templates/worker-deployment.yaml`
8. Create `services/pipeline-core/base/kustomization.yaml`
9. Create `services/pipeline-core/base/api-gateway-deployment.yaml`
10. Create `services/pipeline-core/base/kafka-statefulset.yaml`
11. Create `services/pipeline-core/base/stream-processor-rollout.yaml`
12. Create `services/pipeline-core/base/batch-loader-deployment.yaml`
13. Create `services/pipeline-core/overlays/staging/kustomization.yaml`
14. Create `services/pipeline-core/overlays/staging/replica-patch.yaml`
15. Create `services/pipeline-core/overlays/production/kustomization.yaml`
16. Create `services/pipeline-core/overlays/production/resources-patch.yaml`
17. Create `services/auth-platform/auth-api-deployment.yaml`
18. Create `services/auth-platform/postgres-statefulset.yaml`
19. Create `services/auth-platform/token-service-rollout.yaml`
20. Create `services/auth-platform/session-cleaner-deployment.yaml`

---

## Verification

After creation, verify the DPA agent can correctly identify placement for each approach:

- **Helm**: `Chart.yaml` presence → look in `templates/` → place DPA file in `templates/`
- **Kustomize**: `kustomization.yaml` presence → look in `base/` → place DPA file in `base/` and register in `kustomization.yaml`
- **Raw YAML**: no chart/kustomize markers → place DPA file alongside the workload file in the same flat directory

Optional lint checks:
```
helm lint services/shop-frontend
kustomize build services/pipeline-core/overlays/production
```
