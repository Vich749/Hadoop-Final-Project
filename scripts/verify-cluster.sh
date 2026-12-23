#!/usr/bin/env bash
set -euo pipefail

source "$(dirname "$0")/common.sh"

echo "========== 1. 检查三节点 SSH =========="
for node in "${ALL_NODES[@]}"; do
    ssh -o BatchMode=yes -o ConnectTimeout=5 "$node" hostname
done

echo
echo "========== 2. 检查核心进程 =========="
for node in "${ALL_NODES[@]}"; do
    echo "----- $node -----"
    ssh "$node" 'jps'
done

echo
echo "========== 3. 检查 HA 状态 =========="
"${HADOOP_HOME}/bin/hdfs" haadmin -getAllServiceState

ACTIVE_COUNT=$("${HADOOP_HOME}/bin/hdfs" haadmin -getAllServiceState | grep -c 'active' || true)
if [ "$ACTIVE_COUNT" -ne 1 ]; then
    echo "错误：Active NameNode 数量不是 1"
    exit 1
fi

echo
echo "========== 4. 检查 HDFS =========="
"${HADOOP_HOME}/bin/hdfs" dfsadmin -report

echo
echo "========== 5. 检查 HDFS 文件 =========="
"${HADOOP_HOME}/bin/hdfs" dfs -ls /

echo
echo "========== 验证完成 =========="
