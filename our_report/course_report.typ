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
  font: ("Noto Serif CJK SC"),
  size: 11pt,
  lang: "zh",
  region: "cn",
)

#set par(
  leading: 0.8em,
  first-line-indent: 2em,
  justify: true,
)

#set heading(numbering: none)
#show heading: it => {
  set text(font: ("Noto Sans CJK SC"))
  it
}

#let code-block(body) = block(
  fill: luma(245),
  inset: 10pt,
  radius: 4pt,
  stroke: 0.5pt + luma(220),
  width: 100%,
  body,
)

#let ref-shot(path, caption, width: 92%) = figure(
  image(path, width: width),
  caption: caption,
)

#let report-table(caption, body) = [
  #v(0.2cm)
  #align(center)[#text(weight: "bold")[#caption]]
  #v(0.12cm)
  #align(center)[#body]
  #v(0.25cm)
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

  #v(0.4cm)
  #text(size: 13pt, weight: "bold")[SCAI004712]

  #v(0.6cm)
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
    cover-row([学　　号], [2023115323、2023110767]),
    cover-row([指导教师], [丛荣]),
    cover-row([完成日期], [#datetime.today().display("[year] 年 [month] 月 [day] 日")]),
  )
]

#pagebreak()

#align(center)[
  #text(size: 16pt, weight: "bold")[小组成员分工]
]

#v(0.8cm)

#report-table([表 1：小组成员分工], table(
  columns: (2.5cm, 3cm, 7.2cm, 2.1cm),
  inset: 8pt,
  stroke: 0.6pt + black,
  align: center + horizon,
  table.header([*姓名*], [*学号*], [*主要分工*], [*分工比例*]),
  [侯懿], [2023115323], [应用容器化、Kubernetes 资源编排、前后端联调与报告统稿], [50%],
  [吴昶之], [2023110767], [CCE 环境搭建、MPI 并行实验、附加题整理与结果分析], [50%],
))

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

= 一、华为云环境信息

== 1.1 云平台基本信息

本次课程设计以华为云为实验平台，核心资源集中在 CCE、SWR、ELB 与云硬盘能力上。平台侧负责提供容器编排、镜像仓库、外网访问入口和持久化存储，业务侧由 Flask 后端、Nginx 前端、Redis 数据库以及 MPI 并行任务共同组成。报告按照任务书中“理解原理、修改模板、验证效果”的主线组织内容，分别记录本地容器化联调、镜像推送、CCE 部署、Redis 持久化、ConfigMap 配置解耦、HPA 弹性伸缩，以及 MPI 并行计算和附加实践的完成情况。各小节均按“操作步骤、验证结果、问题处理”的逻辑展开，避免只堆放命令和截图，而是说明每个云资源在系统链路中的作用。

- 云平台：华为云
- Region：华北-北京四
- CCE 集群名称：`cce-cloud-course`
- Kubernetes 版本：`v1.35.3-r0-35.0.8`
- Worker 节点数：3
- SWR 组织：`cloud-course-zjj`
- 默认命名空间：`default`

#report-table([表 2：云平台实验环境信息], table(
  columns: (3.2cm, 8.2cm),
  inset: 8pt,
  stroke: 0.5pt + black,
  align: center + horizon,
  table.header([环境项], [实验取值与说明]),
  [云平台], [华为云，主要使用 CCE、SWR、ELB 与云硬盘能力完成实验],
  [集群地域], [华北-北京四，统一作为容器应用和 MPI 作业的运行区域],
  [Kubernetes 版本], [`v1.35.3-r0-35.0.8`，满足课程实验对版本的基本要求],
  [节点规模], [3 个 Worker 节点，为前后端、Redis、监控与并行任务提供资源],
  [镜像仓库], [`cloud-course-zjj` 组织下的 SWR 私有仓库，用于保存自建镜像],
  [默认命名空间], [`default`，课程实验相关业务资源主要部署在该命名空间中],
))

== 1.2 CCE 集群与节点信息

实验所用的 CCE Standard 集群部署在华北-北京四区域，集群版本保持在 `v1.35` 主线，补丁版本为 `v1.35.3-r0`，高于任务书要求的 `1.27`。从控制台可以看到，集群处于正常运行状态，时区与本地实验环境保持一致，便于后续日志分析和时间对齐。环境信息是后续验收的基础：服务访问异常、Pod 重建、HPA 伸缩和 MPI 作业启动时间都需要放在同一集群上下文中分析。

#ref-shot("screenshots/reference_media/image3.png", [CCE 集群基础信息], width: 68%)

通过 `kubectl get nodes -o wide` 检查节点详情，可以确认当前共有 3 个 Worker 节点，三台节点均已进入 `Ready` 状态，操作系统为 Ubuntu 22.04，容器运行时为 `containerd`。`Ready` 状态表明节点已经完成 kubelet 注册、网络插件初始化和基本健康检查；版本列和节点信息则用于确认后续 YAML、HPA、MPI Operator 等组件运行在一致的 Kubernetes 环境中。

#ref-shot("screenshots/reference_media/image4.png", [CCE Worker 节点运行状态], width: 100%)

= 二、第一部分：云计算平台搭建

== 2.1 任务 1：应用容器化

=== 2.1.1 操作步骤摘要

本任务的重点是将课程设计所需的前后端应用拆分成独立镜像，并借助 Redis 提供状态读写能力，再通过 Docker Compose 完成本地环境联调。整体流程可以概括为以下几个环节：

1. 在后端 `requirements.txt` 中保留 Flask 与 Redis 客户端依赖，并额外加入自选 Python 包，满足任务书对扩展依赖的要求。
2. 对后端 Dockerfile 采用两阶段构建方案。第一阶段只负责安装依赖，第二阶段仅复制运行所需文件，控制最终镜像体积。
3. 调整前端首页内容，将课程信息、姓名和学号展示在页面上，并让 Nginx 把 `/api/` 请求转发到 Flask 后端。
4. 编写 `docker-compose.yml`，一键拉起 `frontend`、`backend` 与 `redis` 三个服务。
5. 本地访问前端页面，同时调用 `/api/ping`、`/api/redis/set` 与 `/api/redis/get` 进行接口验证。
6. 将前后端镜像打标签后推送到华为云 SWR，为后续 CCE 部署做准备。

后端镜像保留任务书要求的多阶段构建结构：构建阶段将 Python 包安装到独立目录，运行阶段只复制业务代码和运行依赖，从而避免把构建缓存、编译中间文件等内容带入最终镜像。这样可以降低镜像体积，缩短上传到 SWR 和集群首次拉取镜像的时间。本实验在 `requirements.txt` 中额外加入 `pandas` 作为自选 Python 包，既满足验收要求，也验证了多阶段构建在增加第三方依赖后仍能正常运行。前端镜像则把静态页面与 Nginx 配置放在同一镜像中，页面负责展示验收信息，Nginx 负责把 `/api/` 请求转发到后端服务，从而形成前端展示层和后端 API 层的基本分工。

#report-table([表 3：应用容器化组件与作用], table(
  columns: (2.4cm, 2.6cm, 6.4cm),
  inset: 8pt,
  stroke: 0.5pt + black,
  align: center + horizon,
  table.header([组件], [技术选型], [本实验中的作用]),
  [Backend], [Flask], [提供 `/api/ping`、Redis 读写等接口，是业务逻辑的主要承载部分],
  [Frontend], [Nginx + 静态页], [展示课程信息并将 `/api/` 请求代理到后端],
  [Redis], [redis:7], [承担简单键值存储，用于验证服务访问与持久化能力],
  [本地联调], [Docker Compose], [把三个服务放在同一网络中，先在本地验证访问链路],
  [镜像仓库], [华为云 SWR], [保存前后端镜像，为后续 CCE 部署提供镜像来源],
))

=== 2.1.2 实验结果与截图

本地联调完成后，前端页面能够正常打开，页面中展示课程名称、姓名和学号，满足任务书对验收识别信息的要求。点击页面按钮后，请求被转发到 `/api/ping`，后端返回 `{"status":"ok"}`，说明浏览器、Nginx 和 Flask 之间的访问链路已经打通。本地阶段先完成该验证，可以把后续云端问题限定在镜像拉取、Kubernetes 资源或 ELB 暴露等环节，而不必反复怀疑应用自身逻辑。同时，Redis 读写接口也作为状态服务验证入口，用于确认后端不仅能返回静态健康检查结果，也能访问独立的数据服务。

#ref-shot("screenshots/reference_media/image5-1.png", [本地前端页面与后端接口访问结果], width: 84%)

从 Docker Compose 相关日志可以继续验证请求路径。前端日志出现了对 `/api/ping` 的转发记录，后端日志也记录到对应处理结果，状态码为 `200`。该日志与浏览器返回值相互印证，说明请求能够沿着“浏览器 -> Nginx -> Flask”这条路径完整流转。

#ref-shot("screenshots/reference_media/image6.png", [Docker Compose 本地联调日志], width: 100%)

当前端镜像推送完成后，SWR 控制台中已经可以看到 `frontend:v2` 镜像，仓库地址、Tag 和镜像大小均显示正常，说明镜像上传环节没有问题。

#ref-shot("screenshots/reference_media/image7.png", [Frontend 镜像推送到华为云 SWR], width: 100%)

后端镜像同样成功进入 SWR。至此，后续 CCE 部署所需的两份业务镜像都已经准备完毕。

#ref-shot("screenshots/reference_media/image8.png", [Backend 镜像推送到华为云 SWR], width: 100%)

=== 2.1.3 问题与解决方案

容器化阶段最容易出问题的点，通常集中在前后端通信地址和镜像标签管理上。因为容器内部的 `localhost` 只指向当前容器自身，所以 Nginx 不能把请求转发到 `localhost:5000`，而应使用 Compose 网络中的服务名访问 `backend:5000`。该问题的定位依据是前端页面无法得到后端响应，同时后端日志没有对应请求记录；修正代理地址后，前端访问记录和后端处理日志同时出现，说明问题确实来自容器网络中的服务寻址。

另一个风险点在于镜像推送。若本地镜像名、仓库地址和最终部署时引用的镜像地址不一致，就会导致后续 CCE 拉取失败。为避免这类问题，本实验在推送前对镜像重新打了完整标签，并按 SWR 提供的地址执行上传，最终保证本地、仓库与集群三者引用一致。

== 2.2 任务 2：CCE 集群搭建

=== 2.2.1 操作步骤摘要

本任务主要完成 Kubernetes 运行环境的创建与连通性验证，步骤如下：

1. 在华为云控制台创建 `cce-cloud-course` 集群，选择 Standard 模式并使用 `v1.35` 版本。
2. 使用默认网络方案完成初始集群部署，创建 2 个 Worker 节点。
3. 下载或导入 KubeConfig，在 CloudShell 或本地终端配置 `kubectl`。
4. 通过 `kubectl get nodes -o wide` 检查节点状态。
5. 为后续监控和并行任务预留资源，再额外补充 1 个 Worker 节点，最终形成 3 节点集群。

