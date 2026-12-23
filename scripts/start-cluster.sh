#!/usr/bin/env bash
set -euo pipefail

source "$(dirname "$0")/common.sh"

echo "========== 启动 ZooKeeper =========="
for node in "${ALL_NODES[@]}"; do
    if remote_has_process "$node" 'org.apache.zookeeper.server.quorum.QuorumPeerMain'; then
        echo "$node: ZooKeeper 已运行，跳过"
    else
        echo "$node: 启动 ZooKeeper"
        remote_start "$node" '/home/hadoop/zookeeper/bin/zkServer.sh start'
    fi
done

echo
echo "========== 启动 JournalNode =========="
for node in "${ALL_NODES[@]}"; do
    if remote_has_process "$node" 'org.apache.hadoop.hdfs.qjournal.server.JournalNode'; then
        echo "$node: JournalNode 已运行，跳过"
    else
        echo "$node: 启动 JournalNode"
        remote_start "$node" '/home/hadoop/hadoop/bin/hdfs --daemon start journalnode'
    fi
done

echo
echo "========== 启动 HDFS =========="
"${HADOOP_HOME}/sbin/start-dfs.sh"

echo
echo "========== 启动 YARN =========="
"${HADOOP_HOME}/sbin/start-yarn.sh"

echo
echo "========== 启动流程结束 =========="
