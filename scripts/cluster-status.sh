#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source "${PROJECT_DIR}/config/cluster.env"

echo "========== Hadoop Cluster Status =========="
echo "检查时间: $(date)"
echo

for node in "${ALL_NODES[@]}"; do
    echo "========== ${node} =========="
    ssh -o BatchMode=yes -o ConnectTimeout=5 "$node" \
        'hostname; jps'
    echo
done

echo "========== HDFS HA =========="
"${HADOOP_HOME}/bin/hdfs" haadmin -getAllServiceState

echo
echo "========== HDFS Report =========="
"${HADOOP_HOME}/bin/hdfs" dfsadmin -report