增加第 3 个 Worker 节点的原因是后续实验不仅运行前后端业务，还会部署监控组件、MPI Operator 和训练任务。节点数偏少时，CPU 与内存资源容易被监控和并行作业占满，Pod 调度也更容易进入 `Pending`。扩容后，可调度资源更充足，后续实验的稳定性更高。该处理也体现了云平台的弹性特征：当工作负载从 Web 应用扩展到监控和并行计算时，底层节点规模需要随之调整。

=== 2.2.2 实验结果与截图

从命令输出可以看到，当前集群的 3 个 Worker 节点全部为 `Ready`，版本一致，运行环境也保持统一。这意味着 `kubectl` 已经成功连通到目标集群，基础资源层不存在明显异常。

#ref-shot("screenshots/reference_media/image4.png", [CCE 集群 Worker 节点状态], width: 100%)

=== 2.2.3 问题与解决方案

集群最初只有 2 个 Worker 节点。在继续部署监控系统、MPI 作业和附加实验后，资源开始趋紧，部分 Pod 长时间停留在 `Pending`。问题本质上不是 YAML 写错，而是计算与内存资源不足。

处理方式是直接扩容 Worker 节点，把可调度资源池做大。新增节点加入后，Pod 可以重新被调度，后续实验也能稳定推进。

== 2.3 任务 3：应用部署

=== 2.3.1 操作步骤摘要

完成镜像准备后，需要把前后端和 Redis 一起发布到 CCE。主要配置内容包括：

1. 创建 Backend Deployment，副本数设置为 2，并配置 CPU、内存的 `requests` 与 `limits`。
2. 使用 ConfigMap 为后端注入 Redis 主机、端口等非敏感配置。
3. 使用 Secret 注入 Redis 密码，避免敏感信息写死在代码或镜像中。
4. 创建 Redis Deployment，副本数设置为 1，并限制内存上限，避免数据库实例占用过多节点资源。
5. 创建 Redis 的 ClusterIP Service，只在集群内部提供访问。
6. 创建 Backend 的 LoadBalancer Service，并添加华为云 ELB 所需注解，通过公网入口暴露 `/api/ping`。
7. 应用全部 YAML 后，检查 Pod、Service 和接口访问结果。

在设计上，Redis 不直接通过 Pod IP 被访问，而是由 `redis-svc` 负责服务发现。这样即便 Redis Pod 被重建，后端也无需修改连接地址。类似地，公网访问不直接落到某个 Pod，而是统一通过 LoadBalancer Service 进入集群。应用依赖稳定的 Service 名称和声明式配置，而不是短期可能变化的实例地址，这样更符合 Kubernetes 的部署模型，也便于后续排查。后端 Deployment 中还配置了 livenessProbe 与 readinessProbe：前者用于发现运行异常并触发重启，后者用于控制流量是否可以转发到该 Pod，从而降低未就绪实例参与服务的风险。

#report-table([表 4：CCE 应用部署资源对象说明], table(
  columns: (2.5cm, 2.8cm, 2.6cm, 3.5cm),
  inset: 8pt,
  stroke: 0.5pt + black,
  align: center + horizon,
  table.header([资源对象], [类型], [访问范围], [作用说明]),
  [backend], [Deployment], [集群内部], [维持多个后端副本并承载业务 API],
  [backend-svc], [LoadBalancer Service], [公网 + 集群内], [把外部访问转发到后端 Pod],
  [redis], [Deployment], [集群内部], [提供 Redis 服务实例],
  [redis-svc], [ClusterIP Service], [仅集群内部], [给后端提供稳定的 Redis 访问入口],
  [backend-config], [ConfigMap], [配置注入], [保存 Redis 地址、端口、运行环境等非敏感参数],
  [redis-secret], [Secret], [配置注入], [保存 Redis 密码等敏感字段],
))

=== 2.3.2 实验结果与截图

当前应用部署结果表明，集群内已经出现两个 Backend Pod 与一个 Redis Pod，三者都处于 `Running`，且容器就绪情况正常。Backend 的多副本部署已经生效，Redis 单副本服务也被稳定拉起，符合任务书对 Deployment 副本数的要求。

#ref-shot("screenshots/reference_media/image9.png", [CCE 中应用 Pod 运行状态], width: 100%)

进一步用 ELB 提供的公网入口访问 `/api/ping`，接口能够返回 `{"status":"ok"}`。这表明 LoadBalancer Service、华为云 ELB 与后端程序的协同链路正常，外部请求能够到达集群内部应用。

#ref-shot("screenshots/reference_media/image10.png", [Backend 接口公网访问结果], width: 100%)

=== 2.3.3 问题与解决方案

云端部署阶段较常见的问题是 `ImagePullBackOff`。其根因通常不是 Pod 本身，而是镜像地址、Tag 或私有仓库访问凭据不正确。解决时需要同时核对 SWR 控制台中的镜像名称、Deployment 中填写的完整镜像地址，以及目标命名空间内是否存在可用的镜像拉取 Secret。只有这三者一致，Kubernetes 才能把声明式配置真正转化为运行中的 Pod。

另外，Redis 连接配置不能使用临时 Pod IP。因为 Pod 一旦被重建，IP 就会变化。将 `REDIS_HOST` 固定为 Service 名称，再交给 Kubernetes DNS 进行解析，是更稳妥的做法。

== 2.4 任务 4：Redis 持久化存储

=== 2.4.1 操作步骤摘要

为了避免 Redis Pod 删除后数据丢失，需要为它挂载独立的持久化卷。实验步骤如下：

1. 创建名为 `redis-data-pvc` 的 PVC，申请 `10Gi` 容量。
2. 在 Redis Deployment 中把该 PVC 挂载到 `/data` 目录。
3. 向 Redis 写入测试数据 `testkey=hello` 并立即查询确认。
4. 删除当前 Redis Pod，触发 Deployment 自动重建。
5. 在新 Pod 中再次执行查询，检查数据是否仍然存在。

该实验的验证逻辑是：若数据只存在容器文件系统中，Pod 重建后就会消失；若数据写入 PVC 对应的后端存储，新的 Pod 重新挂载该卷后仍应能读到原值。因此，验收不能只停留在 PVC 是否 `Bound`，还需要完整执行“写入、删除、重建、回读”四个动作，证明 Redis 数据已经脱离单个 Pod 的生命周期。

=== 2.4.2 实验结果与截图

PVC 状态进入 `Bound` 后，说明存储资源已经成功分配并与声明绑定完成，可以被 Redis 正常挂载。

#ref-shot("screenshots/reference_media/image11.png", [Redis PVC 绑定状态], width: 100%)

随后在 Redis 中写入 `testkey=hello`，再立即执行 `GET` 查询，返回值为 `hello`，证明测试数据已经写入实例。

#ref-shot("screenshots/reference_media/image12.png", [Redis 测试数据写入结果], width: 100%)

删除旧 Pod 之后，Deployment 自动拉起新的 Redis Pod，Pod 名称发生变化，但服务恢复正常。

#ref-shot("screenshots/reference_media/image13.png", [Redis Pod 删除及自动重建结果], width: 100%)

更关键的是，在新 Pod 中再次查询 `testkey`，依然可以读到 `hello`。这说明数据没有跟随旧 Pod 一起消失，而是保存在持久化卷中。

#ref-shot("screenshots/reference_media/image14.png", [Redis Pod 重建后的数据查询结果], width: 100%)

=== 2.4.3 问题与解决方案

PVC 若长时间保持 `Pending`，通常意味着后端存储类、控制器状态或资源配额存在问题。实验中就遇到过这类情况：存储组件状态异常，加上节点资源紧张，导致声明迟迟无法完成绑定。排查时不能只看 Redis Pod 状态，还要同时检查 PVC 事件、StorageClass 名称和集群剩余资源，因为持久化链路横跨 Kubernetes 调度、云硬盘供应和容器挂载三个层面。

恢复存储侧组件并补充节点资源后，PVC 顺利进入 `Bound`。随后重新验证数据写入、Pod 删除与数据回读，确认持久化链路工作正常。

== 2.5 任务 5：ConfigMap Volume 挂载

=== 2.5.1 操作步骤摘要

本任务将 Nginx 配置从镜像中剥离出来，改由 ConfigMap 统一管理，再以 Volume 方式挂载到前端容器中。具体步骤如下：

1. 创建名为 `nginx-config` 的 ConfigMap，把完整 `default.conf` 放入其中。
2. 在 Frontend Deployment 中定义 ConfigMap Volume。
3. 将 Volume 挂载到 `/etc/nginx/conf.d/default.conf`。
4. 进入 Pod 查看配置内容，并使用 `nginx -t` 检查语法。
5. 临时修改上游后端端口，再重新应用 ConfigMap，观察 Pod 内文件是否同步更新。
6. 验证结束后，把端口改回生产实际使用的 `80`。

这里需要区分两类配置形式：简单键值对配置更适合走 `envFrom`，因为应用通常会直接从环境变量读取；而 Nginx 这类以整份文件为入口的服务，更适合通过 Volume 提供完整配置文件。Redis 主机名、端口、环境标识等字段拆成环境变量即可；Nginx 的路由、代理、静态资源路径和头部转发规则保留在同一份 `default.conf` 中，可读性和可检查性更好。

=== 2.5.2 实验结果与截图

首次挂载后，Pod 内的 `default.conf` 已经能正确显示 `upstream backend_upstream` 和 `server backend-svc:80` 配置，同时 `nginx -t` 返回语法检查通过，证明挂载文件可以被 Nginx 正常读取。

#ref-shot("screenshots/reference_media/image15.png", [ConfigMap Volume 初始挂载配置], width: 86%)

将 ConfigMap 中的端口临时调整为 `5001` 后，新的前端 Pod 启动完成，再次进入容器检查配置文件，发现该值已同步变化。这说明前端使用的配置确实来自 ConfigMap Volume，而不是写死在镜像中。

#ref-shot("screenshots/reference_media/image16.png", [ConfigMap 修改后 Pod 内配置更新结果], width: 72%)

=== 2.5.3 Volume 挂载与 envFrom 适用场景差异

`envFrom` 适合结构简单、字段较少的配置项，例如 Redis 地址、端口、环境标识等；应用读取时只需要取环境变量即可。ConfigMap Volume 则更适合 Nginx、Prometheus、应用模板等整份文件场景，因为它保留了原始配置文件的层次结构，运维时也更直观。

从本实验看，`default.conf` 明显属于后者。若强行拆成环境变量，不但配置可读性差，也不利于在容器内执行 `cat`、`nginx -t` 之类的排查操作。

=== 2.5.4 问题与解决方案

