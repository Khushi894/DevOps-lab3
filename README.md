# DevOps Lab: Ansible, Terraform, ELK, Prometheus + Grafana

## 1. Ansible (`ansible/`)
Prereqs: `pip install ansible`, SSH access to 1+ Ubuntu nodes. Edit `inventory.ini`.
```
cd ansible
ansible-galaxy collection install community.general
ansible all -m ping                    # connectivity
ansible-playbook site.yml --syntax-check
ansible-playbook site.yml --check --diff   # dry run
ansible-playbook site.yml              # apply
ansible-playbook site.yml              # run again -> changed=0 (idempotent)
curl http://<node-ip>/
```

## 2. Terraform (`terraform/`)
Prereqs: Terraform >= 1.5, AWS credentials (`aws configure`). Creates VPC, 2 subnets,
ALB, launch template, Auto Scaling Group (2-4 nginx instances, CPU target-tracking).
```
cd terraform
terraform init
terraform fmt && terraform validate
terraform plan -out tfplan
terraform apply tfplan
curl http://$(terraform output -raw alb_dns_name)   # refresh to see different hosts
terraform destroy                                    # clean up (avoid charges!)
```
Scale by changing `desired_size`/`max_size` in `variables.tf` and re-applying.

## 3. ELK (`elk/`)
Needs Docker; on Linux run `sudo sysctl -w vm.max_map_count=262144`.
```
cd elk
docker compose up -d
curl localhost:9200/_cluster/health?pretty
./generate_traffic.sh
curl 'localhost:9200/nginx-logs-*/_count?pretty'
```
Flow: nginx -> `logs/access.log` -> Filebeat -> Logstash (grok/date/geoip/useragent) -> Elasticsearch -> Kibana.

Kibana (http://localhost:5601):
1. Stack Management > Data Views > Create: `nginx-logs-*`, timestamp `@timestamp`.
2. Discover: filter `response >= 400`, add columns `clientip`, `request`, `response`.
3. Dashboard > Create visualization (Lens):
   - Bar: count of records by `response`
   - Line: count over time
   - Table: top `request.keyword`
   - Pie: `ua.name.keyword`
4. Save as "Nginx Access Dashboard".

## 4. Prometheus + Grafana (`monitoring/`)
```
cd monitoring
docker compose up -d
```
- Prometheus: http://localhost:9090 > Status > Targets (all UP). Try
  `100 - avg(rate(node_cpu_seconds_total{mode="idle"}[1m]))*100`
- Grafana: http://localhost:3000 (admin/admin). Datasource and the
  "Node Overview (Lab)" dashboard are auto-provisioned.
- Generate load to see graphs move: `docker run --rm busybox sh -c 'timeout 60 sh -c "while :; do :; done"'`
- Alerts: Prometheus > Alerts shows `InstanceDown`, `HighCPU`. Stop node-exporter
  (`docker compose stop node-exporter`) to fire InstanceDown.
- Tip: import dashboard ID 1860 (Node Exporter Full) from Grafana > Dashboards > Import.
