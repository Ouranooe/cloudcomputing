// 课程报告 Typst 模板
// 编译方式：cd report && typst compile course_report.typ

#set document(
  title: "云计算技术课程设计报告",
  author: "侯懿、吴昶之",
)

#set page(
  paper: "a4",
  margin: (x: 2.6cm, y: 2.4cm),
  numbering: none,
)

#set text(
  font: ("Noto Serif CJK SC", "Source Han Serif SC", "SimSun"),
  size: 11pt,
  lang: "zh",
  region: "cn",
)

#set par(
  leading: 0.78em,
  first-line-indent: 2em,
  justify: true,
)

#set heading(numbering: "1.1")
#show heading: it => {
  set text(font: ("Noto Sans CJK SC", "Source Han Sans SC", "SimHei"))
  it
}

#let info-row(label, value) = grid(
  columns: (3cm, 1fr),
  gutter: 0.8em,
  [#strong(label)],
  [#value],
)

#let code-block(body) = block(
  fill: luma(245),
  inset: 10pt,
  radius: 4pt,
  stroke: 0.5pt + luma(220),
  width: 100%,
  body,
)

#let shot(caption) = figure(
  rect(
    width: 100%,
    height: 5.8cm,
    stroke: 0.8pt + luma(170),
    fill: luma(250),
  )[
    #align(center + horizon)[#text(fill: luma(90))[截图占位：#caption]]
  ],
  caption: caption,
)

#let source-file(path, lang: "text") = [
  == #path
  #code-block[
    #raw(read(path), lang: lang)
  ]
]

#let page-numbering(n, ..rest) = [第 #n 页]

#let cover-line(value) = [
  #align(center)[#text(size: 15pt)[#value]]
  #v(-0.35em)
  #line(length: 7.2cm, stroke: 0.6pt + black)
]

#let cover-row(label, value) = grid(
  columns: (3.2cm, 7.2cm),
  column-gutter: 0.6cm,
  align: (right + horizon, center + horizon),
  text(size: 15pt)[#label：],
  cover-line(value),
)

#align(center)[
  #v(1.0cm)
  #image("img/西南交通大学.png", width: 12cm)

  #v(1.0cm)
  #image("img/校徽.jpg", width: 4cm)

  #v(0.8cm)
  #text(size: 20pt, weight: "bold")[《云计算技术》]

  #v(0.25cm)
  #text(size: 16pt)[课程设计报告]

  #v(1.00cm)
  #grid(
    columns: (1fr),
    row-gutter: 0.40cm,
    cover-row([年　　级], [2023 级]),
    cover-row([学　　院], [计算机与人工智能学院]),
    cover-row([专　　业], [软件工程]),
    cover-row([教学班级], [软件 2023-02 班]),
    cover-row([姓　　名], [侯懿、吴昶之]),
    cover-row([学　　号], [2023115323、2023111767]),
    cover-row([指导教师], [丛荣]),
    cover-row([完成日期], [#datetime.today().display("[year] 年 [month] 月 [day] 日")]),
  )
]

#pagebreak()

#outline(title: [目录])

#pagebreak()

#counter(page).update(1)
#set page(
  numbering: page-numbering,
  number-align: center + bottom,
  header-ascent: 30%,
  header: [
    #set text(size: 11pt)
    #box(width: 100%)[
      #align(center)[云计算技术课程设计报告]
      #v(3pt)
      #line(length: 100%, stroke: 0.5pt + luma(120))
    ]
  ],
)

= 华为云环境信息

本实验使用华为云 CCE 作为 Kubernetes 运行环境，使用 SWR 存储 Docker 镜像，使用 ELB 暴露 LoadBalancer Service，使用 EVS 云硬盘作为 Redis PVC 的后端存储。集群中部署 Flask 后端、Redis 数据库和 Nginx 前端，并通过 Kubernetes 的 Deployment、Service、ConfigMap、Secret、PVC 和 HPA 完成课程设计要求。

#table(
  columns: (3.4cm, 1fr),
  inset: 8pt,
  align: horizon,
  [账号 Region], [填写华为云 Region，例如 cn-southwest-2],
  [CCE 集群版本], [填写 Kubernetes 版本，例如 v1.27 或更高],
  [节点规格], [填写节点 CPU、内存、节点数量，或用截图代替],
  [镜像仓库], [华为云 SWR，填写组织名和镜像 tag],
  [存储类型], [EVS 云硬盘，对应 Redis PVC],
)

