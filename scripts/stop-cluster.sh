#!/usr/bin/env bash
set -euo pipefail

source "$(dirname "$0")/common.sh"

echo "========== 停止前安全检查 =========="

if ! "${HADOOP_HOME}/bin/hdfs" haadmin -getAllServiceState; then
    echo "无法获取 HA 状态，取消停止。"
    exit 1
fi

ACTIVE_COUNT=$("${HADOOP_HOME}/bin/hdfs" haadmin -getAllServiceState 2>/dev/null | grep -c 'active' || true)

if [ "$ACTIVE_COUNT" -ne 1 ]; then
    echo "Active NameNode 数量不是 1，取消停止。"
    exit 1
fi

echo "HA 状态检查通过。"
echo "即将停止 YARN、HDFS、JournalNode 和 ZooKeeper。"

echo "========== 停止 YARN =========="
"${HADOOP_HOME}/sbin/stop-yarn.sh"

echo
echo "========== 停止 HDFS =========="
"${HADOOP_HOME}/sbin/stop-dfs.sh"

echo
echo "========== 停止 JournalNode =========="
for node in "${ALL_NODES[@]}"; do
    if remote_has_process "$node" 'org.apache.hadoop.hdfs.qjournal.server.JournalNode'; then
        echo "$node: 停止 JournalNode"
        ssh "$node" '/home/hadoop/hadoop/bin/hdfs --daemon stop journalnode'
    else
        echo "$node: JournalNode 已停止"
    fi
done

echo
echo "========== 停止 ZooKeeper =========="
for node in "${ALL_NODES[@]}"; do
    if remote_has_process "$node" 'org.apache.zookeeper.server.quorum.QuorumPeerMain'; then
        echo "$node: 停止 ZooKeeper"
        ssh "$node" '/home/hadoop/zookeeper/bin/zkServer.sh stop'
    else
        echo "$node: ZooKeeper 已停止"
    fi
done

echo
echo "========== 停止流程完成 =========="
