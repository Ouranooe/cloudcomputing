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

#let page-numbering(n, ..rest) = [第 #n 页]

#let cover-line(value) = [
  #align(center)[#text(size: 15pt)[#value]]
  #v(-0.35em)
  #line(length: 7.2cm, stroke: 0.6pt + black)
]

#let cover-row(label, value) = grid(
  columns: (2.5cm, 7.2cm),
  column-gutter: 0.6cm,
  align: (right + horizon, center + horizon),
  text(size: 15pt)[#label：],
  cover-line(value),
)

#align(center)[
  #v(0.5cm)
  #text(size: 12pt)[2026 年~2027 年 第一学期《云计算技术》课程设计]

  #v(1.0cm)
  #image("img/西南交通大学.png", width: 11.8cm)

  #v(1.0cm)
  #image("img/校徽.jpg", width: 3.6cm)

  #v(0.8cm)
  #text(size: 20pt, weight: "bold")[《云计算技术》]

  #v(0.25cm)
  #text(size: 16pt)[课程设计报告]

  #v(1.00cm)
  #grid(
    columns: (1fr),
    row-gutter: 0.55cm,
    cover-row([专业], [软件工程]),
    cover-row([学号姓名], [2023115323侯懿  
    \
    2023111767吴昶之]),
    cover-row([班级], [软件 2023-02 班]),
    cover-row([任课老师], [丛荣]),
  )

  #v(1fr)
  #text(size: 14pt)[#datetime.today().display("[year] 年 [month] 月 [day] 日")]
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

= 摘要

这里填写报告摘要，简要说明课程设计或实验的背景、目标、实现方法、主要结果和结论。摘要通常控制在 200 到 500 字。

#strong[关键词：] 关键词一；关键词二；关键词三

= 引言

说明课题背景、问题来源、研究意义，以及本报告的主要工作内容。

== 任务背景

填写课程设计任务的背景信息。

== 任务目标

本报告围绕以下目标展开：

- 目标一
- 目标二
- 目标三

= 需求分析

描述系统、实验或方案需要满足的功能需求、性能需求和约束条件。

== 功能需求

- 功能点一：说明功能内容。
- 功能点二：说明功能内容。
- 功能点三：说明功能内容。

== 非功能需求

- 性能要求：填写响应时间、吞吐量、资源占用等指标。
- 可靠性要求：填写容错、稳定性或可恢复性要求。
- 可维护性要求：填写模块划分、文档和部署要求。

= 总体设计

说明整体架构、模块划分、数据流或控制流。

== 系统架构

#figure(
  rect(
    width: 100%,
    height: 8cm,
    stroke: 1pt + luma(180),
    fill: luma(250),
  ),
  caption: [系统架构图占位],
)

== 模块设计

#table(
  columns: (1.4fr, 2.6fr, 1.6fr),
  inset: 8pt,
  align: horizon,
  table.header([模块名称], [主要职责], [输入/输出]),
  [模块一], [填写模块职责说明。], [填写输入和输出。],
  [模块二], [填写模块职责说明。], [填写输入和输出。],
  [模块三], [填写模块职责说明。], [填写输入和输出。],
)

= 详细实现

描述关键算法、核心代码、配置文件和实现细节。

== 关键流程

1. 步骤一：填写处理流程。
2. 步骤二：填写处理流程。
3. 步骤三：填写处理流程。

== 核心代码

#code-block[
```python
def example():
    return "replace with your code"
```
]

= 测试与结果分析

说明测试环境、测试方法、测试数据和实验结果。

== 测试环境

#table(
  columns: (3cm, 1fr),
  inset: 8pt,
  align: horizon,
  [操作系统], [填写系统版本],
  [开发工具], [填写工具链],
  [运行环境], [填写依赖、容器或集群环境],
  [测试数据], [填写数据规模或样例],
)

== 测试结果

#table(
  columns: (1.2fr, 1.8fr, 1.8fr, 1.2fr),
  inset: 8pt,
  align: horizon,
  table.header([测试项], [预期结果], [实际结果], [结论]),
  [测试一], [填写预期结果], [填写实际结果], [通过],
  [测试二], [填写预期结果], [填写实际结果], [通过],
)

== 结果分析

结合测试结果分析方案是否满足需求，说明存在的问题、原因和改进方向。

= 总结

总结本次课程报告完成的主要工作、收获、不足和后续改进方向。

= 参考文献

#set par(first-line-indent: 0em)

[1] 作者. 文献题名. 出版地：出版社，年份.

[2] 作者. 文章题名. 期刊名，年份，卷号(期号)：页码.

[3] 官方文档或网页标题. 访问地址，访问日期.
