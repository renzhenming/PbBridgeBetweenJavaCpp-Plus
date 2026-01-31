#!/bin/bash
# Java 极简稳定版（和C++脚本复杂度一致）
SCRIPT_DIR=$(cd $(dirname $0); pwd)
PROTO_SRC_DIR="${SCRIPT_DIR}/../source"
OUTPUT_DIR="${SCRIPT_DIR}/../../java"
PROTOC_CMD="${SCRIPT_DIR}/../tools/protoc"
JAVA_LITE_FLAG="lite"

# 核心3行（和C++脚本逻辑一致）
mkdir -p "${OUTPUT_DIR}"
chmod +r "${PROTO_SRC_DIR}"/*.proto 2>/dev/null
"${PROTOC_CMD}" --proto_path="${SCRIPT_DIR}/.." --java_out="${JAVA_LITE_FLAG}:${OUTPUT_DIR}" "${PROTO_SRC_DIR}"/*.proto

echo "Java生成完成：${OUTPUT_DIR}"