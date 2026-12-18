# frontend

TaskList web UI (`tasklist-web`): a Deployment and a Service. Serves the UI and
proxies `/api` to the backend.

```sh
helm install frontend ./frontend
```

## Resources

| Kind       | Description                    |
|------------|--------------------------------|
| Deployment | Web UI + API proxy             |
| Service    | type `service.type`, port `port` |

## Values

| Key                         | Type   | Default                         | Description                                 |
|-----------------------------|--------|---------------------------------|---------------------------------------------|
| `replicaCount`              | int    | `1`                             | Number of pods                              |
| `image.repository`          | string | `ghcr.io/vysnezil/tasklist-web` | Image repository                            |
| `image.tag`                 | string | `""` (chart appVersion)         | Image tag, passed as `APP_VERSION`          |
| `port`                      | int    | `3000`                          | Container and Service port                  |
| `backendUrl`                | string | `http://backend:8080`           | Backend URL for the `/api` proxy            |
| `service.type`              | string | `NodePort`                      | `ClusterIP`, `NodePort` or `LoadBalancer`   |
| `service.nodePort`          | int    | `null`                          | Fixed node port (30000–32767), null = random |
| `service.annotations`       | map    | `{}`                            | Service annotations                         |
| `resources.requests.cpu`    | string | `50m`                           | CPU request                                 |
| `resources.requests.memory` | string | `64Mi`                          | Memory request                              |
| `resources.limits.cpu`      | string | `250m`                          | CPU limit                                   |
| `resources.limits.memory`   | string | `256Mi`                         | Memory limit                                |