#shot([华为云 CCE 集群节点状态])

图中应包含 `kubectl get nodes -o wide` 或 CCE 控制台节点状态。节点状态为 Ready，Kubernetes 版本满足课程设计要求。

= 第一部分实验记录

== 任务 1：应用容器化

=== 操作步骤摘要

后端使用 Flask 实现 REST API，提供 `/api/ping` 用于健康检查，提供 `/api/redis/set` 和 `/api/redis/get` 用于 Redis 读写测试。后端 Dockerfile 采用多阶段构建，第一阶段安装 Python 依赖，第二阶段只复制运行所需依赖和代码，以减小运行时镜像体积。`requirements.txt` 中除 Flask 和 Redis 客户端外，还加入自选 Python 包，满足课程任务要求。

前端使用 Nginx 托管静态页面，并通过反向代理将 `/api/` 请求转发到 Flask 后端。首页展示姓名、学号和班级，便于验收识别。本地使用 Docker Compose 同时启动 backend、frontend 和 redis 三个服务，验证前后端通信和 Redis 读写功能正常。随后分别构建 backend 和 frontend 镜像，打上 SWR 仓库标签并推送到华为云 SWR。

=== 关键截图

#shot([Docker Compose 本地容器运行状态])
#shot([本地 `/api/ping` 接口返回 ok])
#shot([本地前端页面访问成功])
#shot([后端日志显示收到请求])
#shot([SWR 控制台镜像列表])

=== 问题与解决方案

本任务常见问题包括镜像构建依赖安装失败、Nginx 反向代理地址错误、SWR 登录信息或组织名填写错误。解决方法是先在本地通过 `docker compose ps`、`docker compose logs` 和浏览器访问结果确认服务正常，再检查镜像 tag 是否与 SWR 仓库地址一致，最后重新执行登录、打 tag 和 push 操作。

== 任务 2：CCE 集群搭建

=== 操作步骤摘要

在华为云 CCE 控制台创建 Kubernetes 集群，版本不低于 1.27，并配置至少两个 Worker 节点。集群创建完成后下载 KubeConfig，在本地或 CloudShell 中配置 `kubectl`，通过 `kubectl get nodes -o wide` 验证节点状态、节点版本和内网 IP。

=== 关键截图

#shot([CCE 控制台集群信息])
#shot([`kubectl get nodes -o wide` 输出])

=== 问题与解决方案

如果 `kubectl` 无法访问集群，通常需要检查 KubeConfig 是否下载正确、当前 context 是否切换到目标集群，以及本地网络是否允许访问集群 API Server。若节点未 Ready，需要在 CCE 控制台查看节点事件和资源状态。

== 任务 3：应用部署到 CCE

=== 操作步骤摘要

将后端和前端镜像推送到华为云 SWR 后，在 Kubernetes YAML 中引用 SWR 镜像地址。后端 Deployment 设置多个副本并配置资源 requests 和 limits；Redis 使用单副本运行，并通过 Service 在集群内部提供访问；前端使用 Nginx 对外提供页面访问。`backend-svc` 使用 LoadBalancer 类型并添加华为云 ELB 注解，对外暴露 `/api/ping`，`redis-svc` 使用 ClusterIP 类型，仅供集群内部访问。Redis 地址、端口和密码分别通过 ConfigMap 与 Secret 注入，避免在代码中硬编码配置。

=== 关键截图

#shot([CCE 中 Pod 全部 Running])
#shot([Service 列表包含 LoadBalancer 和 ClusterIP])
#shot([通过 ELB 公网 IP 访问 `/api/ping` 成功])
#shot([前端公网页面访问成功])

=== 问题与解决方案

部署时可能出现 Pod ImagePullBackOff、Service 无公网地址、后端无法连接 Redis 等问题。处理时先查看 `kubectl describe pod` 和 `kubectl logs`，确认镜像地址、SWR 权限、环境变量和 Service 名称是否正确。若 LoadBalancer 长时间无公网地址，需要检查 ELB 注解和华为云资源配额。

== 任务 4：Redis 持久化存储

=== 操作步骤摘要

