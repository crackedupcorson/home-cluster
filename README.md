# Home Cluster Kubernetes Configs

## Prometheus

### Overview
This README provides an overview of the custom kube-prometheus-stack Helm chart setup for monitoring on a Raspberry Pi cluster. The setup includes custom configurations and custom resources to cater to specific requirements such as local storage and targeted scraping of pod metrics.

### How To Install It
* I have a Chart.yaml, with kube-prometheus-stack added as a dependency
* I have a templates folder, for my custom PV - I want to manage this separately as it's easier on a Pi when I'm short on storage space.
* There are two bash scripts for creating secrets; one for grafana, one for an alertmanager webhook
* It contains a rules.yaml and a values.yaml - both needed as part of the helm install.  This is because the file gets very long if kept in one.
* I then run a `helm -n monitoring install kube-prom-stack -f Prometheues/values.yaml -f Prometheus/rules.yaml Prometheus/`

### Custom Configurations

* A Persistent Volume (PV) template is included to provide the required storage using the local-path storage class, ensuring data is retained locally on the required worker node (pi2 currently)
* Namespace override - this is set to `monitoring` currently,  update create-grafana-secret.sh if you wish to change it.
* Prometheus Configuration
    * Storage: 10Gi PVC with local-path storage class.
    * Retention: Data retention for 120 days or 10GB.
    * Additional Scrape Configs: Scraping pods annotated for Prometheus scraping within the `monitoring` namespace.
    * Node Selector: Schedules Prometheus on node pi2.
    * Service: Exposed via MetalLB LoadBalancer, on an internal IP of 192.168.0.58

* Grafana Configuration
    * Admin Credentials: Stored in a Kubernetes secret grafana-admin-secret.
    * Persistence: Enabled with 5Gi storage using the local-path storage class.
    * Node Selector: Schedules Grafana on node pi2.
    * Service: Exposed via LoadBalancer with IP 192.168.0.57.
    * Prometheus Operator Configuration
    * Node Selector: Schedules the operator on node pi2.
* Grafana Secret
    * Before deploying the Helm chart, create the Grafana admin secret using the `create-grafana-secret.sh`. This secret is stored locally,  as I don't have it connected to Vault or LastPass etc.
* Custom Alerting Rules
    * These are bundled as a `PrometheusRule` within any app chart that needs it. 


## MetalLB Load Balancer
I use metallb to expose IP address on my local network. I have 3 IPAddressPools
* One for a Garmin scraper
* One for Prometheus
* One for a mqtt server

It's a simple and plain way of exposing kubernetes services at home, without having to roll my own DNS, or us pihole.
It's on a long list of home-automation projects.

## MQTT Server
I setup a mqtt server to allow me to take readings from an electronic beer hydrometer.
The reader sent it to this MQTT server, and they were scraped by Prometheus.
I used this to graph/alert my beer brewing process.


