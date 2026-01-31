#!/bin/bash
# 功能：一键批量生成适配 protobuf-javalite 的 Lite 版 Java 代码
# 扩展说明：只需在 PROTO_FILES 数组中添加/删除 .proto 文件名即可，无需改其他逻辑

# ======================== 核心配置项（仅改这里即可扩展）========================
# 1. 要编译的 .proto 文件列表（数组形式，添加/删除文件名即可扩展）
PROTO_FILES=(
    "source/common.proto"    # 你的第一个 proto 文件
    "source/business.proto"  # 第二个 proto 文件
)
# 2. 输出目录（当前目录下的 generate 文件夹，可自定义）
OUTPUT_DIR="../../../../../java"
# 3. Protoc 路径（优先用系统protoc，本地编译的话替换为绝对路径）
PROTOC_CMD="./protoc"
# 4. 固定生成 Lite 版（适配 javalite，不可修改）
JAVA_LITE_FLAG="lite"

# ======================== 通用校验函数（无需修改）========================
# 检查文件是否存在
check_file_exists() {
    local file=$1
    if [ ! -f "$file" ]; then
        echo -e "\033[31m❌ 错误：未找到文件 $file！\033[0m"
        exit 1
    fi
}

# 检查 protoc 是否可用
check_protoc() {
    if ! command -v $PROTOC_CMD &> /dev/null; then
        echo -e "\033[31m❌ 错误：未找到 protoc！请确保 protoc 已安装，或修改 PROTOC_CMD 路径\033[0m"
        exit 1
    fi
}

# 检查 protoc 版本（兼容 3.20.1/3.25.3，适配 javalite 可用版本）
check_protoc_version() {
    local protoc_version_raw=$($PROTOC_CMD --version | awk '{print $2}')
    # 支持 3.20.1（原版本）/3.25.3（javalite 可用版本）
    local supported_versions=("3.20.1" "3.25.3")
    if [[ ! " ${supported_versions[@]} " =~ " ${protoc_version_raw} " ]]; then
        echo -e "\033[33m⚠️  警告：protoc 版本为 $protoc_version_raw，建议使用 3.20.1/3.25.3 以匹配 javalite 依赖！\033[0m"
        read -p "是否继续编译？(y/n) " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            exit 1
        fi
    fi
    echo -e "\033[32m✅ Protoc 版本校验通过：$protoc_version_raw\033[0m"
    return 0
}

# 验证生成的代码是否为纯 Lite 版（核心新增）
verify_lite_version() {
    echo -e "\033[32m\n🔍 开始验证 Lite 版本代码...\033[0m"
    local has_full_api=0
    local has_lite_api=0

    # 遍历生成的 Java 文件，检查核心特征
    find $OUTPUT_DIR -name "*.java" -type f | while read -r java_file; do
        # 检查是否包含 Full 版特有 API（GeneratedMessageV3）
        if grep -q "GeneratedMessageV3" "$java_file"; then
            echo -e "\033[31m❌ $java_file 包含 Full 版 API（GeneratedMessageV3）！\033[0m"
            has_full_api=1
        fi
        # 检查是否包含 Lite 版核心 API（GeneratedMessageLite）
        if grep -q "GeneratedMessageLite" "$java_file"; then
            has_lite_api=1
        fi
    done

    # 输出验证结果
    if [ $has_full_api -eq 1 ]; then
        echo -e "\033[31m❌ 验证失败：生成的代码包含 Full 版本 API，非纯 Lite 版！\033[0m"
        exit 1
    elif [ $has_lite_api -eq 1 ]; then
        echo -e "\033[32m✅ 验证通过：生成的代码为纯 Lite 版本（仅含 GeneratedMessageLite）！\033[0m"
    else
        echo -e "\033[33m⚠️  警告：未检测到 Lite/Full 版特征，建议检查 proto 文件和 protoc 命令！\033[0m"
    fi
}

# ======================== 批量生成代码逻辑（核心修改）========================
main() {
    # 1. 前置校验
    check_protoc
    check_protoc_version

    # 2. 检查所有 proto 文件是否存在
    echo -e "\033[32m\n📋 开始校验 proto 文件列表...\033[0m"
    for file in "${PROTO_FILES[@]}"; do
        check_file_exists "$file"
        echo -e "✅ 找到文件：$file"
    done

    # 3. 创建输出目录（不存在则自动创建）
    mkdir -p $OUTPUT_DIR
    echo -e "\033[32m\n📁 输出目录已准备：$OUTPUT_DIR\033[0m"

    # 4. 批量编译 proto 文件（核心修改：添加 Lite 标识）
    echo -e "\033[32m\n🚀 开始批量生成 Lite 版 Java 代码...\033[0m"
    local failed_files=()  # 记录编译失败的文件
    for file in "${PROTO_FILES[@]}"; do
        echo -e "\n正在编译：$file"
        # 关键修复：--java_out=${JAVA_LITE_FLAG}:${OUTPUT_DIR} 强制生成 Lite 版
        $PROTOC_CMD \
            --proto_path=. \
            --java_out=${JAVA_LITE_FLAG}:${OUTPUT_DIR} \
            $file

        if [ $? -eq 0 ]; then
            echo -e "\033[32m✅ $file 编译成功（Lite 版本）！\033[0m"
        else
            echo -e "\033[31m❌ $file 编译失败！\033[0m"
            failed_files+=("$file")
        fi
    done

    # 5. 输出最终结果
    echo -e "\n========================================"
    if [ ${#failed_files[@]} -eq 0 ]; then
        echo -e "\033[32m🎉 所有 proto 文件编译成功！\033[0m"
        echo -e "📂 生成的代码路径：$OUTPUT_DIR"
        echo -e "📄 生成的文件列表："
        find $OUTPUT_DIR -name "*.java" -type f | awk '{print "   " $0}'

        # 新增：验证 Lite 版本
        verify_lite_version
    else
        echo -e "\033[31m❌ 部分文件编译失败：${failed_files[*]}\033[0m"
        exit 1
    fi
}

# 执行主逻辑
main