修改 ConfigMap 后，如果容器中配置未立即变化，往往并不代表 ConfigMap 更新失败，而是因为当前进程尚未重新加载最新文件。尤其是在使用 `subPath` 挂载单个配置文件的情况下，很多场景需要重建 Pod 才能让新文件真正生效。因此，本实验把“对象已更新”和“容器内配置已更新”分开验证，避免只根据 `kubectl apply` 成功就得出结论。

因此，实验中采用了“修改 ConfigMap -> 重新应用 -> 重建 Pod -> 重新验证配置”的方式，确保前端容器读取到的是更新后的版本。

== 2.6 任务 6：HPA 弹性伸缩

=== 2.6.1 操作步骤摘要

本任务通过 HorizontalPodAutoscaler 验证 Kubernetes 根据负载自动扩缩容的能力。操作步骤如下：

1. 确认 `metrics-server` 工作正常，并通过 `kubectl top nodes` 验证指标可采集。
2. 为 Backend Deployment 创建 HPA，设置最小副本为 1、最大副本为 4、CPU 目标利用率为 60%。
3. 使用压测工具持续请求 `/api/ping`，人为抬高后端负载。
4. 通过 `kubectl get pods -l app=backend -w` 和 `kubectl get hpa` 观察副本变化。
5. 停止压测，继续跟踪 HPA 的缩容过程，直到副本回落到初始值。

该实验验证的是完整的“指标采集 -> 阈值判断 -> 创建新副本 -> 负载回落 -> 缩容恢复”闭环。验收重点不仅是看到 Pod 数量从 1 增加到 4，还要确认系统确实依据 CPU 指标做出扩缩容决策，并且在压力消失后能回到更节省资源的状态。

#report-table([表 5：HPA 弹性伸缩参数配置], table(
  columns: (3cm, 3cm, 5.4cm),
  inset: 8pt,
  stroke: 0.5pt + black,
  align: center + horizon,
  table.header([参数项], [本实验配置], [说明]),
  [最小副本数], [1], [空闲时只保留一个后端 Pod，降低资源占用],
  [最大副本数], [4], [负载升高时最多扩容到 4 个副本],
  [目标 CPU 利用率], [60%], [当平均 CPU 使用率超过阈值时触发扩容判断],
  [指标来源], [`metrics-server`], [由集群指标服务向 HPA 提供 CPU 采集数据],
  [观察方式], [`kubectl get hpa` 与 `kubectl get pods -w`], [分别观察指标变化和 Pod 副本变化],
))

=== 2.6.2 实验结果与截图

在扩容前，`metrics-server` 和 HPA 本身都处于正常状态，节点指标可以被查询到，Backend 当前只运行 1 个 Pod，CPU 利用率尚未触发阈值。

#ref-shot("screenshots/reference_media/image17.png", [Metrics Server 与 HPA 初始状态], width: 100%)

压测开始后，HPA 逐步检测到后端 CPU 利用率上升，开始新建 Backend Pod。新 Pod 先后经历 `Pending`、`ContainerCreating` 和 `Running` 状态，说明扩容决策已经生效。

#ref-shot("screenshots/reference_media/image18.png", [Backend Pod 自动扩容过程], width: 100%)

当负载继续维持时，副本数最终增加到 4，达到本实验配置的上限。此时 4 个后端实例共同对外提供服务，符合 HPA 的预期行为。

#ref-shot("screenshots/reference_media/image19.png", [HPA 扩容至 4 个副本的运行状态], width: 100%)

停止压测后，扩容不会立刻撤回。经过一段观察期后，系统才开始逐步回收多余副本。

#ref-shot("screenshots/reference_media/image20.png", [Backend Pod 自动缩容过程], width: 78%)

最终副本数恢复到 1，说明缩容链路同样是正常的，HPA 没有停留在高水位状态。

#ref-shot("screenshots/reference_media/image21.png", [HPA 缩容至 1 个副本的运行状态], width: 100%)

=== 2.6.3 结果分析

从实验现象来看，HPA 扩缩容并非瞬时动作，而是依赖 `metrics-server` 周期性采集指标，再由 HPA Controller 按评估周期触发动作。因此，负载升高后不会马上扩容，负载消退后也不会马上缩回。该延迟来自指标采集周期、控制器评估间隔以及新 Pod 调度和启动所需时间。另一个关键前提是后端容器必须设置 CPU `requests`，否则 HPA 无法根据“当前使用量 / 请求量”计算利用率，目标 CPU 百分比也就失去计算基础。

缩容阶段还存在稳定窗口和冷却机制，其意义是避免副本数因为短时负载波动反复增减。空闲时将副本数恢复到 1，可以减少 CPU、内存和 ELB 后端实例占用；负载升高时再扩容到多个副本，则能提升吞吐能力。HPA 的价值在于把资源成本和服务能力按负载动态匹配，而不是长期按峰值规模保留资源。

=== 2.6.4 问题与解决方案

若 HPA 无法生效，常见原因一般有三类：第一，`metrics-server` 没有正常采集到指标；第二，Deployment 没有设置 CPU `requests`，导致利用率无法被正确计算；第三，压测强度不够，达不到目标阈值。

实验中重点检查了指标服务状态与资源请求配置，并配合持续压测观察变化，最终确认扩容与缩容均按预期发生。

= 三、第二部分：MPI 并行科学计算

== 3.1 B-0：MPI 环境部署

=== 3.1.1 操作步骤摘要

MPI 部分需要先在 CCE 中准备可运行的并行环境，然后再借助 `MPIJob` 启动作业。实验过程如下：

1. 将教师提供的 `mpi4py` 镜像重新标记，推送到个人 SWR。
2. 在集群中部署 MPI Operator。
3. 检查 Operator Deployment、Pod 与 `MPIJob` CRD 是否安装成功。
4. 修改 `mpijob.yaml`，将镜像地址替换成个人 SWR 仓库地址。
5. 设置 `slotsPerWorker=2`、`Worker replicas=2`，使用总计 4 个 MPI 进程运行示例程序。
6. 提交作业并查看 Launcher 与 Worker 的运行状态。
7. 读取 Launcher 日志，验证估算的 π 值与运行时间。

这样做的目的在于先打通并行运行时链路，再验证具体算法。若 Operator、CRD 或镜像访问存在问题，即使 Python 代码本身正确，MPIJob 也无法正常启动。将环境验证和算法验证拆开，可以把问题定位在“运行平台”或“并行程序”两个层面，避免排查范围过大。示例 π 估算作业承担的是连通性测试角色，后续梯形积分程序才用于完成课程设计中并行算法实现与性能分析的主体任务。

#report-table([表 6：MPIJob 运行参数配置], table(
  columns: (3cm, 2.8cm, 5.6cm),
  inset: 8pt,
  stroke: 0.5pt + black,
  align: center + horizon,
  table.header([对象], [配置值], [说明]),
  [镜像], [`mpi4py:latest`], [提供 MPI 运行时与 `mpi4py` 依赖，供 Launcher 和 Worker 共用],
  [Worker 副本数], [2], [每个 Worker 提供 MPI 作业的实际运行环境],
  [slotsPerWorker], [2], [每个 Worker 承载 2 个 MPI 进程，总计 4 个进程],
  [Launcher 副本数], [1], [负责执行 `mpirun` 并收集整体作业结果],
  [总进程数], [4], [由 `2 × 2` 得到，用于运行示例 π 估算程序],
))

=== 3.1.2 代码与配置说明

MPIJob 通过自定义资源统一描述 Launcher 和 Worker 两类角色。关键配置包括：

```yaml
apiVersion: kubeflow.org/v2beta1
kind: MPIJob
metadata:
  name: mpi-pi
spec:
  slotsPerWorker: 2
  mpiReplicaSpecs:
    Launcher:
      replicas: 1
    Worker:
      replicas: 2
```

这里 `slotsPerWorker=2` 表示每个 Worker 可以承载 2 个 MPI 进程，因此 2 个 Worker 总共会运行 4 个进程。Launcher 负责执行 `mpirun`，Worker 则负责实际计算。

并行估算 π 的程序使用蒙特卡洛方法。每个进程独立生成随机点，统计落在单位圆内的样本数量，最后通过 `Reduce` 把所有局部计数汇总到 `rank 0`，由它给出 π 的近似结果：

```python
from mpi4py import MPI
import random

comm = MPI.COMM_WORLD
rank = comm.Get_rank()
size = comm.Get_size()

N = 10_000_000
local_count = 0
for _ in range(N):
    x, y = random.random(), random.random()
    if x * x + y * y <= 1.0:
        local_count += 1

total_count = comm.reduce(local_count, op=MPI.SUM, root=0)
if rank == 0:
    pi = 4.0 * total_count / (N * size)
    print(f"Estimated PI: {pi:.6f}")
```

这段程序的作用是验证镜像、Operator、MPIJob 和进程间通信是否全部正常。π 估算示例本身较简单，但覆盖了作业提交、进程启动、局部计算和结果归约等关键环节，适合作为后续并行算法实验的环境检查。

=== 3.1.3 关键截图

`mpi4py` 镜像已经成功推送到 SWR，对应的仓库与 Tag 信息都能在控制台中看到，说明并行环境所需镜像已准备完成。

#ref-shot("screenshots/reference_media/image22.png", [mpi4py 镜像推送至华为云 SWR], width: 100%)

MPI Operator Deployment 处于就绪状态，`mpijobs.kubeflow.org` 相关 CRD 也已经出现在集群中，证明并行作业的控制面能力已经安装成功。

#ref-shot("screenshots/reference_media/image23.png", [MPI Operator 与 MPIJob CRD 部署状态], width: 100%)

MPIJob 本身的参数设置中，`kubeflow.org/v2beta1`、`slotsPerWorker=2`、`Worker=2` 和 `mpirun -n 4` 这些关键信息都已配置到位，与实验目标一致。

#ref-shot("screenshots/reference_media/image24.png", [MPIJob 核心参数配置], width: 100%)

提交作业后，Launcher Pod 完成任务并进入 `Completed`，两个 Worker Pod 维持运行，说明 Operator 能够正确创建并管理作业相关资源。

#ref-shot("screenshots/reference_media/image25.png", [MPIJob Launcher 与 Worker 运行状态], width: 100%)

查看 Launcher 日志，可以看到 4 个 MPI 进程共同参与了估算，计算出的 π 值与真实值接近，表明并行执行和结果归约都已成功完成。

#ref-shot("screenshots/reference_media/image26.png", [MPI 并行估算 π 的运行结果], width: 82%)

=== 3.1.4 问题与解决方案

MPI 环境最先要解决的是镜像可访问性问题。若直接引用教师提供的地址，往往会受限于网络或权限，因此更稳妥的处理方式是重新打标并推送到个人 SWR，然后统一从自己的仓库拉取。

另一个关键点是 `apiVersion` 必须与集群里实际安装的 CRD 版本一致。通过查看 `mpijobs.kubeflow.org` 的定义，最终选择 `kubeflow.org/v2beta1`，避免因为版本不匹配而导致作业无法被识别。

