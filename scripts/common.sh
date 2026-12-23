#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source "${PROJECT_DIR}/config/cluster.env"

export JAVA_HOME HADOOP_HOME HADOOP_CONF_DIR ZOOKEEPER_HOME
export PATH="${JAVA_HOME}/bin:${HADOOP_HOME}/bin:${HADOOP_HOME}/sbin:${ZOOKEEPER_HOME}/bin:${PATH}"

remote_has_process() {
    local node="$1"
    local process="$2"
    ssh -o BatchMode=yes -o ConnectTimeout=5 "$node" \
        "jps -l | grep -qE '${process}'"
}

remote_start() {
    local node="$1"
    local command="$2"
    ssh -o BatchMode=yes -o ConnectTimeout=5 "$node" "$command"
}