为 Redis 创建 PersistentVolumeClaim，`storageClassName` 使用华为云 `csi-disk`，并将 PVC 挂载到 Redis 容器的 `/data` 目录。Redis 启用 AOF 持久化后，通过接口写入 `testkey=hello`，删除 Redis Pod 触发重建，再次查询 `testkey`。如果仍能得到原值，说明数据已持久化到云硬盘，Pod 重建不会导致数据丢失。

=== 关键截图

#shot([PVC 状态为 Bound])
#shot([删除 Redis Pod 前写入 testkey])
#shot([Redis Pod 删除后自动重建])
#shot([重建后查询 testkey 仍为 hello])

=== 问题与解决方案

如果 PVC 长时间 Pending，需要检查 CCE 集群是否支持对应 StorageClass、EVS 配额是否充足、PVC 访问模式和容量是否合理。如果重建后数据丢失，需要确认 Redis 是否真正挂载到 `/data`，以及 Redis 是否开启 AOF 或其他持久化策略。

== 任务 5：ConfigMap Volume 挂载

=== 操作步骤摘要

Nginx 反向代理配置以 ConfigMap 形式保存，并通过 Volume 挂载到前端 Pod 的 `/etc/nginx/conf.d/default.conf`。修改 ConfigMap 后重新 apply，并进入前端 Pod 查看配置文件内容，验证挂载文件能够更新。

`envFrom` 适合注入简单键值对配置，例如 Redis 地址、端口和运行环境；ConfigMap Volume 适合挂载完整配置文件，例如 Nginx 配置文件。对于 Nginx 这类通过文件读取配置的服务，使用 Volume 挂载更符合实际使用方式，也便于在 Pod 内直接检查配置内容。

=== 关键截图

#shot([Pod 内查看原 Nginx 配置])
#shot([修改 ConfigMap 后配置文件更新])

=== 问题与解决方案

若 Pod 内文件没有更新，需要确认 ConfigMap 名称、volume 名称、mountPath 和 subPath 是否一致。对于使用 subPath 挂载的配置文件，更新 ConfigMap 后可能需要重启 Pod 才能看到新内容。

== 任务 6：HPA 弹性伸缩

=== 操作步骤摘要

为后端 Deployment 创建 HorizontalPodAutoscaler，设置 `minReplicas=1`、`maxReplicas=4`，CPU 目标利用率为 60%。通过压测工具持续请求 `/api/ping` 接口，同时使用 `kubectl get pods -w` 和 `kubectl get hpa` 观察后端 Pod 数量变化。当 CPU 利用率超过阈值后，HPA 自动增加后端副本数；停止压测后，经过冷却时间，副本数逐渐缩回。

=== 关键截图

#shot([metrics-server 可采集资源指标])
#shot([HPA 创建成功])
#shot([压测期间后端 Pod 扩容])
#shot([停止压测后后端 Pod 缩容])

=== 问题与解决方案

HPA 扩容存在延迟，因为 metrics-server 需要周期性采集指标，HPA Controller 也按固定周期评估扩缩容条件。缩容同样存在冷却时间，目的是避免负载短时间波动导致副本频繁增减。若 HPA 未触发，需要检查 metrics-server 是否正常、Deployment 是否配置 CPU requests、压测流量是否足够，以及 HPA 评估周期是否已经到达。

= 第二部分实验记录

== 实验方向与目标

第二部分选择 MPI 并行科学计算方向，实验题目为数值积分。目标是计算 $integral_0^1 4 / (1 + x^2) dif x$ 的近似值，该积分理论值为 $pi$。串行版本由单进程完成全部区间计算；MPI 并行版本根据进程 rank 将积分区间划分为多个子区间，每个进程计算局部积分和，最后通过 Reduce 或非阻塞通信汇总到 rank 0。

== 代码说明

`serial_integral.py` 实现串行数值积分，用于提供基准运行时间。`mpi_integral.py` 使用阻塞通信方式完成并行计算，各进程计算局部区间后由 rank 0 汇总结果。`mpi_integral_nonblocking.py` 使用非阻塞通信改进汇总过程，减少等待带来的开销。`benchmark.py` 负责批量运行不同进程数下的实验，`plot_speedup.py` 根据测试结果绘制加速比图表。

== 实验步骤

1. 运行串行程序，记录积分结果和基准时间。
2. 运行 MPI 阻塞版本，分别测试 2、4 个进程下的结果和时间。
3. 运行 MPI 非阻塞版本，对比不同通信方式的耗时差异。
4. 执行 benchmark 脚本，生成性能数据。
5. 使用 plot 脚本绘制实测加速比和 Amdahl 理论加速比图表。
6. 如课程要求在 CCE 上运行，则构建 MPI 镜像并通过 MPIJob 提交任务。