== 3.2 B-1：并行算法实现

=== 3.2.1 操作步骤摘要

在环境准备完成后，正式实现数值积分的串行版与 MPI 并行版。本实验采用梯形法对积分区间 `[0,1]` 上的函数 $f(x)=4/(1+x^2)$ 进行近似求解，其积分值对应 π。选择该问题的原因是计算逻辑清晰、结果可校验，并且可以自然映射到区间划分、局部积分和结果归约这三个并行步骤。主要步骤如下：

1. 编写梯形积分函数，先完成串行版本。
2. 由 `rank 0` 将原区间切分成多个子区间。
3. 通过 `Scatter` 把子任务分发给不同进程。
4. 各进程独立计算本地积分结果。
5. 使用 `Reduce` 和 `MPI.SUM` 汇总局部结果。
6. 在计时前后加入 `Barrier`，保证并行计时口径一致。
7. 比较串行与并行结果差值，验证实现正确性。
8. 在 CCE 中提交 MPIJob，并检查日志输出。

这种实现方式把“任务划分、任务下发、局部计算、结果归并”四个阶段分开处理，也便于后续性能分析。报告中单独说明通信原语，是因为 `Scatter`、`Barrier` 和 `Reduce` 直接决定并行程序的数据流向、同步边界和结果汇总方式；只给出最终结果而不说明通信过程，无法充分证明并行实现的正确性。

=== 3.2.2 核心代码说明

梯形法积分函数负责在给定区间内做近似求和。对于区间 `[a,b]` 和梯形数 `n`，步长为 `h=(b-a)/n`，端点函数值只计入一半，中间采样点完整累加。基本形式如下：

```python
def trapezoidal_integral(a, b, n):
    h = (b - a) / n
    total = 0.5 * (f(a) + f(b))
    for i in range(1, n):
        total += f(a + i * h)
    return total * h
```

MPI 版本中，`Scatter` 负责把区间任务发给各进程，`Reduce` 负责把所有进程的局部积分累加回 `rank 0`，`Barrier` 则用于同步各进程的计时边界。这样的设计使计算量按照进程数均分，同时把最终结果集中在根进程输出。核心通信流程如下：

```python
local_a, local_b, local_n = comm.scatter(tasks, root=0)

comm.Barrier()
parallel_start = MPI.Wtime()

local_result = trapezoidal_integral(local_a, local_b, local_n)

parallel_result = comm.reduce(local_result, op=MPI.SUM, root=0)

comm.Barrier()
parallel_time = MPI.Wtime() - parallel_start
```

需要强调的是，`Barrier` 不传输结果数据，它的作用只是让所有进程在同一同步点开始或结束，从而让计时更可比。

#report-table([表 7：MPI 通信原语及作用], table(
  columns: (2.6cm, 2.8cm, 6cm),
  inset: 8pt,
  stroke: 0.5pt + black,
  align: center + horizon,
  table.header([通信原语], [数据流向], [在本实验中的用途]),
  [Scatter], [`rank 0 -> 所有进程`], [把积分区间和梯形数量切分后分发给各个进程],
  [Barrier], [无实际数据传输], [同步计时边界，避免各进程起止时间不一致],
  [Reduce], [`所有进程 -> rank 0`], [把局部积分结果汇总为完整并行积分结果],
))

=== 3.2.3 关键截图

代码中已经对 `Scatter`、`Barrier` 和 `Reduce` 都做了注释，明确标出数据流向和作用范围，满足任务书对通信原语说明的要求。

#ref-shot("screenshots/reference_media/image27.png", [MPI 通信原语及数据流向注释], width: 78%)

数值积分作业提交后，Launcher 能够顺利执行完成，Worker 也维持正常运行，说明并行程序已经被 MPI Operator 成功调度起来。

#ref-shot("screenshots/reference_media/image28.png", [数值积分 MPIJob 运行状态], width: 100%)

对比串行和 4 进程并行结果，可以看到两者得到的积分值完全一致，误差量级极小，程序也输出了 `Results consistent: True`。这表明区间划分与结果归并过程没有出现重复或遗漏。

#ref-shot("screenshots/reference_media/image29.png", [串行与 MPI 并行积分结果对比], width: 100%)

=== 3.2.4 MPI 通信模式示意图

本实验把 `[0,1]` 区间均匀划分为 4 段，分别交给 `rank 0` 到 `rank 3` 处理。`rank 0` 先把任务分发出去，各进程完成局部计算后，再将结果通过 `Reduce` 汇总回根进程。图中蓝色箭头表示任务分发，绿色部分表示各进程本地计算，橙色箭头表示局部结果回传并求和。整个流程与常见的“主进程分发、工作进程计算、主进程汇总”模式一致。

#ref-shot("screenshots/reference_media/image30.png", [MPI 通信模式示意图], width: 62%)

=== 3.2.5 问题与解决方案

并行实现最容易出现的错误，不是代码跑不起来，而是区间切分不完整或切分重复，导致总结果偏大或偏小。为此，实验采用由 `rank 0` 统一切分区间的方式，再用 `Scatter` 进行下发，避免每个进程自行推导时产生不一致。

另一个需要注意的点是计时边界。如果不同进程的开始与结束时刻不对齐，得到的并行耗时就没有可比性。因此本实验在关键阶段前后加了 `Barrier`，保证时间统计口径一致。

== 3.3 B-2：性能测试与 Amdahl 分析

=== 3.3.1 操作步骤摘要

完成并行正确性验证后，接下来要比较不同进程数下的运行效率。实验采用固定问题规模、重复多次取均值的方式，步骤如下：

1. 将总梯形数固定为 `10,000,000`，保持问题规模不变。
2. 分别使用 1、2、4 个进程运行程序。
3. 每种进程数重复执行 3 次，记录原始时间。
4. 将结果写入 `b2_results.csv`，便于后续统计。
5. 计算平均运行时间与实测加速比。
6. 根据 4 进程实测结果反推可并行比例 `f`。
7. 绘制“实测加速比 vs Amdahl 理论加速比”折线图。

该设计可以减少偶发抖动对结论的影响，也便于把理论模型与实测数据放在同一坐标系下比较。性能测试若只描述“运行更快”，缺少可复核性；固定问题规模、列出重复次数、统计平均值并绘制对比曲线后，结论才有明确的数据依据。

=== 3.3.2 核心代码说明

性能统计脚本的核心逻辑是：对每个进程数重复执行命令，提取 `time_seconds`，再计算平均时间与加速比。这里使用 1 进程结果作为基线，避免把串行 Python 程序与 MPI 启动开销混在一起比较；1、2、4 进程均通过同一 MPI 程序路径运行，因而统计口径更一致。

```python
measured_speedup = average_time[1] / average_time[p]
f = (1 - 1 / speedup_4) / (1 - 1 / 4)
amdahl_speedup = 1 / ((1 - f) + f / p)
```

其中，`measured_speedup` 表示实测加速比，`f` 表示程序中可并行部分的比例，`amdahl_speedup` 则是 Amdahl 定律给出的理论上限。通过将两者并列展示，可以判断程序距离理论最优还有多大差距。需要注意的是，这里的 `f` 不是直接从源代码中数出来的比例，而是根据实测 4 进程加速比反推得到的经验估计，已经包含通信、同步和运行时管理开销的影响。

=== 3.3.3 关键截图

性能测试固定总梯形数为一千万，进程数取 1、2、4，每个配置重复 3 次，以保持实验条件的一致性。

#ref-shot("screenshots/reference_media/image32.png", [MPI 性能测试参数设置], width: 96%)

原始测试结果被写入 CSV 文件，同一进程数下三次运行的耗时相近，说明数据整体比较稳定，可用于后续统计分析。

#ref-shot("screenshots/reference_media/image33.png", [不同进程数的原始运行时间], width: 56%)

根据计算结果，可并行比例约为 `0.763773`，即约 `76.38%` 的计算部分可以并行化。对应的平均运行时间、实测加速比与理论值如下表所示。

#report-table([表 8：MPI 性能测试与 Amdahl 分析结果], table(
  columns: (2cm, 3.3cm, 3cm, 3.4cm),
  inset: 8pt,
  stroke: 0.5pt + black,
  align: center + horizon,
  table.header([进程数 p], [平均运行时间 T(p) / s], [实测加速比 S], [Amdahl 理论值]),
  [1], [1.124976], [1.000000], [1.000000],
  [2], [0.573032], [1.963199], [1.617826],
  [4], [0.480556], [2.340988], [2.340988],
))

#v(0.3cm)
#ref-shot("screenshots/reference_media/image34.png", [MPI 性能统计与 Amdahl 计算结果], width: 74%)

把实测曲线与理论曲线同时绘制后，可以更直观看到随着进程数增加，性能虽然持续改善，但并没有达到理想线性加速。

#ref-shot("screenshots/reference_media/image35.png", [“实测加速比 vs Amdahl 理论加速比”双折线图], width: 100%)

=== 3.3.4 Amdahl 分析

Amdahl 定律写成公式为：

$S(p) = 1 / ((1 - f) + f / p)$

根据 4 进程实测加速比反推，可得到：

$f = (1 - 1 / S(4)) / (1 - 1 / 4) ≈ 0.763773$

这意味着程序中约 `23.62%` 的时间不能随进程数增加而线性缩短，或者会被通信、同步与进程管理开销抵消。因此，进程数提升虽然能继续带来收益，但边际收益会逐步下降。并行化不仅包含计算切分，还包含任务分发、结果汇总和进程协同；当进程数增加时，这些额外开销在总时间中的占比会逐渐上升。

从结果看，2 进程时加速比已经接近理想 2 倍；4 进程时继续提升到约 2.34，但与理想 4 倍仍有明显距离。根本原因不是算法错误，而是并行程序天然存在串行边界和通信成本。对于本实验的积分任务，局部计算部分能够较好并行，但任务划分、进程启动、同步等待和结果归并无法完全随进程数增加而缩短，因此进程数增加后收益逐渐变缓。

=== 3.3.5 问题与解决方案

做性能实验时，最需要避免的是不同进程数下问题规模不一致，否则结果没有比较意义。因此，本实验固定了积分规模和重复次数，只改变进程数量。

此外，若只执行一次测试，结果可能受缓存状态、系统调度和瞬时负载影响。通过 3 次重复运行取均值，可以降低偶发波动对结论的影响。

== 3.4 B-3：非阻塞通信优化

=== 3.4.1 操作步骤摘要

在阻塞版基础上，本实验继续实现非阻塞通信版本，观察 `Isend/Irecv` 是否能够通过计算与通信重叠带来额外收益。步骤如下：

1. 保留与阻塞版一致的积分计算逻辑和任务划分方式。
2. 把 Worker 向 `rank 0` 发送局部结果的方式改为 `Isend`。
3. 让 `rank 0` 使用 `Irecv` 预先挂起多个接收请求。
4. 在等待数据期间，先完成 `rank 0` 自身的局部积分计算。
5. 使用 `MPI.Request.Waitall` 等待全部接收完成。
6. 多次重复运行阻塞版与非阻塞版，比较总耗时。

