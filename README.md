# Домашнее задание к занятию «ELK»

Студент: Страхов Игорь

Развёрнут стек **Elasticsearch 8.13 + Kibana + Logstash + Filebeat + Nginx**,
полностью контейнеризованный.

## Структура

```
module-3-elk/
├── docker-compose.yml
├── logstash/pipeline/nginx.conf
├── filebeat/filebeat.yml
├── scripts/generate-nginx-traffic.sh
└── img/
```

Запуск:

```bash
sudo sysctl -w vm.max_map_count=262144
docker compose up -d
docker compose ps
```

После старта доступны:

- Elasticsearch — <http://localhost:9200>
- Kibana — <http://localhost:5601>
- Nginx — <http://localhost:8080>

## Задание 1. Elasticsearch

В [docker-compose.yml](docker-compose.yml) задал нестандартное имя кластера:

```yaml
- cluster.name=sflt-elk-cluster
```

Проверил:

```bash
curl -X GET 'localhost:9200/_cluster/health?pretty'
```

В ответе виден изменённый `cluster_name`:

```json
{
  "cluster_name" : "sflt-elk-cluster",
  "status" : "green",
  "number_of_nodes" : 1,
  "active_shards_percent_as_number" : 100.0
}
```

![Задание 1](img/task1-cluster-health.png)

## Задание 2. Kibana

Открыл Kibana по адресу
<http://localhost:5601/app/dev_tools#/console> и выполнил запрос:

```
GET /_cluster/health?pretty
```

В правой панели Kibana вернула JSON с тем же `cluster_name: sflt-elk-cluster`.

![Задание 2](img/task2-kibana-dev-tools.png)

## Задание 3. Logstash + Nginx

Logstash сконфигурирован в [logstash/pipeline/nginx.conf](logstash/pipeline/nginx.conf):

- читает `/var/log/nginx/access.log` (общий volume с контейнером nginx);
- парсит формат `combined` через `grok`;
- складывает данные в индекс `nginx-logstash-YYYY.MM.dd`.

Сгенерировал трафик и проверил:

```bash
bash scripts/generate-nginx-traffic.sh
curl -s 'localhost:9200/_cat/indices/nginx-logstash-*?v'
```

В Kibana создал data view `nginx-logstash-*` и в **Discover** увидел
распарсенные поля (`clientip`, `verb`, `request`, `response`, `bytes`,
`agent`).

![Задание 3](img/task3-kibana-logstash.png)

## Задание 4. Filebeat

Filebeat сконфигурирован в [filebeat/filebeat.yml](filebeat/filebeat.yml)
и подключён к тому же volume с nginx-логами. Поставку логов переключил
с Logstash на Filebeat:

```bash
docker compose stop logstash
bash scripts/generate-nginx-traffic.sh
curl -s 'localhost:9200/_cat/indices/nginx-filebeat-*?v'
```

В Elastic 8 Filebeat создаёт data stream `nginx-filebeat-YYYY.MM.dd`
с backing index `.ds-nginx-filebeat-*`. В Kibana создал data view
`nginx-filebeat*` и в **Discover** увидел логи, доставленные через
Filebeat (`source_type: nginx-access`).

![Задание 4](img/task4-kibana-filebeat.png)