== 关键截图

#shot([串行数值积分运行结果])
#shot([MPI 阻塞版本运行结果])
#shot([MPI 非阻塞版本运行结果])
#shot([benchmark 性能测试输出])
#shot([MPI 加速比性能图表])
#shot([CCE 上 MPI Pod 运行状态])
#shot([CCE 上 MPI Job 日志])

== 性能分析

#table(
  columns: (1fr, 1.6fr, 1.3fr, 1.5fr),
  inset: 8pt,
  align: horizon,
  table.header([进程数 p], [平均运行时间 T(p) / s], [实测加速比 S], [Amdahl 理论值]),
  [1], [根据实验填写], [1.00], [1.00],
  [2], [根据实验填写], [根据实验填写], [根据脚本填写],
  [4], [根据实验填写], [根据实验填写], [根据脚本填写],
)

从性能结果看，数值积分问题具有较高的可并行性，随着进程数增加，整体运行时间应当下降，实测加速比也会提高。但加速比通常不会达到理想线性加速，因为 MPI 程序存在进程创建、任务划分、结果归约、通信同步和系统调度等额外开销。当计算规模较小时，通信开销占比更高，进程数增加带来的收益可能不明显；当计算规模增大时，并行计算优势会更容易体现。

= 总结与收获

通过本次课程设计，我完整实践了从应用开发、容器化、本地联调、镜像推送到 Kubernetes 部署的流程。相比传统直接部署程序的方式，容器化能够将运行环境和应用依赖打包在一起，减少环境差异带来的问题，也让程序在本地、镜像仓库和云端集群之间具有更一致的运行基础。Kubernetes 的 Deployment、Service、ConfigMap、Secret 和 PVC 分别解决了副本管理、服务发现、配置管理、敏感信息管理和数据持久化等问题，使应用部署方式更接近真实云原生系统。HPA 实验让我理解了云计算弹性伸缩的基本机制，也认识到扩缩容并不是瞬时完成的，而是受到指标采集周期、资源 requests、压测强度和冷却时间影响。Redis 持久化实验说明，有状态服务必须通过持久化卷保存关键数据，否则 Pod 重建会造成数据丢失。MPI 实验中，数值积分虽然具有较高的可并行性，但实测加速比仍会受到通信、同步和进程调度开销影响，因此并行程序不仅要关注任务能否拆分，还要关注拆分粒度和通信成本。整体来看，本实验加深了我对云计算平台、容器编排、弹性伸缩、持久化存储和并行计算性能分析的理解，也让我认识到工程实践中配置正确性、日志排查和实验记录同样重要。

= 附录

#set par(first-line-indent: 0em)

以下附录列出本课程设计中修改后的 Kubernetes YAML、Dockerfile 和核心 Python 代码。若最终提交使用 GitHub 仓库链接，也应确保仓库中这些文件与报告内容一致。

== Kubernetes YAML 文件

#source-file("../k8s/01-configmap-secret.yaml", lang: "yaml")
#source-file("../k8s/02-redis.yaml", lang: "yaml")
#source-file("../k8s/03-backend.yaml", lang: "yaml")
#source-file("../k8s/04-frontend.yaml", lang: "yaml")
#source-file("../k8s/05-pvc.yaml", lang: "yaml")
#source-file("../k8s/06-nginx-configmap.yaml", lang: "yaml")
#source-file("../k8s/07-hpa.yaml", lang: "yaml")
#source-file("../mpi/mpijob.yaml", lang: "yaml")

== Dockerfile

#source-file("../app/backend/Dockerfile", lang: "docker")
#source-file("../app/frontend/Dockerfile", lang: "docker")
#source-file("../mpi/Dockerfile", lang: "docker")

== 核心 Python 代码

#source-file("../app/backend/app.py", lang: "python")
#source-file("../mpi/serial_integral.py", lang: "python")
#source-file("../mpi/mpi_integral.py", lang: "python")
#source-file("../mpi/mpi_integral_nonblocking.py", lang: "python")
#source-file("../mpi/benchmark.py", lang: "python")
#source-file("../mpi/plot_speedup.py", lang: "python")