非阻塞优化的关键不是单纯把函数名换成 `Isend/Irecv`，而是让等待通信的时间尽量与本地计算重叠；如果程序中可重叠的计算量很小，非阻塞调用本身并不会自动带来加速。

=== 3.4.2 核心代码说明

非阻塞版本中，`rank 0` 会先创建多个接收缓冲区和请求对象，再在等待期间继续做自己的计算，最后统一等待所有请求完成：

```python
if rank == 0:
    receive_buffers = [array("d", [0.0]) for _ in range(1, size)]
    requests = []
    for source_rank, buffer in zip(range(1, size), receive_buffers):
        request = comm.Irecv(buffer, source=source_rank, tag=100)
        requests.append(request)

    local_result = integrate_range(start_index, end_index, step)
    MPI.Request.Waitall(requests)
else:
    send_buffer = array("d", [local_total])
    request = comm.Isend(send_buffer, dest=0, tag=100)
    request.Wait()
```

这种写法的目标是让 `rank 0` 在等待其他进程结果时，不是空转阻塞，而是优先完成自己负责的局部积分计算。

=== 3.4.3 关键截图

代码实现中已经清楚标出 `Irecv`、`Isend` 与 `Waitall` 的作用关系，表明通信请求先被挂起，再在合适时机统一等待结束。

#ref-shot("screenshots/reference_media/image36.png", [非阻塞 Isend/Irecv 通信与计算重叠实现], width: 76%)

实际运行结果显示，非阻塞版本同样能得到正确积分值，说明优化没有破坏算法正确性。

#ref-shot("screenshots/reference_media/image37.png", [非阻塞 MPI 积分结果及正确性验证], width: 100%)

不过，从三次对比结果可以看出，非阻塞版在本实验中的耗时并没有明显优于阻塞版，甚至略有波动。

#ref-shot("screenshots/reference_media/image38.png", [四进程阻塞版与非阻塞版三次运行时间], width: 64%)

将结果进一步汇总后，可以更清楚地看到两类通信方式之间的性能差异。

#ref-shot("screenshots/reference_media/image39.png", [阻塞与非阻塞通信性能对比结果], width: 78%)

=== 3.4.4 结果分析

本实验中，非阻塞通信没有带来预期加速，结果反而略慢于阻塞版。这并不说明 `Isend/Irecv` 没有价值，而是说明当前场景下可重叠的计算量不足以覆盖额外的通信管理成本。优化效果需要结合问题规模、通信开销和本地计算量判断，不能只根据通信原语是否更复杂来判断。对于梯形积分而言，每个进程最终只需要回传一个局部积分值，通信数据量很小，因此阻塞 Reduce 本身并不是主要瓶颈。

原因主要有三点：一是积分任务本身通信量较小，阻塞通信尚未成为主要瓶颈；二是 `rank 0` 可用于重叠的本地计算量有限；三是非阻塞请求的创建、管理与等待本身也有额外开销。当网络延迟更高、单次通信量更大，且本地计算能够覆盖等待时间时，非阻塞通信更可能体现优势；在当前小规模数值积分场景下，改善有限是合理结果。

=== 3.4.5 问题与解决方案

非阻塞版本最需要注意的是缓冲区生命周期。如果发送或接收缓冲区在请求尚未完成时就被覆盖，结果就会出错。因此，实验中显式保留了缓冲区对象，并在 `Waitall` 或 `Wait` 之后再继续后续处理。

另外，性能结论不能只看一次运行结果。通过多次重复测试并统计平均值，才能确认非阻塞版本在当前问题规模下确实没有占优。

= 四、附加题

== 4.1 附加题 1：Prometheus 与 Grafana 监控

=== 4.1.1 操作步骤摘要

本实验使用 `kube-prometheus-stack` Helm Chart 在 CCE 中搭建监控系统，主要流程如下：

1. 创建 `monitoring` 命名空间。
2. 使用 Helm 安装 `kube-prometheus-stack`。
3. 检查 Prometheus、Grafana、Alertmanager、node-exporter 与 kube-state-metrics 的运行情况。
4. 登录 Grafana 并创建 Dashboard。
5. 添加节点 CPU 利用率折线图。
6. 添加 Pod 内存使用量 Top 10 柱状图。
7. 结合图表观察集群资源使用特征。

该实验的目标不是单纯把组件装上去，而是要验证监控数据链路已经闭合：节点和 Pod 指标能被采集、存储、查询并最终展示出来。只有当 Grafana 面板能够显示来自 Prometheus 的时间序列数据时，监控系统才真正具备辅助分析 HPA、资源瓶颈和 Pod 异常的价值。

=== 4.1.2 监控系统组成及原理

监控体系主要由以下组件构成：

- Prometheus：负责抓取、保存和查询时序指标。
- Grafana：把 Prometheus 中的指标渲染成图形面板。
- node-exporter：采集节点级 CPU、内存、磁盘和网络指标。
- kube-state-metrics：采集 Kubernetes 对象的状态信息。
- Alertmanager：负责告警聚合与通知。
- Prometheus Operator：统一管理监控组件的部署与配置。

Prometheus 采用 Pull 模式，也就是由 Prometheus Server 按配置周期主动抓取目标暴露出的指标端点。这样做便于统一控制采集频率，也方便判断目标是否仍处于在线状态。与一次性的 `kubectl top` 相比，Prometheus 保存的是连续时间序列，因此更适合观察负载变化趋势、资源占用峰值和异常持续时间。

#report-table([表 9：Prometheus 监控组件职责], table(
  columns: (3.2cm, 2.8cm, 5.4cm),
  inset: 8pt,
  stroke: 0.5pt + black,
  align: center + horizon,
  table.header([组件], [所在层次], [职责]),
  [Prometheus], [采集与存储层], [抓取时序指标并提供查询能力],
  [Grafana], [展示层], [读取 Prometheus 数据并生成可视化面板],
  [node-exporter], [节点层], [暴露节点 CPU、内存、磁盘和网络指标],
  [kube-state-metrics], [Kubernetes 对象层], [提供 Pod、Deployment、Node 等对象状态指标],
  [Alertmanager], [告警层], [负责对告警进行聚合和转发],
))

=== 4.1.3 关键截图

通过查看监控命名空间内的 Pod，可以确认 Prometheus、Grafana、Alertmanager、kube-state-metrics 和多个 node-exporter 全部处于正常状态，说明监控系统部署已完成。

#ref-shot("screenshots/reference_media/image40.png", [Prometheus 与 Grafana 部署成功], width: 100%)

Grafana Dashboard 中展示了节点 CPU 利用率曲线和 Pod 内存使用量柱状图，说明采集的数据已经成功进入可视化层，可用于后续分析。

#ref-shot("screenshots/reference_media/image41.png", [Grafana Dashboard 中 CPU 与 Pod 内存监控图表], width: 100%)

=== 4.1.4 监控指标说明

节点 CPU 利用率反映节点在一段时间内的繁忙程度，若长期过高，说明计算资源接近饱和；若长期偏低，则说明仍有空闲余量。Pod 内存工作集更接近应用真实占用且不易被立即回收的内存，若持续逼近限制值，就需要关注 OOM 风险。对于本课程设计而言，CPU 指标还可用于解释 HPA 何时触发扩容，内存指标则有助于判断 Prometheus、Grafana、Redis 和训练任务是否存在资源竞争。

除此之外，Pod 运行状态同样是基础但重要的指标。`Running`、`Pending`、`Failed` 和频繁重启所表达的含义完全不同，对故障排查和资源规划都很关键。

=== 4.1.5 结果分析

从图表来看，Prometheus 与 Grafana 自身会占用相对更高的内存，这符合它们的职责特征：一个需要持久保存和查询时序数据，一个需要负责可视化渲染。截图时节点 CPU 利用率整体不高，说明集群当时的计算负载处于可接受范围。

监控系统的价值在于为 HPA 参数调整、节点扩容判断与服务异常排查提供量化依据。`kubectl top` 或 `kubectl get pods` 更适合查看某一时刻的状态，而 Grafana 能展示一段时间内的变化趋势。例如，Pod 内存使用量是长期稳定偏高，还是只在某个操作阶段突然上升，只有结合时间序列图表才能更准确判断。

=== 4.1.6 问题与解决方案

监控组件本身会持续占用 CPU、内存和存储资源。如果集群容量偏小，Prometheus、Grafana 和 Alertmanager 容易与业务 Pod 竞争资源。实验中通过增加 Worker 节点并适当调整资源请求，才让所有监控组件稳定运行起来。

== 4.2 附加题 2：GitHub Actions CI/CD 流水线

=== 4.2.1 操作步骤摘要

这一部分为 Backend 服务建立端到端 CI/CD 流水线，让代码提交之后自动完成镜像构建、推送和集群部署。主要过程如下：

1. 在 GitHub 仓库中编写 Actions 工作流文件。
2. 监听指定分支的 `push` 事件。
3. 用当前 Commit SHA 生成镜像 Tag。
4. 登录华为云 SWR，构建并推送 Backend 镜像。
5. 安装并配置 `kubectl`，连接 CCE 集群。
6. 更新 Backend Deployment 的镜像地址。
7. 等待 Rollout 完成，并检查部署结果。

整个流程的关键点是“同一个代码版本要能追溯到同一个镜像版本，再进一步映射到集群中的实际部署版本”。因此，流水线不仅要显示各阶段 Passed，还要能从 Commit SHA 追溯到 SWR 镜像 Tag，并进一步在 Deployment 和 Pod 中核对运行镜像，形成完整证据链。

#report-table([表 10：GitHub Actions 流水线阶段说明], table(
  columns: (2.4cm, 7.8cm),
  inset: 8pt,
  stroke: 0.5pt + black,
  align: center + horizon,
  table.header([流水线阶段], [本实验中的实际动作]),
  [源码检出], [从 GitHub 仓库拉取最新代码，作为后续构建输入],
  [镜像打标], [使用 Commit SHA 生成唯一镜像标签，保证版本可追踪],
  [镜像构建与推送], [构建 Backend 镜像并上传到华为云 SWR 私有仓库],
  [集群连接], [配置 `kubectl` 使用保存于 Secrets 中的 KubeConfig 连接 CCE],
  [部署更新], [通过 `kubectl set image` 更新 Deployment 镜像],
  [发布确认], [等待 Rollout 完成并核对 Pod 实际镜像版本],
))

=== 4.2.2 流水线说明

本次成功执行的 Commit SHA 为 `d978689`，因此流水线生成的镜像地址为：

`swr.cn-north-4.myhuaweicloud.com/cloud-course-zjj/backend:d978689`

