cmake_minimum_required(VERSION 3.10.2)
project(nativesdk)

# 基础编译配置（适配NDK25/CMake3.22，无冗余）
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_POSITION_INDEPENDENT_CODE ON CACHE BOOL "" FORCE)
set(CMAKE_ANDROID_STL_TYPE c++_static CACHE STRING "" FORCE)

# ================================= 全依赖自动化拉取 =================================
include(FetchContent)

# 1. Abseil：官方正确Tag 20240116.0，关闭浅克隆
FetchContent_Declare(
        abseil-cpp
        GIT_REPOSITORY https://github.com/abseil/abseil-cpp.git
        GIT_TAG 20240116.0
        GIT_SHALLOW OFF
        GIT_PROGRESS ON
)
set(ABSL_BUILD_TESTING OFF CACHE BOOL "" FORCE)
set(ABSL_BUILD_EXAMPLES OFF CACHE BOOL "" FORCE)
set(ABSL_BUILD_BENCHMARKS OFF CACHE BOOL "" FORCE)

# 2. Protobuf：3.25.3 Lite版 + 核心修复：禁止拉取任何子模块（解决SSL错误）
FetchContent_Declare(
        protobuf
        GIT_REPOSITORY https://github.com/protocolbuffers/protobuf.git
        GIT_TAG v3.25.3  # 已改为3.25.3稳定版
        GIT_SHALLOW OFF
        GIT_PROGRESS ON
        GIT_SUBMODULES ""  # 关键！禁止拉取gtest/benchmark子模块，彻底避免SSL错误
)
set(protobuf_BUILD_TESTS OFF CACHE BOOL "" FORCE)
set(protobuf_BUILD_EXAMPLES OFF CACHE BOOL "" FORCE)
set(protobuf_USE_LITE_RUNTIME ON CACHE BOOL "" FORCE)
set(protobuf_BUILD_SHARED_LIBS OFF CACHE BOOL "" FORCE)
set(protobuf_INSTALL OFF CACHE BOOL "" FORCE)  # 核心新增！禁用Protobuf的安装/导出逻辑，从根源避免错误

# 一次性初始化Abseil+Protobuf（Protobuf 3.25.3会自动构建内置的utf8_range库，无需手动处理）
FetchContent_MakeAvailable(abseil-cpp protobuf)

# ================================= 核心优化：复用Protobuf自动构建的utf8_range库（无命名冲突） =================================
# 定位protobuf 3.25.3内置的utf8_range头文件目录（仅暴露头文件，无需重新编译）
set(UTF8_RANGE_SRC_DIR "${protobuf_SOURCE_DIR}/third_party/utf8_range")
# 暴露utf8_range头文件路径，确保业务代码可正常#include "utf8_range.h"
include_directories(${UTF8_RANGE_SRC_DIR})

# ================================= 对接本地业务代码=================================
file(GLOB YOUR_BUSINESS_SRC
        ${CMAKE_CURRENT_SOURCE_DIR}/core/*.cpp
        ${CMAKE_CURRENT_SOURCE_DIR}/jni/*.cpp
)
file(GLOB PROTO_GEN_SRC ${CMAKE_CURRENT_SOURCE_DIR}/proto/generated/*.pb.cc)
set(ALL_SRC ${YOUR_BUSINESS_SRC} ${PROTO_GEN_SRC})

# ================================= 编译SO + 头文件 + 链接（一键对接，无任何修改） =================================
add_library(nativesdk SHARED ${ALL_SRC})

target_include_directories(nativesdk PRIVATE
        ${CMAKE_CURRENT_SOURCE_DIR}
        ${CMAKE_CURRENT_SOURCE_DIR}/proto/generated
        ${abseil-cpp_SOURCE_DIR}
        ${protobuf_SOURCE_DIR}
        ${UTF8_RANGE_SRC_DIR}  # 保留utf8_range头文件路径
)

target_compile_definitions(nativesdk PRIVATE
        PROTOBUF_USE_LITE_RUNTIME
        GOOGLE_PROTOBUF_NO_RTTI
        PROTOBUF_DISABLE_JSON=1
)

# 链接配置（直接使用Protobuf自动构建的utf8_range库，无命名冲突）
target_link_libraries(nativesdk PRIVATE
        absl::base absl::strings absl::hash absl::synchronization absl::time absl::status
        protobuf::libprotobuf-lite
        utf8_range  # 直接链接Protobuf内置的utf8_range库（无需::别名，原生支持）
        log z atomic m
)