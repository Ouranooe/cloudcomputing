# Agent.md

本文件规定本课程设计项目的代码组织、命名规范、配置规范和实验记录要求。后续编写代码、Dockerfile、Kubernetes YAML、MPI 程序和实验报告时均应遵守。

## 1. 项目目标

本项目用于完成《云计算技术》课程设计，包含两部分：

1. 云计算平台搭建：实现 Flask 后端 API、Redis 数据库、Nginx 前端，并部署到华为云 CCE。
2. 并行编程实战：优先选择 MPI 并行科学计算方向，实现串行版、MPI 并行版、非阻塞通信优化版和性能分析。

## 2. 目录结构

项目根目录建议保持如下结构：

```text
.
├── app/
│   ├── backend/
│   │   ├── app.py
│   │   ├── requirements.txt
│   │   └── Dockerfile
│   ├── frontend/
│   │   ├── Dockerfile
│   │   ├── nginx.conf
│   │   └── static/
│   │       └── index.html
│   └── docker-compose.yml
├── k8s/
│   ├── 01-configmap-secret.yaml
│   ├── 02-redis.yaml
│   ├── 03-backend.yaml
│   ├── 04-frontend.yaml
│   ├── 05-pvc.yaml
│   ├── 06-nginx-configmap.yaml
│   └── 07-hpa.yaml
├── mpi/
│   ├── serial_integral.py
│   ├── mpi_integral.py
│   ├── mpi_integral_nonblocking.py
│   ├── benchmark.py
│   ├── plot_speedup.py
│   ├── Dockerfile
│   └── mpijob.yaml
├── report/
│   └── screenshots/
├── Agent.md
└── 课程设计任务书-final.pdf
```

## 3. 通用代码规范

- 文件名使用小写字母、数字、短横线或下划线，不使用空格。
- Python 文件使用 `snake_case` 命名。
- Kubernetes YAML 文件使用数字前缀排序，例如 `01-configmap-secret.yaml`。
- 不把密码、AK/SK、Token、真实凭证写入代码仓库。
- 所有云上镜像地址、组织名、密码等先使用占位符，后续部署前再替换。
- 不写与课程任务无关的额外功能，优先保证验收点完整。
- 所有命令、截图和关键输出都应能对应到实验报告中的验收要求。

## 4. Python 代码规范

- Python 版本以 3.11 为默认目标。
- 使用 4 个空格缩进。
- 函数名、变量名使用 `snake_case`。
- 常量使用大写，例如 `REDIS_HOST`、`DEFAULT_N`。
- 后端 Flask 服务必须至少提供：
  - `GET /api/ping`：返回 `{"status": "ok"}`。
  - Redis 读写测试接口，用于验证 Redis 连通性和持久化。
- MPI 代码中每个通信原语必须添加注释，说明数据从哪个进程流向哪个进程，例如 `reduce`、`send`、`recv`、`Isend`、`Irecv`。
- 性能测试输出应包含：进程数、运行时间、计算结果、加速比。

## 5. Flask 后端规范

- 后端代码放在 `app/backend/`。
- Flask 入口文件为 `app.py`。
- Redis 连接信息从环境变量读取：
  - `REDIS_HOST`
  - `REDIS_PORT`
  - `REDIS_PASSWORD`
- 不在代码中硬编码 Redis 密码。
- `/api/ping` 不依赖 Redis，避免 Redis 故障时健康检查失败。
- Redis 测试接口应返回 JSON，便于截图和报告说明。

## 6. 前端与 Nginx 规范

- 前端代码放在 `app/frontend/`。
- 静态首页为 `app/frontend/static/index.html`。
- 首页必须显示：姓名、学号、班级，便于课程验收识别。
- Nginx 配置文件为 `app/frontend/nginx.conf`。
- 本地 Docker Compose 中，Nginx 反向代理后端服务名使用 `backend:5000`。
- 部署到 Kubernetes 后，Nginx 反向代理后端 Service 使用 `backend-svc:80`。
- ConfigMap Volume 挂载任务中，Nginx 配置应通过 ConfigMap 挂载到 `/etc/nginx/conf.d/default.conf`。

## 7. Docker 规范