部署阶段通过 `kubectl set image` 更新 Deployment，再用 `kubectl rollout status` 确认新版本完成滚动发布。这种做法能确保最终上线的是与提交代码对应的镜像，而不是某个难以追踪的临时版本。滚动发布过程中，Kubernetes 会逐步替换旧 Pod；若新版本启动失败，Rollout 状态也会暴露异常，便于及时回退或排查。

=== 4.2.3 关键截图

GitHub Actions 中的构建、推送和部署步骤均已成功执行，说明从代码仓库到云端集群的自动化链路已经打通。

#ref-shot("screenshots/reference_media/image42.png", [GitHub Actions CI/CD 流水线运行结果], width: 100%)

部署结束后，Deployment 与实际运行中的 Pod 都已经切换到新的镜像 Tag，证明自动化流程不只是推送了镜像，也确实完成了集群内的版本更新。

#ref-shot("screenshots/reference_media/image43.png", [Deployment 与 Pod 镜像更新结果], width: 100%)

=== 4.2.4 CI、CD 与 GitOps 概念说明

CI 更关注“提交后自动构建、检查和产出可部署制品”；CD 更关注“把通过验证的版本持续交付或持续部署到目标环境”。本实验中，镜像自动构建与推送属于 CI，Deployment 自动更新并完成滚动发布属于 CD。前半段解决制品生成和版本标识问题，后半段解决制品进入集群并完成发布的问题。通过流水线固化这些步骤，可以减少手工构建、手工推送和手工更新镜像时出现的版本不一致。

GitOps 的核心思想是把 Git 仓库中的代码与声明式配置视为系统期望状态，再通过自动化机制让运行环境持续对齐这一状态。使用 Commit SHA 作为镜像 Tag，本质上就是在强化这种可追踪性。

=== 4.2.5 问题与解决方案

流水线同时要访问 SWR 和 CCE，因此鉴权配置必须准确。实验中把仓库密码、KubeConfig 等敏感信息全部放入 GitHub Secrets，避免泄露在工作流文件中。

此外，只看 `kubectl set image` 执行成功还不够，还需要继续验证 Rollout 状态以及 Pod 实际使用的镜像版本。只有两者一致，才能说明自动部署真正生效。

== 4.3 附加题 3：PyTorch DDP 分布式 AI 训练

=== 4.3.1 实验目的与方案

这一部分尝试在 CCE 中完成基于 PyTorch DistributedDataParallel 的分布式训练，并与单 Pod 训练做对照。实验选择 MNIST 数据集与 CNN 分类模型，重点观察训练时长和准确率变化，而不是追求极致性能。

#report-table([表 11：PyTorch DDP 实验配置], table(
  columns: (4cm, 7.6cm),
  inset: 8pt,
  stroke: 0.5pt + black,
  align: center + horizon,
  table.header([项目], [配置]),
  [深度学习框架], [PyTorch],
  [分布式方式], [DistributedDataParallel],
  [通信后端], [Gloo],
  [数据集], [MNIST],
  [模型], [CNN 分类模型],
  [单机 Worker 数], [1],
  [DDP Worker 数], [2],
  [训练轮数], [5],
  [单机 Batch Size], [128],
  [DDP 每进程 Batch Size], [64],
  [DDP 全局 Batch Size], [128],
  [容器平台], [华为云 CCE],
  [镜像], [`mnist-ddp:v2`],
))

=== 4.3.2 操作步骤摘要

实验过程包括：

1. 编写 MNIST 数据读取、模型定义、训练与测试代码。
2. 在程序中同时支持单机模式和 DDP 模式。
3. 构建训练镜像并推送到 SWR。
4. 通过 Kubernetes Job 执行单 Pod 训练。
5. 通过 Indexed Job 启动 2 个 Worker Pod 执行 DDP 训练。
6. 分别记录两种模式下的训练时间和准确率。
7. 对比性能差异，并分析 AllReduce、数据并行与模型并行的含义。

为了让对比尽量公平，本实验把单机模式和 DDP 模式的全局批大小保持在一致水平。单机使用 `batch_size=128`，DDP 则让两个进程各自处理 `64`，这样合计仍为 `128`。这么做的目的不是追求最优成绩，而是尽量减少“因为训练参数不一致而导致结果不可比”的干扰。

=== 4.3.3 核心代码说明

DDP 初始化阶段，需要根据环境变量确定 `rank` 与 `world_size`，再创建进程组：

```python
dist.init_process_group(
    backend="gloo",
    rank=rank,
    world_size=world_size,
)
```

在 DDP 模式下，每个进程都持有一份完整模型，并通过 `DistributedSampler` 为不同进程分配不同的数据切片：

```python
sampler = DistributedSampler(
    train_dataset,
    num_replicas=world_size,
    rank=rank,
    shuffle=True,
)

model = CNN()
model = DistributedDataParallel(model)
```

这样一来，各个 Worker 可以并行处理不同的样本批次，而梯度同步则交给 DDP 在反向传播阶段自动完成。`DistributedSampler` 的作用是避免多个 Worker 反复处理完全相同的数据切片，否则虽然进程数增加了，实际有效样本吞吐并不会对应提升。

=== 4.3.4 关键截图

单 Pod 模式下，训练作业已完成，5 轮训练总耗时约为 `78.7915 s`，测试准确率约为 `98.97%`，说明单机基线结果正常。

#ref-shot("screenshots/reference_media/image44.png", [单 Pod MNIST 训练结果], width: 100%)

DDP 模式中，两个 Worker Pod 都顺利结束训练任务，表明分布式作业在 Kubernetes 层面运行成功。

#ref-shot("screenshots/reference_media/image45.png", [DDP 双 Worker Pod 运行状态], width: 100%)

从训练日志可以看到，`rank 0` 成功完成 DDP 训练并输出了整体耗时和准确率，说明同步训练链路本身可用。

#ref-shot("screenshots/reference_media/image45.png", [DDP 双 Pod 训练结果], width: 100%)

把单机与 DDP 两组结果放在一起对比，可以更清楚地观察时间下降幅度和准确率差异。

#ref-shot("screenshots/reference_media/image46.png", [单机与 DDP 训练结果对比], width: 90%)

=== 4.3.5 单机与 DDP 性能对比

#report-table([表 12：单机训练与 DDP 训练结果对比], table(
  columns: (2.2cm, 2cm, 2cm, 2.4cm, 2.3cm, 2.3cm),
  inset: 8pt,
  stroke: 0.5pt + black,
  align: center + horizon,
  table.header([训练方式], [Worker Pod 数], [world_size], [全局 batch size], [训练时间 / s], [测试准确率]),
  [单机训练], [1], [1], [128], [78.7915], [98.97%],
  [DDP 训练], [2], [2], [128], [71.9795], [98.75%],
))

以单机训练作为基线，可以算出 DDP 的加速比约为：

$S = 78.7915 / 71.9795 ≈ 1.095$

若按照 2 个 Worker 计算，并行效率约为：

$E = S / 2 × 100% ≈ 54.75%$

虽然训练时间缩短了约 `6.8120 s`，相对下降约 `8.65%`，但离理想的 2 倍加速还有明显距离。

#report-table([表 13：DDP 性能指标汇总], table(
  columns: (3cm, 3.2cm, 4.8cm),
  inset: 8pt,
  stroke: 0.5pt + black,
  align: center + horizon,
  table.header([指标], [结果], [解释]),
  [加速比], [1.095], [DDP 相比单机有提升，但提升幅度有限],
  [并行效率], [54.75%], [2 个 Worker 没有达到理想的线性扩展效率],
  [时间下降], [6.8120 s], [说明并行训练确实缩短了总训练时间],
  [准确率差值], [0.22 个百分点], [两种模式结果接近，没有出现明显精度恶化],
))

=== 4.3.6 AllReduce 梯度同步机制

在 DDP 数据并行中，每个 Worker 都维护一份相同的模型副本，但处理不同的训练样本。每轮迭代的大致流程是：各 Worker 先前向计算和反向传播，得到本地梯度；随后通过 AllReduce 对梯度做求和或求平均；最后每个 Worker 用相同的同步后梯度更新参数。

以 2 个 Worker 为例，如果两个进程分别得到梯度 `g1` 与 `g2`，同步后的平均梯度可写成：

$g = (g_1 + g_2) / 2$

AllReduce 和普通 Reduce 的区别在于，Reduce 只把结果汇总到根进程，而 AllReduce 会在汇总后再把结果分发回所有进程。DDP 需要每个 Worker 都拿到同一份梯度，因此必须使用 AllReduce。

=== 4.3.7 数据并行与模型并行的区别

#report-table([表 14：数据并行与模型并行对比], table(
  columns: (2.6cm, 4.2cm, 4.2cm),
  inset: 8pt,
  stroke: 0.5pt + black,
  align: center + horizon,
  table.header([对比项], [数据并行], [模型并行]),
  [模型保存方式], [每个 Worker 保存完整模型], [模型被拆分到不同设备],
  [数据处理方式], [每个 Worker 处理不同数据切片], [同一批数据依次经过不同模块],
  [主要同步内容], [梯度], [中间特征和梯度],
  [适用场景], [模型单卡可容纳，但数据量较大], [模型单卡放不下],
  [本实验是否使用], [是], [否],
))

本实验属于典型的数据并行：两个 Worker 都持有完整的 CNN 模型，但各自读取不同样本批次。模型并行则更适合超大模型，需要把不同层或不同参数块放到不同设备上执行。

=== 4.3.8 性能结果分析

DDP 训练从 `78.7915 s` 缩短到 `71.9795 s`，说明并行化确实带来了一定收益，但收益并不大。该结果应与实验条件一起解读：数据集规模较小、模型较轻、训练轮数有限，并且使用 CPU + Gloo 后端。这些条件都会放大固定开销在总时间中的占比。原因主要有以下几点：

1. MNIST 与小型 CNN 的单步计算量有限，通信与同步开销占比相对更高。
2. DDP 在每轮反向传播后都要做 AllReduce，同步等待无法被完全消除。
3. 两个 Worker Pod 被调度到同一物理节点，共享 CPU、内存和网络资源，存在竞争。
4. 容器启动、Pod 网络和进程初始化都属于固定开销，对几十秒级训练任务影响较明显。
5. 本实验使用的是基于 CPU 的 Gloo，而不是更适合 GPU 场景的 NCCL。

因此，实验结果更适合被理解为“验证 DDP 训练链路成立，并观察其在小规模任务下的实际收益”，而不是作为高性能训练方案的最终结论。`1.095` 的加速比说明分布式训练确实缩短了总耗时，但提升幅度有限；结合小模型、CPU 后端和双 Pod 同节点等条件来看，该结果能够反映分布式训练中初始化、同步和资源竞争等固定开销的影响。

=== 4.3.9 批判性思考与改进方案

分布式训练不是只要增加 Worker 就一定等比例加速。它是否划算，本质上取决于“计算量能否覆盖通信量”。若模型更大、训练轮数更多，AllReduce 的固定开销在总时长中的占比会变低，DDP 更容易体现价值。

