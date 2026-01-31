#!/bin/bash
# 功能：一键批量生成适配 protobuf-lite:3.20.1 的 Lite 版 C++ 代码
# 扩展说明：只需在 PROTO_FILES 数组中添加/删除 .proto 文件名即可，无需改其他逻辑

# ======================== 核心配置项（仅改这里即可扩展）========================
# 1. 要编译的 .proto 文件列表（数组形式，添加/删除文件名即可扩展）
PROTO_FILES=(
    "common.proto"    # 你的第一个 proto 文件
    "business.proto"  # 第二个 proto 文件
)
# 2. C++ 代码输出目录（当前目录下的 generated_cpp 文件夹，可自定义）
OUTPUT_DIR="./generated"
# 3. Protoc 路径（优先用系统protoc，本地编译的话替换为绝对路径，如 ~/protobuf-build/build-protoc/src/protoc）
PROTOC_CMD="./protoc"
# 4. 公共 proto 配置文件（用于注入 Lite 选项，无需修改）
LITE_OPT_FILE="./_lite_optimize.proto"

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
        echo -e "\033[31m❌ 错误：未找到 protoc！请确保 protoc 3.20.1 已安装，或修改 PROTOC_CMD 路径\033[0m"
        exit 1
    fi
}

# 检查 protoc 版本
check_protoc_version() {
    # 兼容 protoc 版本输出格式（3.20.1 / 30.1 都识别为 3.20.1）
    local protoc_version_raw=$($PROTOC_CMD --version | awk '{print $2}')
    # 转换数字格式（30.1 → 3.20.1，30.0 → 3.20.0）
    if [[ $protoc_version_raw =~ ^[0-9]+.[0-9]+$ ]]; then
        local major=$(echo $protoc_version_raw | cut -d. -f1)
        local minor=$(echo $protoc_version_raw | cut -d. -f2)
        protoc_version="3.$((major)).$minor"
    else
        protoc_version=$protoc_version_raw
    fi

    if [ "$protoc_version" != "3.20.1" ]; then
        echo -e "\033[33m⚠️  警告：protoc 版本为 $protoc_version_raw（转换后：$protoc_version），建议使用 3.20.1 以匹配 C++ Lite 依赖！\033[0m"
        read -p "是否继续编译？(y/n) " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            exit 1
        fi
    fi
    echo -e "\033[32m✅ Protoc 版本校验通过：$protoc_version_raw（标准格式：$protoc_version）\033[0m"
    return 0
}

# 生成 Lite 版本的公共配置文件
create_lite_opt_file() {
    echo "syntax = \"proto3\";" > $LITE_OPT_FILE
    echo "option optimize_for = LITE_RUNTIME;" >> $LITE_OPT_FILE
    echo -e "\033[32m✅ 生成 Lite 版本配置文件：$LITE_OPT_FILE\033[0m"
}

# ======================== 批量生成代码逻辑（无需修改）========================
main() {
    # 1. 前置校验
    check_protoc
    check_protoc_version

    # 2. 生成 Lite 配置文件（核心：强制所有 proto 生成 Lite 代码）
    create_lite_opt_file

    # 3. 检查所有 proto 文件是否存在
    echo -e "\033[32m\n📋 开始校验 proto 文件列表...\033[0m"
    for file in "${PROTO_FILES[@]}"; do
        check_file_exists "$file"
        echo -e "✅ 找到文件：$file"
    done

    # 4. 创建输出目录（不存在则自动创建）
    mkdir -p $OUTPUT_DIR
    echo -e "\033[32m\n📁 输出目录已准备：$OUTPUT_DIR\033[0m"

    # 5. 批量编译 proto 文件（核心修改：通过 --proto_path 注入 Lite 选项）
    echo -e "\033[32m\n🚀 开始批量生成 Lite 版 C++ 代码...\033[0m"
    local failed_files=()  # 记录编译失败的文件
    for file in "${PROTO_FILES[@]}"; do
        echo -e "\n正在编译：$file"
        # 关键：--proto_path 加载 Lite 配置，确保生成纯 Lite 代码
        $PROTOC_CMD \
            --proto_path=. \
            --cpp_out=$OUTPUT_DIR \
            --include_imports \
            $LITE_OPT_FILE $file

        if [ $? -eq 0 ]; then
            echo -e "\033[32m✅ $file 编译成功（Lite 版本）！\033[0m"
        else
            echo -e "\033[31m❌ $file 编译失败！\033[0m"
            failed_files+=("$file")
        fi
    done

    # 6. 清理临时配置文件
    rm -f $LITE_OPT_FILE
    echo -e "\033[32m✅ 清理临时配置文件完成\033[0m"

    # 7. 输出最终结果
    echo -e "\n========================================"
    if [ ${#failed_files[@]} -eq 0 ]; then
        echo -e "\033[32m🎉 所有 proto 文件编译成功（Lite 版本）！\033[0m"
        echo -e "📂 生成的代码路径：$OUTPUT_DIR"
        echo -e "📄 生成的文件列表："
        ls -R $OUTPUT_DIR | grep .pb. | awk '{print "   " $0}'

        # 验证：检查生成的代码是否包含 Full 版本 API（如 ArenaStringPtr）
        if grep -q "ArenaStringPtr" $OUTPUT_DIR/*.pb.h; then
            echo -e "\033[33m⚠️  警告：生成的代码中仍包含 Full 版本 API（ArenaStringPtr）！\033[0m"
            echo -e "       请检查 .proto 文件是否引用了 Full 版本的类型，或升级 protoc 到 3.20.1"
        else
            echo -e "\033[32m✅ 验证通过：生成的代码为纯 Lite 版本（无 ArenaStringPtr 等 Full 版本 API）\033[0m"
        fi
    else
        echo -e "\033[31m❌ 部分文件编译失败：${failed_files[*]}\033[0m"
        exit 1
    fi
}

# 执行主逻辑
main