- 后端 Dockerfile 必须保留多阶段构建结构。
- 后端基础镜像使用 `python:3.11-slim`。
- 前端基础镜像使用 `nginx:1.25-alpine`。
- 镜像 tag 初始使用 `v1`。
- 本地镜像命名建议：
  - `backend:v1`
  - `frontend:v1`
  - `mpi-integral:v1`
- 推送到华为云 SWR 前，镜像地址使用占位符：
  - `swr.cn-north-4.myhuaweicloud.com/<YOUR_ORG>/backend:v1`
  - `swr.cn-north-4.myhuaweicloud.com/<YOUR_ORG>/frontend:v1`
  - `swr.cn-north-4.myhuaweicloud.com/<YOUR_ORG>/mpi-integral:v1`

## 8. Kubernetes YAML 规范

- 所有 Kubernetes 配置放在 `k8s/` 目录。
- YAML 文件按部署顺序加数字前缀。
- 后端 Deployment：
  - `replicas: 2`
  - 必须设置 `resources.requests` 和 `resources.limits`
  - 通过 ConfigMap 注入 Redis 地址
  - 通过 Secret 注入 Redis 密码
- Redis Deployment：
  - `replicas: 1`
  - 内存 limit 不超过 `512Mi`
  - 持久化数据目录挂载到 `/data`
- 后端 Service：
  - 类型为 `LoadBalancer`
  - 必须包含华为云 ELB 注解：`kubernetes.io/elb.class: union`
- Redis Service：
  - 类型为 `ClusterIP`
  - 仅供集群内部访问
- Secret 中密码必须使用 base64 编码，不写明文。
- HPA 配置：
  - `minReplicas: 1`
  - `maxReplicas: 4`
  - CPU 目标利用率 `60%`

## 9. MPI 规范

- MPI 代码放在 `mpi/` 目录。
- 推荐题目为数值积分，计算 `∫0^1 4/(1+x^2) dx` 近似 π。
- 必须包含：
  - 串行版：`serial_integral.py`
  - MPI 并行版：`mpi_integral.py`
  - 非阻塞通信版：`mpi_integral_nonblocking.py`
  - 性能测试脚本：`benchmark.py`
  - 加速比绘图脚本：`plot_speedup.py`
- 性能测试固定问题规模，分别测试 1、2、4 个进程。
- 每个进程数至少运行 3 次，取平均值。
- 报告中必须给出实测加速比和 Amdahl 理论加速比对比。

## 10. 报告与截图规范

- 截图统一放在 `report/screenshots/`。
- 截图文件命名应能说明内容，例如：
  - `01-swr-images.png`
  - `02-kubectl-nodes.png`
  - `03-pods-running.png`
  - `04-api-ping.png`
  - `05-pvc-bound.png`
  - `06-redis-persistence-before.png`
  - `07-redis-persistence-after.png`
  - `08-hpa-scale-out.png`
  - `09-hpa-scale-in.png`
  - `10-mpi-result.png`
  - `11-mpi-speedup.png`
- 报告中每张图应有编号、标题和一句说明。
- 实验报告必须包含：
  - 封面
  - 华为云环境信息
  - 第一部分任务 1 至任务 6 实验记录
  - 第二部分 MPI 实验记录
  - 总结与收获
  - 附录或代码仓库链接

## 11. 占位符规范

部署前需要替换以下占位符：

```text
<YOUR_NAME>
<YOUR_STUDENT_ID>
<YOUR_CLASS>
<YOUR_REGION>
<YOUR_ORG>
<YOUR_BACKEND_IMAGE>
<YOUR_FRONTEND_IMAGE>
<YOUR_MPI_IMAGE>
<YOUR_REDIS_PASSWORD_BASE64>
```

替换前不要提交最终版本报告。

## 12. 验收优先级

优先完成和验证以下内容：

1. 本地 Docker Compose 能启动前后端和 Redis。
2. 后端 `/api/ping` 返回 `{"status":"ok"}`。
3. 两个镜像成功推送到 SWR。
4. CCE 中 Pod 全部 Running。
5. ELB 公网 IP 能访问 `/api/ping`。
6. Redis PVC 为 Bound，Pod 重建后数据不丢失。
7. HPA 能观察到扩容或能提供合理排查分析。
8. MPI 1/2/4 进程能输出正确结果和运行时间。