后续可以从以下方向继续改进：

1. 换用更大规模的数据集和模型，如 CIFAR-10 + ResNet。
2. 使用节点反亲和性，让两个 Worker 分散到不同物理节点。
3. 增加训练轮数，降低初始化与启动开销占比。
4. 使用 GPU 节点并切换到 NCCL 后端。
5. 引入混合精度训练，提高吞吐。
6. 多次重复实验并统计平均值与标准差。
7. 调整 Batch Size 或梯度同步频率，改善计算通信比。

=== 4.3.10 问题与解决方案

训练任务一开始遇到过 Pod 长时间 `Pending` 的情况，根因是资源请求偏高而节点剩余资源不足。通过下调 `requests`，Pod 才能被顺利调度。

镜像推送过程中还出现过拉取失败和 `manifest` 兼容问题。最终通过重新登录 SWR、重新构建镜像，并关闭 BuildKit 产生的 provenance 与 SBOM 元数据，才让镜像可以被 CCE 正常拉取。

```bash
docker buildx build \
  --platform linux/amd64 \
  --provenance=false \
  --sbom=false \
  -t swr.cn-north-4.myhuaweicloud.com/cloud-course-zjj/mnist-ddp:v2 \
  --push .
```

=== 4.3.11 本题小结

这一附加实验说明，PyTorch DDP 可以在 CCE 中运行，分布式链路、梯度同步和训练任务调度均已得到验证。但在小模型与 CPU 场景下，收益远低于理想线性加速。DDP 的实际价值依赖于更大的模型规模、更高的计算密度、更长的训练时间以及更合适的硬件条件。因此，本实验的主要意义在于验证分布式训练链路和分析性能边界，而不是证明 DDP 在所有任务上都能接近线性加速。

= 五、总结与收获

通过这次课程设计，我对云计算技术的理解从概念学习延伸到了完整工程实践。第一部分中，从 Flask、Nginx 与 Redis 的本地联调开始，到镜像构建、SWR 推送、CCE 部署、持久化存储、配置解耦和 HPA 弹性伸缩，整个过程覆盖了容器化应用落地的主要环节。实验完成后再回看这些内容，会发现它们不是彼此孤立的知识点：镜像标签会影响 Deployment 拉取，Service 设计会影响后端访问 Redis，资源请求会影响 HPA 是否能计算利用率，PVC 挂载方式会决定 Pod 重建后的数据是否保留。只有把这些环节串起来，才能形成一套可运行、可验证、可排查的云端应用部署流程。

实验过程中遇到的问题也让我更清楚地理解了 Kubernetes 排障的顺序。最开始在本地联调时，前端反向代理如果写成 `localhost:5000`，请求只会指向前端容器自身，后端自然收不到请求。这个问题通过查看 Nginx 日志和后端日志定位出来，最后改用 Compose 网络中的服务名完成转发。部署到 CCE 后，镜像拉取又依赖 SWR 地址、镜像 Tag 和拉取凭据三者一致；只要其中一项不匹配，就可能出现 `ImagePullBackOff`。这些问题表面上看是不同错误，实际上都指向同一个原则：云端部署中不能只看代码是否正确，还要同时检查镜像、网络、配置和运行环境是否对应。

Redis 持久化、ConfigMap 挂载和 HPA 实验让我意识到，云平台能力的验证不能只停留在“资源创建成功”。PVC 进入 `Bound` 只能说明存储资源已经分配，真正的持久化还需要经过写入数据、删除 Pod、等待重建、再次读取这条完整链路。ConfigMap Volume 也是类似，配置对象更新后，还要进入容器检查实际挂载文件，必要时重建 Pod，才能确认 Nginx 使用的是最新配置。HPA 的验证更不能只看 YAML 是否创建成功，而要结合 `metrics-server`、CPU `requests`、压测过程和 Pod 数量变化一起判断。通过这些实验，我逐渐形成了“先确认资源状态，再验证运行结果，最后解释现象原因”的排查习惯。

第二部分的 MPI 实验让我更直观地理解了并行计算中的任务划分、通信原语和性能边界。数值积分程序表面上只是把区间分成多段并行计算，但真正需要关注的是任务是否被完整分发、各进程结果是否正确归并，以及计时边界是否公平。Amdahl 分析中约 `76.38%` 的可并行比例解释了 4 进程下加速比停留在约 `2.34` 的原因；非阻塞通信实验也说明，只有在通信成本较高且本地计算量足以覆盖等待时间时，`Isend/Irecv` 才更可能带来收益。并行程序并不是进程越多越快，真正限制速度的往往是串行部分、同步等待以及通信管理开销。

整体来看，本课程设计最大的收获不是记住某几条命令，而是学会把现象放回系统链路中分析。一个接口访问失败，可能来自前端代理、Service 选择器、Pod 状态、镜像版本或配置注入；一个 Pod 无法启动，可能来自资源不足、镜像权限、环境变量或存储挂载；一个并行程序加速不明显，也可能不是算法错误，而是通信和同步开销占比过高。后续再面对类似工程问题时，我会更倾向于先收集证据，再缩小范围，最后用新的验证结果确认修复是否真正生效。

= 六、附录

#set par(first-line-indent: 0em)

附录部分保留参考报告中的章节组织方式，集中展示关键配置和核心代码片段，便于与正文实验过程相互对应。

== 附录 A：K8s 脚手架修改结果（第一部分）

=== A-1 Dockerfile 及本地联调配置

*Dockerfile.backend（Python Flask，多阶段构建）*

```docker
# Stage 1：安装依赖
FROM python:3.11-slim AS builder

WORKDIR /build
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt --target /build/packages

# Stage 2：运行时镜像
FROM python:3.11-slim

WORKDIR /app
COPY --from=builder /build/packages /app/packages
COPY . .

ENV PYTHONPATH=/app/packages
ENV PYTHONUNBUFFERED=1

EXPOSE 5000
CMD ["python", "app.py"]
```

*requirements.txt*

```text
flask==3.0.0
redis==5.0.1
pandas==2.2.2
```

*Dockerfile.frontend（Nginx 静态页）*

```docker
FROM nginx:1.25-alpine

COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY static/ /usr/share/nginx/html/

EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]
```

*nginx.conf（本地联调）*

```nginx
upstream backend_upstream {
    server backend:5000;
}

server {
    listen 80;
    server_name _;
    root /usr/share/nginx/html;
    index index.html;

    location /api/ {
        proxy_pass http://backend_upstream;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }

    location / {
        try_files $uri $uri/ /index.html;
    }
}
```

*docker-compose.yml（本地联调）*

```yaml
version: "3.9"

services:
  backend:
    build: ./backend
    ports:
      - "5000:5000"
    environment:
      - REDIS_HOST=redis
      - REDIS_PORT=6379
      - REDIS_PASSWORD=${REDIS_PASSWORD:-}
    depends_on:
      - redis

  frontend:
    build: ./frontend
    ports:
      - "8080:80"
    depends_on:
      - backend

  redis:
    image: redis:7-alpine
    ports:
      - "6379:6379"
```

=== A-2 K8s 核心资源 YAML

*deployment.yaml（Backend Deployment）*

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: backend
  namespace: default
spec:
  replicas: 2
  selector:
    matchLabels:
      app: backend
  template:
    metadata:
      labels:
        app: backend
    spec:
      imagePullSecrets:
        - name: default-secret
      containers:
        - name: backend
          image: swr.cn-north-4.myhuaweicloud.com/cloud-course-zjj/backend:v2
          imagePullPolicy: Always
          ports:
            - containerPort: 5000
          resources:
            requests:
              cpu: "100m"
              memory: "128Mi"
            limits:
              cpu: "500m"
              memory: "512Mi"
          envFrom:
            - configMapRef:
                name: backend-config
          env:
            - name: REDIS_PASSWORD
              valueFrom:
                secretKeyRef:
                  name: redis-secret
                  key: password
          livenessProbe:
            httpGet:
              path: /api/ping
              port: 5000
            initialDelaySeconds: 10
            periodSeconds: 15
          readinessProbe:
            httpGet:
              path: /api/ping
              port: 5000
            initialDelaySeconds: 5
            periodSeconds: 10
```

*redis-deployment.yaml（Redis Deployment）*

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: redis
  namespace: default
spec:
  replicas: 1
  selector:
    matchLabels:
      app: redis
  template:
    metadata:
      labels:
        app: redis
    spec:
      containers:
        - name: redis
          image: redis:7-alpine
          command:
            - sh
            - -c
            - exec redis-server --appendonly yes --requirepass "$REDIS_PASSWORD"
          ports:
            - containerPort: 6379
          env:
            - name: REDIS_PASSWORD
              valueFrom:
                secretKeyRef:
                  name: redis-secret
                  key: password
          resources:
            requests:
              cpu: "50m"
              memory: "64Mi"
            limits:
              cpu: "300m"
              memory: "256Mi"
          volumeMounts:
            - name: redis-data
              mountPath: /data
      volumes:
        - name: redis-data
          persistentVolumeClaim:
            claimName: redis-data-pvc
```

*service.yaml（Backend LoadBalancer 与 Redis ClusterIP）*

```yaml
apiVersion: v1
kind: Service
metadata:
  name: backend-svc
  namespace: default
  annotations:
    kubernetes.io/elb.class: union
spec:
  type: LoadBalancer
  selector:
    app: backend
  ports:
    - port: 80
      targetPort: 5000
---
apiVersion: v1
kind: Service
metadata:
  name: redis-svc
  namespace: default
spec:
  type: ClusterIP
  selector:
    app: redis
  ports:
    - port: 6379
      targetPort: 6379
```

*configmap.yaml 与 secret.yaml*

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: backend-config
  namespace: default
data:
  REDIS_HOST: "redis-svc"
  REDIS_PORT: "6379"
  APP_ENV: "production"
---
apiVersion: v1
kind: Secret
metadata:
  name: redis-secret
  namespace: default
type: Opaque
data:
  password: <REDIS_PASSWORD_BASE64>
```

=== A-3 PVC 持久化存储

```yaml
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: redis-data-pvc
  namespace: default
spec:
  accessModes:
    - ReadWriteOnce
  storageClassName: ssd
  resources:
    requests:
      storage: 10Gi
```

对应的挂载关系如下：

```yaml
volumeMounts:
  - name: redis-data
    mountPath: /data
volumes:
  - name: redis-data
    persistentVolumeClaim:
      claimName: redis-data-pvc
```

=== A-4 ConfigMap Volume 挂载

*nginx-config.yaml*

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: nginx-config
  namespace: default
data:
  default.conf: |
    upstream backend_upstream {
      server backend-svc:80;
    }

    server {
      listen 80;
      server_name _;
      root /usr/share/nginx/html;
      index index.html;

      location /api/ {
        proxy_pass http://backend_upstream;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
      }

      location / {
        try_files $uri $uri/ /index.html;
      }
    }
```

