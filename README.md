# Hadoop 三节点集群搭建与运维实践

## 1. 项目概述

本项目基于三台 Ubuntu Server 虚拟机搭建 Hadoop 分布式集群，实现 HDFS 分布式存储、YARN 资源调度、MapReduce 作业运行及 HDFS 高可用。

## 2. 技术栈

- Ubuntu Server 22.04.5 LTS
- OpenJDK 11
- Hadoop 3.3.6
- ZooKeeper 3.8.4
- VMware
- Bash、SSH、Git

## 3. 节点规划

| 主机名 | IP 地址 | 主要角色 |
|---|---|---|
| hadoop01 | 192.168.195.129 | NameNode、DataNode、ResourceManager、JournalNode、ZooKeeper |
| hadoop02 | 192.168.195.128 | NameNode、DataNode、JournalNode、ZooKeeper |
| hadoop03 | 192.168.195.130 | DataNode、NodeManager、JournalNode、ZooKeeper |

NameNode 使用 HA 模式，hadoop01 和 hadoop02 分别承担 Standby、Active 角色，并支持自动故障切换。

## 4. 配置文件

配置文件存放在 config 目录：

- core-site.xml
- hdfs-site.xml
- mapred-site.xml
- yarn-site.xml
- hadoop-env.sh
- workers
- zoo.cfg
- cluster.env

## 5. 脚本说明

脚本存放在 scripts 目录：

- cluster-status.sh：检查节点进程、HA 状态和 HDFS 容量。
- start-cluster.sh：启动 ZooKeeper、JournalNode、HDFS 和 YARN。
- stop-cluster.sh：停止集群服务。
- common.sh：公共配置及远程操作函数。

## 6. 部署与验证流程

1. 配置主机名、hosts、SSH 免密和 JDK。
2. 安装 Hadoop 和 ZooKeeper。
3. 配置 HDFS、YARN、MapReduce 和 ZooKeeper。
4. 启动三节点集群。
5. 验证 HDFS 文件读写。
6. 验证 MapReduce WordCount 作业。
7. 验证 HDFS 副本机制和 DataNode 故障恢复。
8. 验证 NameNode HA 自动故障切换。
9. 验证 FsImage 和 EditLog 检查点。

## 7. 常用验证命令

查看集群状态：

    ./scripts/cluster-status.sh

查看 HA 状态：

    ~/hadoop/bin/hdfs haadmin -getAllServiceState

查看 HDFS：

    ~/hadoop/bin/hdfs dfsadmin -report

检查文件系统：

    ~/hadoop/bin/hdfs fsck / -blocks -locations

## 8. 项目目录

    Hadoop-Final-Project/
    ├── config/
    ├── scripts/
    ├── docs/
    ├── screenshots/
    ├── .gitignore
    └── README.md

## 9. 安全说明

项目不提交 SSH 私钥、密码、真实凭据及 Hadoop 运行数据目录。停止服务或进行数据目录操作前，应评估 HDFS 副本、HA 状态及恢复步骤。

## 10. 参考资料

- Apache Hadoop 3.3.6 官方文档：https://hadoop.apache.org/docs/r3.3.6/
- Apache ZooKeeper 3.8.4 官方文档：https://zookeeper.apache.org/doc/r3.8.4/
