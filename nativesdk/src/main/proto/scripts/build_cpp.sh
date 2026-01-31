#!/bin/bash
# C++ 极简稳定版（和Java脚本复杂度一致）
SCRIPT_DIR=$(cd $(dirname $0); pwd)
PROTO_SRC_DIR="${SCRIPT_DIR}/../source"
OUTPUT_DIR="${SCRIPT_DIR}/../../cpp/proto"
PROTOC_CMD="${SCRIPT_DIR}/../tools/protoc"

# 核心3行（和Java脚本逻辑一致）
mkdir -p "${OUTPUT_DIR}"
chmod +r "${PROTO_SRC_DIR}"/*.proto 2>/dev/null
"${PROTOC_CMD}" --proto_path="${PROTO_SRC_DIR}" --cpp_out="${OUTPUT_DIR}" "${PROTO_SRC_DIR}"/*.proto

echo "C++生成完成：${OUTPUT_DIR}"