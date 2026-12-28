# Milvus 本地部署（Docker Compose）

## 1、版本与组件

- Milvus Standalone `milvusdb/milvus:v3.0.8`
- etcd `quay.io/coreos/etcd:v3.5.25`（元数据）
- MinIO `milvusdb/minio:RELEASE.2024-12-18T13-15-44Z`（对象存储）
- 消息队列：Woodpecker（v3 内置，WAL 落在 MinIO），无需独立 Pulsar/Kafka

`docker-compose.yml` 为 Milvus v3.0.8 官方 release 附件，未做改动。

## 2、镜像拉取说明

本机直连 Docker Hub / quay.io 不通，镜像通过国内镜像源拉取后重新打回官方标签，因此 compose 文件可保持官方原样：

```bash
docker pull quay.m.daocloud.io/coreos/etcd:v3.5.25 \
  && docker tag quay.m.daocloud.io/coreos/etcd:v3.5.25 quay.io/coreos/etcd:v3.5.25
docker pull docker.m.daocloud.io/milvusdb/minio:RELEASE.2024-12-18T13-15-44Z \
  && docker tag docker.m.daocloud.io/milvusdb/minio:RELEASE.2024-12-18T13-15-44Z milvusdb/minio:RELEASE.2024-12-18T13-15-44Z
docker pull docker.m.daocloud.io/milvusdb/milvus:v3.0.8 \
  && docker tag docker.m.daocloud.io/milvusdb/milvus:v3.0.8 milvusdb/milvus:v3.0.8
```

## 3、启动与停止

```bash
cd milvus
docker compose up -d      # 启动
docker compose ps         # 查看状态，等待 milvus-standalone 变为 healthy
docker compose down       # 停止并删除容器（数据保留在 volumes/）
```

数据目录：`milvus/volumes/{etcd,minio,milvus}`，删除该目录即清空全部数据。

## 4、访问方式

- gRPC / SDK：`http://127.0.0.1:19530`（默认无鉴权，用户 root，密码留空）
- 健康检查：`http://127.0.0.1:9091/healthz`
- WebUI：`http://127.0.0.1:9091/webui/`
- MinIO 控制台：`http://127.0.0.1:9001`（`minioadmin` / `minioadmin`，仅作内部对象存储，一般无需登录）

## 5、注意事项

- 端口按官方配置绑定在 `0.0.0.0`。仅本机使用时，建议把 `docker-compose.yml` 中 `ports` 改为 `127.0.0.1:19530:19530`、`127.0.0.1:9091:9091`、`127.0.0.1:9001:9001`、`127.0.0.1:9000:9000`，避免同网段其他主机直接访问。
- 兼容性提示：官方 v3.0.8 文档配套客户端为 pymilvus 3.x；旧版 2.x SDK 请先验证连接兼容性再用于业务代码。
