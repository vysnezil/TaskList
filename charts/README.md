# TaskList Helm charts

One chart per component:

- [mongodb](mongodb/README.md) – database
- [backend](backend/README.md) – REST API
- [frontend](frontend/README.md) – web UI and `/api` proxy

## Install

Install in this order. With these release names the defaults connect the
components without extra configuration:

```sh
helm install mongodb  ./mongodb
helm install backend  ./backend
helm install frontend ./frontend
```

All values are validated by each chart's `values.schema.json`.


`kubectl get all -l app.kubernetes.io/part-of=tasklist` lists the whole app.