*frontend-deployment.yaml*

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: frontend
  namespace: default
spec:
  replicas: 1
  selector:
    matchLabels:
      app: frontend
  template:
    metadata:
      labels:
        app: frontend
    spec:
      imagePullSecrets:
        - name: default-secret
      containers:
        - name: frontend
          image: swr.cn-north-4.myhuaweicloud.com/cloud-course-zjj/frontend:v2
          imagePullPolicy: Always
          ports:
            - containerPort: 80
          resources:
            requests:
              cpu: "50m"
              memory: "64Mi"
            limits:
              cpu: "300m"
              memory: "256Mi"
          volumeMounts:
            - name: nginx-config-volume
              mountPath: /etc/nginx/conf.d/default.conf
              subPath: default.conf
      volumes:
        - name: nginx-config-volume
          configMap:
            name: nginx-config
```

=== A-5 HPA 弹性伸缩

```yaml
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata:
  name: backend-hpa
  namespace: default
spec:
  scaleTargetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: backend
  minReplicas: 1
  maxReplicas: 4
  metrics:
    - type: Resource
      resource:
        name: cpu
        target:
          type: Utilization
          averageUtilization: 60
  behavior:
    scaleDown:
      stabilizationWindowSeconds: 300
```

验证命令：

```bash
kubectl get pods -l app=backend -w
ab -n 10000 -c 200 http://<ELB_IP>/api/ping
```

== 附录 B：MPI 并行编程脚手架修改结果

本课程设计选择方向 B，因此不展示方向 A 的 Spark 模板。

=== B-1 MPI Operator 与 MPIJob

```yaml
apiVersion: kubeflow.org/v2beta1
kind: MPIJob
metadata:
  name: mpi-pi
  namespace: default
spec:
  slotsPerWorker: 2
  runPolicy:
    cleanPodPolicy: Running
  mpiReplicaSpecs:
    Launcher:
      replicas: 1
      template:
        spec:
          imagePullSecrets:
            - name: default-secret
          containers:
            - name: launcher
              image: swr.cn-north-4.myhuaweicloud.com/cloud-course-zjj/mpi4py:latest
              command:
                - mpirun
                - -n
                - "4"
                - python
                - /opt/mpi/pi_mpi.py
    Worker:
      replicas: 2
      template:
        spec:
          imagePullSecrets:
            - name: default-secret
          containers:
            - name: worker
              image: swr.cn-north-4.myhuaweicloud.com/cloud-course-zjj/mpi4py:latest
              resources:
                requests:
                  cpu: "500m"
                  memory: "512Mi"
```

*pi_mpi.py*

```python
from mpi4py import MPI
import random

comm = MPI.COMM_WORLD
rank = comm.Get_rank()
size = comm.Get_size()
N = 10_000_000

comm.Barrier()
start = MPI.Wtime()

local_count = 0
for _ in range(N):
    x, y = random.random(), random.random()
    if x * x + y * y <= 1.0:
        local_count += 1

total = comm.reduce(local_count, op=MPI.SUM, root=0)
comm.Barrier()
elapsed = MPI.Wtime() - start

if rank == 0:
    pi = 4.0 * total / (N * size)
    print(f"MPI processes: {size}")
    print(f"Samples per process: {N}")
    print(f"Total samples: {N * size}")
    print(f"Estimated PI: {pi:.6f}")
    print(f"Elapsed time: {elapsed:.4f} seconds")
```

=== B-2 梯形法数值积分

```python
from mpi4py import MPI

comm = MPI.COMM_WORLD
rank = comm.Get_rank()
size = comm.Get_size()

A, B, N = 0.0, 1.0, 10_000_000

def f(x):
    return 4.0 / (1.0 + x * x)

def trapezoidal_integral(a, b, n):
    h = (b - a) / n
    total = 0.5 * (f(a) + f(b))
    for i in range(1, n):
        total += f(a + i * h)
    return total * h

if rank == 0:
    serial_start = MPI.Wtime()
    serial_result = trapezoidal_integral(A, B, N)
    serial_time = MPI.Wtime() - serial_start

    local_n = N // size
    length = (B - A) / size
    tasks = [(A + i * length, A + (i + 1) * length, local_n) for i in range(size)]
else:
    tasks = None

local_a, local_b, local_n = comm.scatter(tasks, root=0)
comm.Barrier()
parallel_start = MPI.Wtime()
local_result = trapezoidal_integral(local_a, local_b, local_n)
parallel_result = comm.reduce(local_result, op=MPI.SUM, root=0)
comm.Barrier()
parallel_time = MPI.Wtime() - parallel_start
```

=== B-3 性能统计与 Amdahl 分析

```python
import csv
from collections import defaultdict

times = defaultdict(list)
with open("b2_results.csv", "r", encoding="utf-8") as file:
    reader = csv.DictReader(file)
    for row in reader:
        times[int(row["processes"])].append(float(row["time_seconds"]))

average = {p: sum(values) / len(values) for p, values in times.items()}
base_time = average[1]
measured = {p: base_time / average[p] for p in average}

speedup_4 = measured[4]
f = (1 - 1 / speedup_4) / (1 - 1 / 4)
amdahl = {p: 1 / ((1 - f) + f / p) for p in average}
```

```python
import matplotlib.pyplot as plt

processes = [1, 2, 4]
measured = [1.000000, 1.963199, 2.340988]
amdahl = [1.000000, 1.617826, 2.340988]

plt.plot(processes, measured, marker="o", label="Measured Speedup")
plt.plot(processes, amdahl, marker="s", label="Amdahl Theoretical Speedup")
plt.xlabel("Number of MPI Processes")
plt.ylabel("Speedup")
plt.title("Measured Speedup vs Amdahl Theoretical Speedup")
plt.xticks(processes)
plt.grid(True)
plt.legend()
plt.tight_layout()
plt.savefig("b2_speedup_comparison.png", dpi=200)
```

=== B-4 非阻塞通信优化

```python
from mpi4py import MPI
import numpy as np

if rank == 0:
    recv_buffers = []
    recv_requests = []
    for source_rank in range(1, size):
        buffer = np.empty(1, dtype="d")
        request = comm.Irecv(buffer, source=source_rank, tag=100 + source_rank)
        recv_buffers.append(buffer)
        recv_requests.append(request)

    local_result = trapezoidal_integral(local_a, local_b, local_n)
    MPI.Request.Waitall(recv_requests)

    parallel_result = local_result
    for buffer in recv_buffers:
        parallel_result += buffer[0]
else:
    local_result = trapezoidal_integral(local_a, local_b, local_n)
    send_buffer = np.array([local_result], dtype="d")
    send_request = comm.Isend(send_buffer, dest=0, tag=100 + rank)
    send_request.Wait()
```

== 附录 C：附加题核心配置

=== C-1 Prometheus 与 Grafana

```bash
helm install monitoring ./kube-prometheus-stack -n monitoring --create-namespace
```

节点 CPU 利用率 PromQL：

```promql
100 * (1 - avg by(instance)(rate(node_cpu_seconds_total{mode="idle"}[5m])))
```

Pod 内存使用量 Top 10 PromQL：

```promql
topk(10, sum by(pod)(container_memory_working_set_bytes{pod!="",container!=""}))
```

=== C-2 GitHub Actions CI/CD

```yaml
name: Backend CI-CD to Huawei CCE

on:
  push:
    branches: [main]
  workflow_dispatch:

env:
  SWR_REGISTRY: swr.cn-north-4.myhuaweicloud.com
  SWR_ORG: cloud-course-zjj
  IMAGE_NAME: backend

jobs:
  build-push-deploy:
    runs-on: ubuntu-latest
    steps:
      - name: Checkout source code
        uses: actions/checkout@v4

      - name: Generate image tag
        id: vars
        run: |
          TAG="${GITHUB_SHA::7}"
          IMAGE="${SWR_REGISTRY}/${SWR_ORG}/${IMAGE_NAME}:${TAG}"
          echo "image=${IMAGE}" >> "$GITHUB_OUTPUT"

      - name: Log in to Huawei Cloud SWR
        run: echo "${{ secrets.SWR_PASSWORD }}" | docker login "${SWR_REGISTRY}" --username "${{ secrets.SWR_USERNAME }}" --password-stdin

      - name: Build backend image
        run: docker build -t "${{ steps.vars.outputs.image }}" ./backend

      - name: Push backend image
        run: docker push "${{ steps.vars.outputs.image }}"

      - name: Install kubectl
        uses: azure/setup-kubectl@v4

      - name: Configure CCE kubeconfig
        run: |
          mkdir -p "$HOME/.kube"
          echo "${{ secrets.CCE_KUBECONFIG_B64 }}" | base64 --decode > "$HOME/.kube/config"
          chmod 600 "$HOME/.kube/config"

      - name: Update Deployment image
        run: kubectl set image deployment/backend backend="${{ steps.vars.outputs.image }}" -n default

      - name: Wait for rollout
        run: kubectl rollout status deployment/backend -n default --timeout=180s
```

=== C-3 PyTorch DDP 分布式训练

```python
dist.init_process_group(backend="gloo", rank=rank, world_size=world_size)

sampler = DistributedSampler(
    train_dataset,
    num_replicas=world_size,
    rank=rank,
    shuffle=True,
)

train_loader = DataLoader(
    train_dataset,
    batch_size=batch_size,
    sampler=sampler,
)

model = CNN()
model = DistributedDataParallel(model)
```

```yaml
apiVersion: batch/v1
kind: Job
metadata:
  name: mnist-ddp
  namespace: default
spec:
  completions: 2
  parallelism: 2
  completionMode: Indexed
  backoffLimit: 0
  template:
    metadata:
      labels:
        app: mnist-ddp
    spec:
      restartPolicy: Never
      imagePullSecrets:
        - name: default-secret
      containers:
        - name: trainer
          image: swr.cn-north-4.myhuaweicloud.com/cloud-course-zjj/mnist-ddp:v2
          command: ["python", "/app/train.py"]
          args: ["--mode", "ddp", "--epochs", "5", "--batch-size", "64"]
          env:
            - name: WORLD_SIZE
              value: "2"
            - name: MASTER_ADDR
              value: "mnist-ddp-master"
            - name: MASTER_PORT
              value: "29500"
            - name: OMP_NUM_THREADS
              value: "1"
            - name: MKL_NUM_THREADS
              value: "1"
          resources:
            requests:
              cpu: "100m"
              memory: "256Mi"
            limits:
              cpu: "1"
              memory: "1Gi"
```

== 附录 D：完整代码仓库

完整的 Dockerfile、YAML、Python 程序、性能测试脚本与工作流配置统一保存在课程设计仓库中。目录结构可概括为：

```text
backend/
frontend/
k8s/
mpi/
ddp/
.github/workflows/
```
