# nochaos-helm-charts

Helm charts of [nochaos](https://github.com/nochaosio/nochaos), the
OpenTelemetry-native observability platform (community edition). Published
as OCI artifacts on GHCR.

| Chart | What |
| --- | --- |
| `nochaos` | The whole platform: depends on the three below |
| `nochaos-platform` | The nochaos services, portal and their stores (PostgreSQL, Redis, Garage, Mailpit) |
| `nochaos-stores` | Telemetry stores (ClickHouse, VictoriaMetrics, VictoriaLogs, VictoriaTraces, Grafana, Jaeger UI) |
| `nochaos-stream` | Stream analytics (Kafka, Flink jobs, data export) |

## Install

```sh
helm install nochaos oci://ghcr.io/nochaosio/charts/nochaos -n nochaos --create-namespace
```

With helmfile:

```yaml
repositories:
  - name: nochaos
    url: ghcr.io/nochaosio/charts
    oci: true
releases:
  - name: nochaos
    namespace: nochaos
    chart: nochaos/nochaos
    version: 0.1.9
```

Values: each chart's `values.yaml` documents them; `charts/<chart>/ci/`
holds tested examples.

## Versions

`appVersion` is the nochaos release the chart installs. When nochaos
publishes a release, the "Follow nochaos releases" workflow opens a pull
request here that moves every chart to it. A chart's `version` changes with
every change to the chart (CI refuses a change without it); merging to main
publishes every version GHCR does not have yet.

## Develop

```sh
mise install                           # helm, trivy; ct: https://github.com/helm/chart-testing
scripts/check.sh                       # lint and render every chart with its ci/ values
ct lint --config ci/ct.yaml --all      # what CI runs on a pull request
```

`ct install --config ci/ct-install.yaml --all` installs the charts whose
images are public on a kind cluster.

## License

Apache-2.0. nochaos itself is AGPL-3.0.
