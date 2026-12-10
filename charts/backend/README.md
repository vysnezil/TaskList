# backend

TaskList REST API (`tasklist-api`): a Deployment and a ClusterIP Service –
the backend is not reachable from outside the cluster.

```sh
helm install backend ./backend
```

## Resources

| Kind       | Description              |
|------------|--------------------------|
| Deployment | API server               |
| Service    | `ClusterIP`, port `port` |

## Values
`MONGO_URL` is read from a secret (default: created by the mongodb chart)

`INSTANCE_NAME` is pod name

| Key                         | Type   | Default                         | Description                          |
|-----------------------------|--------|---------------------------------|--------------------------------------|
| `replicaCount`              | int    | `1`                             | Number of pods                       |
| `image.repository`          | string | `ghcr.io/vysnezil/tasklist-api` | Image repository                     |
| `image.tag`                 | string | `1.0.0`                         | Image tag                            |
| `port`                      | int    | `8080`                          | Container and Service port           |
| `mongodb.database`          | string | `todos`                         | Database name                        |
| `mongodb.secret`            | string | `mongodb`                       | Secret with key `MONGO_URL`          |
| `resources.requests.cpu`    | string | `50m`                           | CPU request                          |
| `resources.requests.memory` | string | `64Mi`                          | Memory request                       |
| `resources.limits.cpu`      | string | `250m`                          | CPU limit                            |
| `resources.limits.memory`   | string | `256Mi`                         | Memory limit                         |

