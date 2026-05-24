# 云计算技术课程设计操作手册

本项目用于完成《云计算技术》课程设计，包含：

1. **第一部分：云计算平台搭建**  
   Flask 后端 API + Redis 数据库 + Nginx 前端，使用 Docker 容器化，推送到华为云 SWR，并部署到华为云 CCE Kubernetes 集群。

2. **第二部分：MPI 并行科学计算**  
   实现串行数值积分、MPI 并行数值积分、非阻塞通信优化、性能测试和 Amdahl 分析。

3. **实验报告**  
   按任务书要求整理操作步骤、截图、代码说明、性能图表和分析。

---

## 目录

- [1. 项目目录结构](#1-项目目录结构)
- [2. 你需要提前准备什么](#2-你需要提前准备什么)
- [3. 哪些地方必须替换](#3-哪些地方必须替换)
- [4. 本地运行 Web 应用](#4-本地运行-web-应用)
- [5. 第一部分任务 1：应用容器化](#5-第一部分任务-1应用容器化)
- [6. 第一部分任务 2：CCE 集群搭建](#6-第一部分任务-2cce-集群搭建)
- [7. 第一部分任务 3：应用部署到 CCE](#7-第一部分任务-3应用部署到-cce)
- [8. 第一部分任务 4：Redis 持久化存储](#8-第一部分任务-4redis-持久化存储)
- [9. 第一部分任务 5：ConfigMap Volume 挂载](#9-第一部分任务-5configmap-volume-挂载)
- [10. 第一部分任务 6：HPA 弹性伸缩](#10-第一部分任务-6hpa-弹性伸缩)
- [11. 第二部分：MPI 并行科学计算](#11-第二部分mpi-并行科学计算)
- [12. 实验报告应该怎么写](#12-实验报告应该怎么写)
- [13. 截图清单总表](#13-截图清单总表)
- [14. 常见问题排查](#14-常见问题排查)

---

# 1. 项目目录结构

当前项目建议保持如下结构：

```text
.
├── Agent.md
├── README.md
├── 课程设计任务书-final.pdf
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
└── report/
    └── screenshots/
```

每个目录的作用如下：

| 目录或文件 | 作用 |
|---|---|
| `Agent.md` | 本项目的代码规范和协作规范 |
| `README.md` | 当前这份详细操作手册 |
| `app/backend/` | Flask 后端代码、依赖、Dockerfile |
| `app/frontend/` | Nginx 前端、静态页面、Dockerfile |
| `app/docker-compose.yml` | 本地联调用，启动前端、后端、Redis |
| `k8s/` | 部署到华为云 CCE 的 Kubernetes YAML |
| `mpi/` | MPI 并行计算代码、测试脚本、MPIJob YAML |
| `report/screenshots/` | 建议存放报告截图 |

---

# 2. 你需要提前准备什么

## 2.1 本地环境

本地需要有：

```bash
docker --version
docker compose version
```

如果要本地跑 MPI，还需要：

```bash
python3 --version
mpirun --version
```

如果本地没有 MPI，也可以只用 Docker 镜像或放到 CCE 上跑。

## 2.2 华为云环境

你需要自己在华为云控制台完成：

1. 注册华为云账号。
2. 实名认证。
3. 申请“智能基座”代金券。
4. 创建 SWR 组织。
5. 创建 CCE 集群。
6. 下载或配置 KubeConfig。
7. 确认本地或 CloudShell 可以使用 `kubectl` 操作 CCE。

课程任务书建议：

- CCE Kubernetes 版本：`>= 1.27`
- Worker 节点：`2 个`
- 节点规格建议：`2 vCPU / 4GB`
- 网络插件：默认 Yangtse CNI 即可

---

# 3. 哪些地方必须替换

项目里目前有一些占位符，部署前必须替换成你自己的信息。

## 3.1 个人信息占位符

需要替换：

```text
<YOUR_NAME>
<YOUR_STUDENT_ID>
<YOUR_CLASS>
```

所在文件：

```text
app/frontend/static/index.html
```

打开该文件，可以看到：

```html
<p>姓名：&lt;YOUR_NAME&gt;</p>
<p>学号：&lt;YOUR_STUDENT_ID&gt;</p>
<p>班级：&lt;YOUR_CLASS&gt;</p>
```

替换成例如：

```html
<p>姓名：张三</p>
<p>学号：2023123456</p>
<p>班级：软件工程 2301 班</p>
```

替换后，重新构建前端镜像，否则页面里还是旧内容。

---

## 3.2 华为云 SWR 组织名占位符

需要替换：

```text
<YOUR_ORG>
```

所在文件：

```text
k8s/03-backend.yaml
k8s/04-frontend.yaml
mpi/mpijob.yaml
```

示例：

如果你的 SWR 组织名是：

```text
cloud-course-zhangsan
```

则把：

```text
swr.cn-north-4.myhuaweicloud.com/<YOUR_ORG>/backend:v1
```

替换为：

```text
swr.cn-north-4.myhuaweicloud.com/cloud-course-zhangsan/backend:v1
```

前端同理：

```text
swr.cn-north-4.myhuaweicloud.com/cloud-course-zhangsan/frontend:v1
```

MPI 镜像同理：

```text
swr.cn-north-4.myhuaweicloud.com/cloud-course-zhangsan/mpi-integral:v1
```

如果你的 Region 不是 `cn-north-4`，也要一起替换镜像域名。

常见格式：

```text
swr.<REGION>.myhuaweicloud.com/<ORG>/<IMAGE_NAME>:<TAG>
```

例如：

```text
swr.cn-north-4.myhuaweicloud.com/my-org/backend:v1
```

---

## 3.3 Redis 密码占位符

需要替换：

```text
<YOUR_REDIS_PASSWORD_BASE64>
```

所在文件：

```text
k8s/01-configmap-secret.yaml
```

例如你想设置 Redis 密码为：

```text
cloud123456
```

则先执行：

```bash
echo -n "cloud123456" | base64
```

会得到类似：

```text
Y2xvdWQxMjM0NTY=
```

然后把文件中的：

```yaml
password: <YOUR_REDIS_PASSWORD_BASE64>
```

替换成：

```yaml
password: Y2xvdWQxMjM0NTY=
```

注意：

- YAML 里写的是 base64 后的值。
- 报告里可以说明“Secret 使用 base64 编码保存 Redis 密码”。
- 不建议把真实 AK/SK、华为云密码写进仓库。

---

# 4. 本地运行 Web 应用

本地运行用于完成任务 1 的“docker compose 本地联调截图”。

## 4.1 启动服务

进入项目根目录后执行：

```bash
cd /home/ouranooe/code/cloudComputing/design/app
```

启动：

```bash
docker compose up --build -d
```

该命令会：

1. 构建后端镜像 `backend:v1`。
2. 构建前端镜像 `frontend:v1`。
3. 拉取 Redis 镜像 `redis:7-alpine`。
4. 启动三个容器：
   - `backend`
   - `frontend`
   - `redis`

## 4.2 查看容器状态

```bash
docker compose ps
```

正常时应该看到类似：

```text
NAME             IMAGE            STATUS        PORTS
app-backend-1    backend:v1       Up            0.0.0.0:5000->5000/tcp
app-frontend-1   frontend:v1      Up            0.0.0.0:8080->80/tcp
app-redis-1      redis:7-alpine   Up            0.0.0.0:6379->6379/tcp
```

### 报告截图建议

放到报告：

```text
第一部分 / 任务 1：应用容器化 / 本地联调
```

截图内容：

- 终端中 `docker compose ps` 的输出。
- 要能看见三个容器都是 `Up`。

建议截图命名：

```text
report/screenshots/01-docker-compose-ps.png
```

---

## 4.3 测试后端 `/api/ping`

执行：

```bash
curl http://localhost:5000/api/ping
```

正常返回：

```json
{"status":"ok"}
```

### 报告截图建议

放到报告：

```text
第一部分 / 任务 1：应用容器化 / 本地联调
```

截图内容：

- 终端命令
- 返回 `{"status":"ok"}`

建议截图命名：

```text
report/screenshots/02-local-api-ping.png
```

---

## 4.4 测试 Redis 读写

写入：

```bash
curl "http://localhost:5000/api/redis/set?key=testkey&value=hello"
```

正常返回：

```json
{"key":"testkey","value":"hello"}
```

读取：

```bash
curl "http://localhost:5000/api/redis/get?key=testkey"
```

正常返回：

```json
{"key":"testkey","value":"hello"}
```

### 报告截图建议

这个截图不是任务书强制要求，但可以增强报告完整性。

放到报告：

```text
第一部分 / 任务 1：应用容器化 / 本地联调
```

建议截图命名：

```text
report/screenshots/03-local-redis-api.png
```

---

## 4.5 测试前端页面

浏览器打开：

```text
http://localhost:8080
```

应该看到：

- 云计算技术课程设计
- 你的姓名
- 你的学号
- 你的班级
- “请求 /api/ping”按钮

点击按钮后，页面应该显示：

```json
{
  "status": "ok"
}
```

### 报告截图建议

放到报告：

```text
第一部分 / 任务 1：应用容器化 / 前端页面验证
```

截图内容：

- 浏览器地址栏 `http://localhost:8080`
- 页面中的姓名、学号、班级
- 点击按钮后返回 `status: ok`

建议截图命名：

```text
report/screenshots/04-local-frontend.png
```

---

## 4.6 查看后端日志

执行：

```bash
docker compose logs --tail=40 backend
```

正常可以看到类似：

```text
GET /api/ping HTTP/1.1 200
GET /api/redis/set?key=testkey&value=hello HTTP/1.1 200
GET /api/redis/get?key=testkey HTTP/1.1 200
```

### 报告截图建议

任务书要求“后端日志显示收到请求”。

放到报告：

```text
第一部分 / 任务 1：应用容器化 / 本地联调
```

截图内容：

- 后端日志
- 能看到 `/api/ping` 请求
- 能看到 HTTP 200

建议截图命名：

```text
report/screenshots/05-backend-log.png
```

---

## 4.7 停止本地服务

如果测试完成，可以停止：

```bash
docker compose down
```

如果还想保留容器运行用于截图，可以先不停止。

---

# 5. 第一部分任务 1：应用容器化

任务 1 要做四件事：

1. 修改后端 Dockerfile，并在 `requirements.txt` 中加入至少一个自选 Python 包。
2. 修改前端首页，加入本人学号和姓名。
3. 本地运行 `docker compose up`，截图验证前后端通信正常。
4. 将两个镜像 push 到华为云 SWR，截图 SWR 镜像列表。

当前项目已经完成代码部分：

| 要求 | 当前实现 |
|---|---|
| 后端多阶段 Dockerfile | `app/backend/Dockerfile` |
| 自选 Python 包 | `requests==2.31.0` |
| 前端首页姓名学号 | `app/frontend/static/index.html`，需要你替换占位符 |
| 本地联调 | `app/docker-compose.yml` |

---

## 5.1 构建本地镜像

进入项目根目录：

```bash
cd /home/ouranooe/code/cloudComputing/design
```

构建后端：

```bash
docker build -t backend:v1 ./app/backend
```

构建前端：

```bash
docker build -t frontend:v1 ./app/frontend
```

查看镜像：

```bash
docker images | grep -E "backend|frontend"
```

正常能看到：

```text
backend    v1
frontend   v1
```

### 报告截图建议

放到报告：

```text
第一部分 / 任务 1：应用容器化 / 镜像构建
```

截图内容：

- `docker build` 成功输出，或
- `docker images` 能看到 `backend:v1` 和 `frontend:v1`

建议截图命名：

```text
report/screenshots/06-local-images.png
```

---

## 5.2 登录华为云 SWR

在华为云 SWR 控制台找到登录命令，格式类似：

```bash
docker login -u cn-north-4@<AK> -p <SK> swr.cn-north-4.myhuaweicloud.com
```

注意：

- `<AK>` 和 `<SK>` 是敏感信息。
- 不要写进 README、报告或代码仓库。
- 可以自己在终端手动执行。

登录成功会看到类似：

```text
Login Succeeded
```

### 报告截图建议

一般不建议截含 AK/SK 的命令。

如果要截图，请遮挡敏感信息，只保留：

```text
Login Succeeded
```

---

## 5.3 给镜像打 SWR 标签

假设：

```text
Region: cn-north-4
SWR 组织名: cloud-course-zhangsan
```

则执行：

```bash
docker tag backend:v1 swr.cn-north-4.myhuaweicloud.com/cloud-course-zhangsan/backend:v1
```

```bash
docker tag frontend:v1 swr.cn-north-4.myhuaweicloud.com/cloud-course-zhangsan/frontend:v1
```

如果你的组织名不同，请替换：

```text
cloud-course-zhangsan
```

为你的真实组织名。

---

## 5.4 推送镜像到 SWR

推送后端：

```bash
docker push swr.cn-north-4.myhuaweicloud.com/cloud-course-zhangsan/backend:v1
```

推送前端：

```bash
docker push swr.cn-north-4.myhuaweicloud.com/cloud-course-zhangsan/frontend:v1
```

推送成功后，到华为云 SWR 控制台查看镜像列表。

### 报告截图建议

放到报告：

```text
第一部分 / 任务 1：应用容器化 / SWR 镜像推送
```

截图内容：

- SWR 控制台镜像列表
- 能看到 `backend` 镜像
- 能看到 `frontend` 镜像
- 能看到 tag 为 `v1`

建议截图命名：

```text
report/screenshots/07-swr-images.png
```

---

# 6. 第一部分任务 2：CCE 集群搭建

这一部分主要在华为云控制台完成。

## 6.1 创建 CCE 集群

在华为云 CCE 控制台创建 Kubernetes 集群，建议：

| 项目 | 建议值 |
|---|---|
| 集群类型 | CCE 标准集群 |
| Kubernetes 版本 | `>= 1.27` |
| Worker 节点数 | `2` |
| 节点规格 | `2 vCPU / 4GB` |
| 网络插件 | Yangtse CNI 默认即可 |
| 计费方式 | 按需，注意代金券额度 |

创建完成后，在 CCE 控制台确认节点状态正常。

---

## 6.2 配置 kubectl

在 CCE 控制台下载 KubeConfig。

配置方式一般有两种：

### 方式一：使用本地 kubectl

把 KubeConfig 放到：

```text
~/.kube/config
```

然后测试：

```bash
kubectl get nodes
```

### 方式二：使用华为云 CloudShell

在 CloudShell 里直接操作集群。

---

## 6.3 验证节点

执行：

```bash
kubectl get nodes -o wide
```

正常输出应满足：

- 至少 2 个 Worker 节点
- `STATUS` 为 `Ready`
- 有 `VERSION` 列
- 版本 `>= 1.27`

### 报告截图建议

放到报告：

```text
第一部分 / 任务 2：CCE 集群搭建
```

截图内容：

- 命令 `kubectl get nodes -o wide`
- 节点名称
- 状态 `Ready`
- 版本 `VERSION`

建议截图命名：

```text
report/screenshots/08-cce-nodes.png
```

---

# 7. 第一部分任务 3：应用部署到 CCE

任务 3 需要把镜像部署到 CCE，并通过 ELB 公网 IP 访问 `/api/ping`。

---

## 7.1 修改镜像地址

打开：

```text
k8s/03-backend.yaml
```

找到：

```yaml
image: swr.cn-north-4.myhuaweicloud.com/<YOUR_ORG>/backend:v1
```

替换为真实地址，例如：

```yaml
image: swr.cn-north-4.myhuaweicloud.com/cloud-course-zhangsan/backend:v1
```

打开：

```text
k8s/04-frontend.yaml
```

找到：

```yaml
image: swr.cn-north-4.myhuaweicloud.com/<YOUR_ORG>/frontend:v1
```

替换为真实地址，例如：

```yaml
image: swr.cn-north-4.myhuaweicloud.com/cloud-course-zhangsan/frontend:v1
```

---

## 7.2 修改 Redis Secret

打开：

```text
k8s/01-configmap-secret.yaml
```

把：

```yaml
password: <YOUR_REDIS_PASSWORD_BASE64>
```

替换为 base64 后的密码。

例如：

```bash
echo -n "cloud123456" | base64
```

输出：

```text
Y2xvdWQxMjM0NTY=
```

则 YAML 写：

```yaml
password: Y2xvdWQxMjM0NTY=
```

---

## 7.3 注意部署顺序

当前 `02-redis.yaml` 中 Redis 会挂载 PVC：

```yaml
claimName: redis-data-pvc
```

因此要先创建 PVC，再创建 Redis。

推荐部署顺序：

```bash
kubectl apply -f k8s/01-configmap-secret.yaml
kubectl apply -f k8s/05-pvc.yaml
kubectl apply -f k8s/06-nginx-configmap.yaml
kubectl apply -f k8s/02-redis.yaml
kubectl apply -f k8s/03-backend.yaml
kubectl apply -f k8s/04-frontend.yaml
```

先不要急着应用 HPA，HPA 放到任务 6 再做：

```bash
kubectl apply -f k8s/07-hpa.yaml
```

---

## 7.4 查看 Pod 状态

执行：

```bash
kubectl get pods -o wide
```

正常应该看到：

```text
backend-xxxxx     Running
backend-yyyyy     Running
redis-xxxxx       Running
frontend-xxxxx    Running
```

任务书要求后端副本数为 2，所以应该有两个 backend Pod。

### 报告截图建议

放到报告：

```text
第一部分 / 任务 3：应用部署
```

截图内容：

- `kubectl get pods`
- 所有 Pod 都是 `Running`
- 后端有 2 个副本

建议截图命名：

```text
report/screenshots/09-cce-pods-running.png
```

---

## 7.5 查看 Service 和公网 IP

执行：

```bash
kubectl get svc
```

正常应该看到：

```text
backend-svc    LoadBalancer   ...   <EXTERNAL-IP>
frontend-svc   LoadBalancer   ...   <EXTERNAL-IP>
redis-svc      ClusterIP      ...
```

其中：

- `backend-svc` 是后端公网访问入口。
- `frontend-svc` 是前端公网访问入口。
- `redis-svc` 只在集群内部访问。

如果 `EXTERNAL-IP` 还在 `pending`，等一会儿再看。

### 报告截图建议

放到报告：

```text
第一部分 / 任务 3：应用部署
```

截图内容：

- `kubectl get svc`
- `backend-svc` 类型为 `LoadBalancer`
- `redis-svc` 类型为 `ClusterIP`
- 能看到公网 IP

建议截图命名：

```text
report/screenshots/10-cce-services.png
```

---

## 7.6 访问后端 `/api/ping`

假设 `backend-svc` 的公网 IP 是：

```text
1.2.3.4
```

执行：

```bash
curl http://1.2.3.4/api/ping
```

正常返回：

```json
{"status":"ok"}
```

也可以浏览器打开：

```text
http://1.2.3.4/api/ping
```

### 报告截图建议

这是任务 3 的核心验收截图。

放到报告：

```text
第一部分 / 任务 3：应用部署 / 对外访问验证
```

截图内容：

- 浏览器地址栏或 curl 命令
- 返回 `{"status":"ok"}`

建议截图命名：

```text
report/screenshots/11-elb-api-ping.png
```

---

## 7.7 访问前端页面

如果 `frontend-svc` 也有公网 IP，例如：

```text
5.6.7.8
```

浏览器打开：

```text
http://5.6.7.8
```

应该看到你的姓名、学号、班级。

点击页面按钮后，应显示：

```json
{
  "status": "ok"
}
```

### 报告截图建议

放到报告：

```text
第一部分 / 任务 3：应用部署 / 前端访问验证
```

截图内容：

- 前端公网 IP
- 页面姓名学号
- 点击按钮后的 `status: ok`

建议截图命名：

```text
report/screenshots/12-elb-frontend.png
```

---

# 8. 第一部分任务 4：Redis 持久化存储

任务 4 要证明 Redis Pod 删除重建后，数据仍然存在。

---

## 8.1 查看 PVC 状态

执行：

```bash
kubectl get pvc
```

正常应该看到：

```text
redis-data-pvc   Bound   ...   10Gi
```

### 报告截图建议

放到报告：

```text
第一部分 / 任务 4：持久化存储
```

截图内容：

- `kubectl get pvc`
- `redis-data-pvc`
- `STATUS` 为 `Bound`

建议截图命名：

```text
report/screenshots/13-pvc-bound.png
```

---

## 8.2 找到 Redis Pod 名称

执行：

```bash
kubectl get pods | grep redis
```

得到类似：

```text
redis-6d4f5f6c7b-abcde   1/1   Running
```

Redis Pod 名称就是：

```text
redis-6d4f5f6c7b-abcde
```

---

## 8.3 写入测试数据

进入 Redis 容器：

```bash
kubectl exec -it <redis-pod-name> -- redis-cli -a <Redis明文密码>
```

例如：

```bash
kubectl exec -it redis-6d4f5f6c7b-abcde -- redis-cli -a cloud123456
```

进入后执行：

```redis
SET testkey hello
GET testkey
```

正常返回：

```text
OK
"hello"
```

### 报告截图建议

放到报告：

```text
第一部分 / 任务 4：持久化存储 / 写入数据
```

截图内容：

- `SET testkey hello`
- `GET testkey`
- 返回 `"hello"`

建议截图命名：

```text
report/screenshots/14-redis-set-before-delete.png
```

---

## 8.4 删除 Redis Pod

退出 redis-cli 后执行：

```bash
kubectl delete pod <redis-pod-name>
```

例如：

```bash
kubectl delete pod redis-6d4f5f6c7b-abcde
```

然后等待新 Pod 自动创建：

```bash
kubectl get pods | grep redis
```

等新 Redis Pod 变成 `Running`。

### 报告截图建议

放到报告：

```text
第一部分 / 任务 4：持久化存储 / 删除 Pod 重建
```

截图内容：

- `kubectl delete pod ...`
- 新 Redis Pod 重新 `Running`

建议截图命名：

```text
report/screenshots/15-redis-pod-recreated.png
```

---

## 8.5 重建后查询数据

进入新的 Redis Pod：

```bash
kubectl exec -it <new-redis-pod-name> -- redis-cli -a <Redis明文密码>
```

执行：

```redis
GET testkey
```

如果返回：

```text
"hello"
```

说明持久化成功。

### 报告截图建议

这是任务 4 的核心截图。

放到报告：

```text
第一部分 / 任务 4：持久化存储 / 重建后数据验证
```

截图内容：

- 新 Pod 中执行 `GET testkey`
- 返回 `"hello"`

建议截图命名：

```text
report/screenshots/16-redis-get-after-recreate.png
```

---

# 9. 第一部分任务 5：ConfigMap Volume 挂载

任务 5 要证明 Nginx 配置文件是通过 ConfigMap Volume 挂载进去的。

---

## 9.1 当前配置文件位置

ConfigMap 文件：

```text
k8s/06-nginx-configmap.yaml
```

前端 Deployment：

```text
k8s/04-frontend.yaml
```

挂载路径：

```text
/etc/nginx/conf.d/default.conf
```

---

## 9.2 查看前端 Pod 名称

执行：

```bash
kubectl get pods | grep frontend
```

得到类似：

```text
frontend-7f55cfdcdd-abcde   1/1   Running
```

---

## 9.3 进入前端 Pod 查看 Nginx 配置

执行：

```bash
kubectl exec -it <frontend-pod-name> -- cat /etc/nginx/conf.d/default.conf
```

正常能看到：

```nginx
location /api/ {
    proxy_pass http://backend-svc:80;
}
```

### 报告截图建议

放到报告：

```text
第一部分 / 任务 5：ConfigMap Volume 挂载
```

截图内容：

- `kubectl exec ... cat /etc/nginx/conf.d/default.conf`
- 能看到 `proxy_pass http://backend-svc:80;`

建议截图命名：

```text
report/screenshots/17-nginx-config-before.png
```

---

## 9.4 修改 ConfigMap 中的端口

打开：

```text
k8s/06-nginx-configmap.yaml
```

把：

```nginx
proxy_pass http://backend-svc:80;
```

临时改成：

```nginx
proxy_pass http://backend-svc:5001;
```

然后执行：

```bash
kubectl apply -f k8s/06-nginx-configmap.yaml
```

注意：

- ConfigMap 作为文件挂载时，内容更新通常会自动同步到 Pod 内文件，但可能有延迟。
- 如果短时间内没变化，等 1 分钟再检查。
- 有些情况下 Nginx 需要 reload 才会真正使用新配置，但任务书要求主要是 `cat` 文件验证更新。

---

## 9.5 再次查看 Pod 内配置

执行：

```bash
kubectl exec -it <frontend-pod-name> -- cat /etc/nginx/conf.d/default.conf
```

应该能看到：

```nginx
proxy_pass http://backend-svc:5001;
```

### 报告截图建议

这是任务 5 的核心截图。

放到报告：

```text
第一部分 / 任务 5：ConfigMap Volume 挂载 / 文件更新验证
```

截图内容：

- 修改后的 ConfigMap apply
- Pod 内 `cat` 出来的配置已经变成 `5001`

建议截图命名：

```text
report/screenshots/18-nginx-config-after.png
```

---

## 9.6 改回正确端口

截图完成后，一定要改回：

```nginx
proxy_pass http://backend-svc:80;
```

然后重新应用：

```bash
kubectl apply -f k8s/06-nginx-configmap.yaml
```

否则前端访问后端会失败。

---

## 9.7 报告中怎么写 Volume 挂载和 envFrom 区别

可以写：

```text
envFrom 适合注入简单的键值对配置，例如 Redis 地址、端口、运行环境等，应用可以通过环境变量直接读取。ConfigMap Volume 更适合挂载完整配置文件，例如 Nginx 配置、应用配置文件等，程序可以按照文件路径读取配置。对于 Nginx 这类主要通过配置文件工作的服务，使用 Volume 挂载更自然，也更方便在配置文件层面进行验证。
```

---

# 10. 第一部分任务 6：HPA 弹性伸缩

任务 6 要证明后端 Deployment 可以根据 CPU 使用率自动扩缩容。

---

## 10.1 确认 metrics-server 可用

执行：

```bash
kubectl top nodes
```

正常能看到节点 CPU、内存数据。

如果提示没有 metrics，等几分钟再试：

```bash
kubectl top pods
```

### 报告截图建议

放到报告：

```text
第一部分 / 任务 6：HPA 弹性伸缩 / metrics-server 验证
```

截图内容：

- `kubectl top nodes`
- 能看到 CPU 和内存指标

建议截图命名：

```text
report/screenshots/19-metrics-server.png
```

---

## 10.2 创建 HPA

执行：

```bash
kubectl apply -f k8s/07-hpa.yaml
```

查看：

```bash
kubectl get hpa
```

正常能看到：

```text
backend-hpa   Deployment/backend   ...   minpods 1   maxpods 4
```

### 报告截图建议

放到报告：

```text
第一部分 / 任务 6：HPA 弹性伸缩 / HPA 配置
```

截图内容：

- `kubectl get hpa`
- 能看到 `backend-hpa`
- `MINPODS=1`
- `MAXPODS=4`

建议截图命名：

```text
report/screenshots/20-hpa-created.png
```

---

## 10.3 确认后端 Service 公网 IP

执行：

```bash
kubectl get svc backend-svc
```

记下 `EXTERNAL-IP`。

假设为：

```text
1.2.3.4
```

则压测地址是：

```text
http://1.2.3.4/api/ping
```

---

## 10.4 开一个窗口监控 Pod 变化

窗口 1 执行：

```bash
kubectl get pods -w
```

观察 backend Pod 数量。

---

## 10.5 另一个窗口发起压测

如果有 `ab`：

```bash
ab -n 10000 -c 200 http://1.2.3.4/api/ping
```

如果没有 `ab`，Ubuntu 可以安装：

```bash
sudo apt-get install -y apache2-utils
```

如果不方便安装，也可以用简单循环模拟请求：

```bash
for i in $(seq 1 10000); do curl -s http://1.2.3.4/api/ping > /dev/null & done; wait
```

不过 `ab` 的效果更好，更符合任务书。

---

## 10.6 截图扩容

当看到 backend Pod 从 1 个变成 2 个或更多时截图。

也可以执行：

```bash
kubectl get hpa
kubectl get pods
```

### 报告截图建议

这是任务 6 的核心截图。

放到报告：

```text
第一部分 / 任务 6：HPA 弹性伸缩 / 扩容验证
```

截图内容：

- `kubectl get pods -w` 中 backend Pod 数量增加
- 或 `kubectl get hpa` 中 replicas 增加

建议截图命名：

```text
report/screenshots/21-hpa-scale-out.png
```

---

## 10.7 停止压测后等待缩容

停止压测后，等待几分钟。

查看：

```bash
kubectl get pods
kubectl get hpa
```

如果 Pod 数量缩回 1，截图。

### 报告截图建议

放到报告：

```text
第一部分 / 任务 6：HPA 弹性伸缩 / 缩容验证
```

截图内容：

- backend Pod 数量缩回 1
- 或 HPA 显示当前副本数降低

建议截图命名：

```text
report/screenshots/22-hpa-scale-in.png
```

---

## 10.8 如果 HPA 没触发怎么办

先查看：

```bash
kubectl describe hpa backend-hpa
```

再查看后端 Pod 资源：

```bash
kubectl top pods
```

可能原因：

1. 压测压力不够。
2. `/api/ping` 太轻量，CPU 打不满。
3. metrics-server 数据延迟。
4. HPA 评估周期未到。
5. requests.cpu 设置较大，CPU 利用率百分比不容易超过 60%。

如果确实没触发，可以在报告中提供：

- `kubectl describe hpa backend-hpa` 截图
- `kubectl top pods` 截图
- 压测命令截图
- 原因分析

任务书说明：如果未触发，但有排查日志和合理分析，也会酌情给分。

---

## 10.9 报告中 HPA 分析怎么写

可以写：

```text
HPA 的扩容并不是请求量增加后立即发生，而是依赖 metrics-server 周期性采集 Pod CPU 指标，再由 HPA Controller 按固定周期评估当前指标是否超过目标阈值。因此扩容存在一定延迟。缩容也不会立即执行，因为 Kubernetes 需要冷却时间避免副本数频繁上下波动。HPA 的价值在于业务高峰时自动增加副本保证服务能力，在低负载时缩减副本减少资源占用，从而降低云资源成本。
```

---

# 11. 第二部分：MPI 并行科学计算

本项目选择方向 B：MPI 并行科学计算。

推荐题目：

```text
题目 2：数值积分，梯形法/中点法
```

当前实现计算：

```text
∫0^1 4/(1+x^2) dx ≈ π
```

---

## 11.1 MPI 文件说明

| 文件 | 作用 |
|---|---|
| `mpi/serial_integral.py` | 串行数值积分 |
| `mpi/mpi_integral.py` | MPI 阻塞通信版 |
| `mpi/mpi_integral_nonblocking.py` | MPI 非阻塞通信版 |
| `mpi/benchmark.py` | 1/2/4 进程性能测试 |
| `mpi/plot_speedup.py` | 绘制实测加速比和 Amdahl 理论加速比 |
| `mpi/Dockerfile` | 构建 MPI 镜像 |
| `mpi/mpijob.yaml` | 在 CCE 上运行 MPIJob |

---

## 11.2 本地运行串行版

进入 MPI 目录：

```bash
cd /home/ouranooe/code/cloudComputing/design/mpi
```

运行：

```bash
python3 serial_integral.py --steps 10000000
```

正常输出类似：

```text
mode=serial
steps=10000000
pi=3.141592653590
time_seconds=1.234567
```

### 报告截图建议

放到报告：

```text
第二部分 / B-1：并行算法实现 / 串行结果
```

截图内容：

- 命令
- π 的近似值
- 运行时间

建议截图命名：

```text
report/screenshots/23-mpi-serial-result.png
```

---

## 11.3 本地运行 MPI 阻塞版

如果本地安装了 MPI 和 mpi4py：

```bash
mpirun -n 4 python3 mpi_integral.py --steps 10000000
```

正常输出类似：

```text
mode=mpi_blocking
processes=4
steps=10000000
pi=3.141592653590
time_seconds=0.456789
```

### 报告截图建议

放到报告：

```text
第二部分 / B-1：并行算法实现 / MPI 并行结果
```

截图内容：

- 命令
- `processes=4`
- π 的近似值
- 与串行结果一致

建议截图命名：

```text
report/screenshots/24-mpi-blocking-result.png
```

---

## 11.4 本地运行 MPI 非阻塞版

执行：

```bash
mpirun -n 4 python3 mpi_integral_nonblocking.py --steps 10000000
```

正常输出类似：

```text
mode=mpi_nonblocking
processes=4
steps=10000000
pi=3.141592653590
time_seconds=0.445678
```

### 报告截图建议

放到报告：

```text
第二部分 / B-3：非阻塞通信优化
```

截图内容：

- 命令
- `mode=mpi_nonblocking`
- 运行时间

建议截图命名：

```text
report/screenshots/25-mpi-nonblocking-result.png
```

---

## 11.5 性能测试

执行：

```bash
python3 benchmark.py --steps 10000000 --repeats 3
```

该脚本会依次运行：

```bash
mpirun -n 1 python mpi_integral.py --steps 10000000
mpirun -n 2 python mpi_integral.py --steps 10000000
mpirun -n 4 python mpi_integral.py --steps 10000000
```

每个进程数运行 3 次，取平均。

输出文件：

```text
benchmark_results.csv
```

内容类似：

```csv
processes,average_time,speedup
1,1.200000,1.000000
2,0.700000,1.714286
4,0.430000,2.790698
```

### 报告截图建议

放到报告：

```text
第二部分 / B-2：性能测试与 Amdahl 分析
```

截图内容：

- `benchmark.py` 运行过程
- 1/2/4 进程时间
- 最好再截图 `benchmark_results.csv`

建议截图命名：

```text
report/screenshots/26-mpi-benchmark.png
```

---

## 11.6 绘制加速比图

执行：

```bash
python3 plot_speedup.py --input benchmark_results.csv --output speedup.png
```

生成：

```text
speedup.png
```

把图复制到报告截图目录：

```bash
cp speedup.png ../report/screenshots/27-mpi-speedup.png
```

### 报告截图建议

放到报告：

```text
第二部分 / B-2：性能测试与 Amdahl 分析 / 加速比图
```

插入图片：

```text
report/screenshots/27-mpi-speedup.png
```

---

## 11.7 在 CCE 上运行 MPIJob

如果课程要求必须在 CCE 上跑 MPI，需要先部署 MPI Operator。

老师通常会提供：

```text
mpi-operator.yaml
```

部署：

```bash
kubectl apply -f mpi-operator.yaml
```

然后构建 MPI 镜像：

```bash
cd /home/ouranooe/code/cloudComputing/design
```

```bash
docker build -t mpi-integral:v1 ./mpi
```

打标签：

```bash
docker tag mpi-integral:v1 swr.cn-north-4.myhuaweicloud.com/cloud-course-zhangsan/mpi-integral:v1
```

推送：

```bash
docker push swr.cn-north-4.myhuaweicloud.com/cloud-course-zhangsan/mpi-integral:v1
```

修改：

```text
mpi/mpijob.yaml
```

把：

```text
<YOUR_ORG>
```

替换为你的 SWR 组织名。

提交 MPIJob：

```bash
kubectl apply -f mpi/mpijob.yaml
```

查看 Pod：

```bash
kubectl get pods
```

查看 Launcher Pod 日志：

```bash
kubectl logs <launcher-pod-name>
```

### 报告截图建议

放到报告：

```text
第二部分 / B-0：环境部署
```

截图内容：

- MPI Operator 部署成功
- `kubectl get pods` 中有 Launcher 和 Worker Pod
- Launcher 日志输出 π 结果

建议截图命名：

```text
report/screenshots/28-mpi-cce-pods.png
report/screenshots/29-mpi-cce-logs.png
```

---

## 11.8 报告中的 MPI 通信模式说明

可以写：

```text
本实验将积分区间 [0, 1] 按 MPI 进程数划分为多个子区间。每个进程根据自己的 rank 计算对应子区间上的局部积分和 local_total。阻塞版本中，各进程通过 Reduce 操作将 local_total 汇总到 rank 0，rank 0 负责计算最终 π 近似值。非阻塞版本中，非 root 进程使用 Isend 将 local_total 发送给 rank 0，rank 0 使用 Irecv 非阻塞接收各进程结果，最后求和得到全局积分值。
```

通信示意图可以画成：

```text
rank 0: local_total_0 ┐
rank 1: local_total_1 ├── Reduce / Isend+Irecv ──> rank 0 汇总 total ──> π
rank 2: local_total_2 ┤
rank 3: local_total_3 ┘
```

---

## 11.9 报告中的 Amdahl 分析怎么写

可以写：

```text
根据 Amdahl 定律，并行程序的理论加速比为 S(p)=1/((1-f)+f/p)，其中 f 表示可并行部分比例，p 表示进程数。实验中数值积分的大部分循环计算可以并行化，因此 f 较高。但实测加速比通常低于线性加速，这是因为 MPI 进程创建、通信、同步、Python 解释器开销以及负载划分等因素都会带来额外成本。当进程数增加时，每个进程的计算量下降，但通信和同步开销占比上升，因此加速比不会无限接近进程数。
```

---

# 12. 实验报告应该怎么写

建议报告结构如下。

---

## 12.1 封面

包含：

```text
课程名称：云计算技术
课程代码：SCAI004712
题目：云计算技术课程设计
姓名：你的姓名
学号：你的学号
班级：你的班级
日期：提交日期
```

---

## 12.2 华为云环境信息

写：

```text
本实验使用华为云 CCE 作为 Kubernetes 运行环境，使用 SWR 存储 Docker 镜像，使用 ELB 暴露 LoadBalancer Service，使用 EVS 云硬盘作为 Redis PVC 的后端存储。
```

插入截图：

```text
08-cce-nodes.png
```

说明：

```text
图 x 展示了 CCE 集群 Worker 节点状态，两个节点均为 Ready，Kubernetes 版本满足课程设计要求。
```

---

## 12.3 第一部分任务 1：应用容器化

建议写：

```text
后端使用 Flask 实现 REST API，提供 /api/ping 用于健康检查，提供 /api/redis/set 和 /api/redis/get 用于 Redis 读写测试。后端 Dockerfile 采用多阶段构建，第一阶段安装 Python 依赖，第二阶段只复制运行所需依赖和代码，以减小运行时镜像体积。requirements.txt 中除 flask 和 redis 外，还额外加入 requests 包，满足课程设计要求。

前端使用 Nginx 托管静态页面，并通过反向代理将 /api/ 请求转发到 Flask 后端。首页包含本人姓名、学号和班级，便于验收识别。本地使用 docker compose 同时启动 backend、frontend 和 redis 三个服务，验证前后端通信正常。
```

插入截图：

```text
01-docker-compose-ps.png
02-local-api-ping.png
04-local-frontend.png
05-backend-log.png
07-swr-images.png
```

---

## 12.4 第一部分任务 2：CCE 集群搭建

写：

```text
在华为云 CCE 控制台创建 Kubernetes 集群，Kubernetes 版本不低于 1.27，包含 2 个 Worker 节点。配置 KubeConfig 后，使用 kubectl get nodes -o wide 验证节点状态，所有 Worker 节点均为 Ready。
```

插入截图：

```text
08-cce-nodes.png
```

---

## 12.5 第一部分任务 3：应用部署

写：

```text
将后端和前端镜像推送到华为云 SWR 后，在 Kubernetes YAML 中引用 SWR 镜像地址。后端 Deployment 设置 replicas=2，并配置 resources requests 和 limits；Redis Deployment 设置 replicas=1，内存 limit 不超过 512Mi；backend-svc 使用 LoadBalancer 类型并添加华为云 ELB 注解，对外暴露 /api/ping；redis-svc 使用 ClusterIP 类型，仅供集群内部访问。Redis 地址通过 ConfigMap 注入，Redis 密码通过 Secret 注入，避免在代码中硬编码敏感信息。
```

插入截图：

```text
09-cce-pods-running.png
10-cce-services.png
11-elb-api-ping.png
12-elb-frontend.png
```

---

## 12.6 第一部分任务 4：持久化存储

写：

```text
为 Redis 创建 PersistentVolumeClaim，storageClassName 使用华为云 csi-disk，并将 PVC 挂载到 Redis 容器的 /data 目录。Redis 开启 AOF 持久化后，写入 testkey=hello，删除 Redis Pod 触发重建，再次查询 testkey 仍返回 hello，说明数据已持久化到云硬盘中，Pod 重建不会导致数据丢失。
```

插入截图：

```text
13-pvc-bound.png
14-redis-set-before-delete.png
15-redis-pod-recreated.png
16-redis-get-after-recreate.png
```

---

## 12.7 第一部分任务 5：ConfigMap Volume 挂载

写：

```text
Nginx 反向代理配置以 ConfigMap 形式保存，并通过 Volume 挂载到前端 Pod 的 /etc/nginx/conf.d/default.conf。修改 ConfigMap 中后端端口后，重新 apply 并进入 Pod 查看配置文件，能够观察到挂载文件内容已更新。
```

再写 Volume 和 envFrom 区别：

```text
envFrom 适合注入简单键值对配置，例如 Redis 地址、端口和运行环境；ConfigMap Volume 适合挂载完整配置文件，例如 Nginx 配置文件。对于 Nginx 这类通过文件读取配置的服务，使用 Volume 挂载更符合使用方式，也便于在 Pod 内直接检查配置内容。
```

插入截图：

```text
17-nginx-config-before.png
18-nginx-config-after.png
```

---

## 12.8 第一部分任务 6：HPA 弹性伸缩

写：

```text
为后端 Deployment 创建 HorizontalPodAutoscaler，设置 minReplicas=1、maxReplicas=4、CPU 目标利用率为 60%。通过 ab 对 /api/ping 接口进行并发压测，同时使用 kubectl get pods -w 观察后端 Pod 数量变化。当 CPU 利用率超过阈值后，HPA 自动增加后端副本数；停止压测后，经过冷却时间，副本数逐渐缩回。
```

分析写：

```text
HPA 扩容存在延迟，因为 metrics-server 需要周期性采集指标，HPA Controller 也按固定周期评估扩缩容条件。缩容同样存在冷却时间，目的是避免负载短时间波动导致副本频繁增减。HPA 可以在业务高峰时增加副本保证服务能力，在低负载时减少副本节省云资源费用。
```

插入截图：

```text
19-metrics-server.png
20-hpa-created.png
21-hpa-scale-out.png
22-hpa-scale-in.png
```

如果 HPA 未触发，也插入：

```text
kubectl describe hpa backend-hpa
kubectl top pods
压测命令截图
```

并分析原因。

---

## 12.9 第二部分 MPI 实验记录

写：

```text
第二部分选择 MPI 并行科学计算方向，实验题目为数值积分。目标是计算 ∫0^1 4/(1+x^2) dx，该积分理论值为 π。串行版本由单进程完成全部区间计算；MPI 并行版本根据进程 rank 将积分区间划分为多个子区间，每个进程计算局部积分和，最后通过 Reduce 或非阻塞通信汇总到 rank 0。
```

插入截图：

```text
23-mpi-serial-result.png
24-mpi-blocking-result.png
25-mpi-nonblocking-result.png
26-mpi-benchmark.png
27-mpi-speedup.png
28-mpi-cce-pods.png
29-mpi-cce-logs.png
```

性能分析表格：

| 进程数 p | 平均运行时间 T(p) / s | 实测加速比 S | Amdahl 理论值 |
|---|---:|---:|---:|
| 1 | 根据实验填写 | 1.00 | 1.00 |
| 2 | 根据实验填写 | 根据实验填写 | 根据脚本填写 |
| 4 | 根据实验填写 | 根据实验填写 | 根据脚本填写 |

---

## 12.10 总结与收获

不少于 200 字。可以从这些角度写：

1. 容器化让应用环境更一致。
2. Kubernetes 通过 Deployment 和 Service 管理应用生命周期和访问入口。
3. ConfigMap/Secret 实现配置与代码分离。
4. PVC 解决有状态服务的数据持久化问题。
5. HPA 体现云计算弹性伸缩能力。
6. MPI 展示了并行计算中任务划分、通信和同步对性能的影响。
7. 实测加速比低于理论线性加速，说明通信开销和系统开销不可忽略。

示例：

```text
通过本次课程设计，我完整实践了从应用开发、容器化、本地联调、镜像推送到 Kubernetes 部署的流程。相比传统直接部署程序的方式，容器化能够将运行环境和应用依赖打包在一起，减少环境差异带来的问题。Kubernetes 的 Deployment、Service、ConfigMap、Secret 和 PVC 分别解决了副本管理、服务发现、配置管理、敏感信息管理和数据持久化等问题，使应用更接近真实云原生部署方式。HPA 实验让我理解了云计算弹性伸缩的基本机制，也认识到扩缩容并不是瞬时完成的，而是受到指标采集周期和冷却时间影响。MPI 实验中，虽然数值积分具有较高的可并行性，但实测加速比仍然低于理想线性加速，说明通信、同步和进程调度开销会影响并行效率。整体来看，本实验加深了我对云计算平台、容器编排和并行计算性能分析的理解。
```

---

# 13. 截图清单总表

| 编号 | 截图文件名建议 | 对应报告位置 | 截图内容 |
|---:|---|---|---|
| 1 | `01-docker-compose-ps.png` | 任务 1 | 三个本地容器 Up |
| 2 | `02-local-api-ping.png` | 任务 1 | 本地 `/api/ping` 返回 ok |
| 3 | `03-local-redis-api.png` | 任务 1 | 本地 Redis set/get 成功 |
| 4 | `04-local-frontend.png` | 任务 1 | 前端页面含姓名学号，按钮返回 ok |
| 5 | `05-backend-log.png` | 任务 1 | 后端日志显示收到请求 |
| 6 | `06-local-images.png` | 任务 1 | 本地 backend/frontend 镜像 |
| 7 | `07-swr-images.png` | 任务 1 | SWR 控制台镜像列表，含 tag |
| 8 | `08-cce-nodes.png` | 任务 2 | `kubectl get nodes -o wide` |
| 9 | `09-cce-pods-running.png` | 任务 3 | CCE Pod 全部 Running |
| 10 | `10-cce-services.png` | 任务 3 | Service，含 LoadBalancer 和 ClusterIP |
| 11 | `11-elb-api-ping.png` | 任务 3 | ELB 公网 IP 访问 `/api/ping` |
| 12 | `12-elb-frontend.png` | 任务 3 | 前端公网页面访问成功 |
| 13 | `13-pvc-bound.png` | 任务 4 | PVC 为 Bound |
| 14 | `14-redis-set-before-delete.png` | 任务 4 | Redis 写入 testkey |
| 15 | `15-redis-pod-recreated.png` | 任务 4 | 删除 Pod 后重建 |
| 16 | `16-redis-get-after-recreate.png` | 任务 4 | 重建后 GET testkey 仍为 hello |
| 17 | `17-nginx-config-before.png` | 任务 5 | Pod 内查看原 Nginx 配置 |
| 18 | `18-nginx-config-after.png` | 任务 5 | 修改 ConfigMap 后配置文件更新 |
| 19 | `19-metrics-server.png` | 任务 6 | `kubectl top nodes` 有数据 |
| 20 | `20-hpa-created.png` | 任务 6 | `kubectl get hpa` |
| 21 | `21-hpa-scale-out.png` | 任务 6 | Pod 数量扩容 |
| 22 | `22-hpa-scale-in.png` | 任务 6 | Pod 数量缩容 |
| 23 | `23-mpi-serial-result.png` | B-1 | 串行 π 结果 |
| 24 | `24-mpi-blocking-result.png` | B-1 | MPI 阻塞版结果 |
| 25 | `25-mpi-nonblocking-result.png` | B-3 | MPI 非阻塞版结果 |
| 26 | `26-mpi-benchmark.png` | B-2 | 1/2/4 进程性能测试 |
| 27 | `27-mpi-speedup.png` | B-2 | 加速比折线图 |
| 28 | `28-mpi-cce-pods.png` | B-0 | CCE 上 MPI Pod |
| 29 | `29-mpi-cce-logs.png` | B-0 | Launcher Pod 日志 |

---

# 14. 常见问题排查

## 14.1 Docker Compose 启动失败

查看日志：

```bash
docker compose logs
```

重新构建：

```bash
docker compose up --build -d
```

彻底清理后重启：

```bash
docker compose down
```

```bash
docker compose up --build -d
```

---

## 14.2 前端访问不到后端

本地检查：

```bash
curl http://localhost:5000/api/ping
curl http://localhost:8080/api/ping
```

如果第一个成功、第二个失败，说明 Nginx 反向代理可能有问题。

检查：

```text
app/frontend/nginx.conf
```

本地应该是：

```nginx
proxy_pass http://backend:5000;
```

Kubernetes 中应该是：

```nginx
proxy_pass http://backend-svc:80;
```

---

## 14.3 Redis 连接失败

检查后端环境变量：

```bash
kubectl describe pod <backend-pod-name>
```

检查 ConfigMap：

```bash
kubectl get configmap backend-config -o yaml
```

检查 Secret：

```bash
kubectl get secret redis-secret -o yaml
```

检查 Redis Pod 日志：

```bash
kubectl logs <redis-pod-name>
```

---

## 14.4 Pod 一直 ImagePullBackOff

查看：

```bash
kubectl describe pod <pod-name>
```

常见原因：

1. 镜像地址写错。
2. SWR 组织名写错。
3. 镜像没有 push 成功。
4. CCE 没有权限拉私有镜像。
5. tag 写错，例如 YAML 写 `v1`，但实际推的是 `latest`。

处理：

```bash
docker images
```

确认镜像 tag。

```bash
docker push <你的SWR镜像地址>
```

确认推送成功。

---

## 14.5 PVC 一直 Pending

查看：

```bash
kubectl describe pvc redis-data-pvc
```

可能原因：

1. `storageClassName: csi-disk` 不存在。
2. 当前集群或可用区不支持该 StorageClass。
3. 云硬盘配额不足。

查看集群可用 StorageClass：

```bash
kubectl get storageclass
```

如果实际名字不是 `csi-disk`，需要修改：

```text
k8s/05-pvc.yaml
```

中的：

```yaml
storageClassName: csi-disk
```

---

## 14.6 HPA 没有扩容

查看：

```bash
kubectl describe hpa backend-hpa
kubectl top pods
kubectl top nodes
```

可能原因：

1. metrics-server 还没采集到数据。
2. 压测时间太短。
3. `/api/ping` 太轻量，CPU 不够高。
4. HPA 冷却时间未到。
5. requests.cpu 设置较高，利用率不容易超过 60%。

可以增加压测压力：

```bash
ab -n 50000 -c 500 http://<ELB_IP>/api/ping
```

如果仍未触发，就把排查截图和原因分析写进报告。

---

## 14.7 MPI 本地运行失败

如果提示：

```text
mpirun: command not found
```

说明本地没有 MPI。

Ubuntu 可以安装：

```bash
sudo apt-get install -y openmpi-bin libopenmpi-dev
```

如果提示：

```text
ModuleNotFoundError: No module named 'mpi4py'
```

安装：

```bash
pip install mpi4py
```

如果不想本地装，可以构建 Docker 镜像或在 CCE 上运行。

---

## 14.8 MPIJob 没有成功

查看：

```bash
kubectl get pods
kubectl describe pod <launcher-pod-name>
kubectl logs <launcher-pod-name>
```

常见原因：

1. MPI Operator 没有安装。
2. `mpi/mpijob.yaml` 里的镜像地址没替换。
3. MPI 镜像没有推送到 SWR。
4. Worker Pod 资源不足。
5. CCE 节点 CPU/内存不足。

---

# 最终提交前检查清单

提交前确认：

- [ ] `app/frontend/static/index.html` 已替换姓名、学号、班级。
- [ ] `k8s/*.yaml` 中的 `<YOUR_ORG>` 已替换。
- [ ] `k8s/01-configmap-secret.yaml` 中 Redis 密码已替换为 base64。
- [ ] backend/frontend 镜像已成功 push 到 SWR。
- [ ] CCE 中 Pod 全部 Running。
- [ ] `/api/ping` 可通过 ELB 公网 IP 访问。
- [ ] PVC 为 Bound。
- [ ] Redis 删除 Pod 后数据仍存在。
- [ ] ConfigMap Volume 挂载截图完成。
- [ ] HPA 扩容/缩容截图或排查分析完成。
- [ ] MPI 串行、并行、非阻塞、性能测试完成。
- [ ] 实验报告截图清晰，图号和说明完整。
- [ ] 代码已上传 GitHub/Gitee。
- [ ] 实验报告已导出 PDF。
