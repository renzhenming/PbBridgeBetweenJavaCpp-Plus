cmake_minimum_required(VERSION 3.10.2)
project(nativesdk)

# 基础编译配置
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_POSITION_INDEPENDENT_CODE ON CACHE BOOL "" FORCE)
set(CMAKE_ANDROID_STL_TYPE c++_static CACHE STRING "" FORCE)

# 依赖拉取
include(FetchContent)
# Abseil
FetchContent_Declare(
        abseil-cpp
        GIT_REPOSITORY https://github.com/abseil/abseil-cpp.git
        GIT_TAG 20240116.0
        GIT_SHALLOW OFF
)
set(ABSL_BUILD_TESTING OFF CACHE BOOL "" FORCE)
set(ABSL_BUILD_EXAMPLES OFF CACHE BOOL "" FORCE)
set(ABSL_BUILD_BENCHMARKS OFF CACHE BOOL "" FORCE)

# Protobuf
FetchContent_Declare(
        protobuf
        GIT_REPOSITORY https://github.com/protocolbuffers/protobuf.git
        GIT_TAG v3.25.3
        GIT_SHALLOW OFF
        GIT_SUBMODULES ""
)
set(protobuf_BUILD_TESTS OFF CACHE BOOL "" FORCE)
set(protobuf_BUILD_EXAMPLES OFF CACHE BOOL "" FORCE)
set(protobuf_USE_LITE_RUNTIME ON CACHE BOOL "" FORCE)
set(protobuf_BUILD_SHARED_LIBS OFF CACHE BOOL "" FORCE)
set(protobuf_INSTALL OFF CACHE BOOL "" FORCE)

# 初始化依赖
FetchContent_MakeAvailable(abseil-cpp protobuf)

# utf8_range头文件
set(UTF8_RANGE_SRC_DIR "${protobuf_SOURCE_DIR}/third_party/utf8_range")
include_directories(${UTF8_RANGE_SRC_DIR})

# 源码收集
file(GLOB ALL_SRC
        ${CMAKE_CURRENT_SOURCE_DIR}/core/*.cpp
        ${CMAKE_CURRENT_SOURCE_DIR}/jni/*.cpp
        ${CMAKE_CURRENT_SOURCE_DIR}/proto/generated/*.pb.cc
)

# 编译SO
add_library(nativesdk SHARED ${ALL_SRC})

# 头文件&编译宏
target_include_directories(nativesdk PRIVATE
        ${CMAKE_CURRENT_SOURCE_DIR}
        ${CMAKE_CURRENT_SOURCE_DIR}/proto/generated
        ${abseil-cpp_SOURCE_DIR}
        ${protobuf_SOURCE_DIR}
        ${UTF8_RANGE_SRC_DIR}
)
target_compile_definitions(nativesdk PRIVATE
        PROTOBUF_USE_LITE_RUNTIME
        GOOGLE_PROTOBUF_NO_RTTI
        PROTOBUF_DISABLE_JSON=1
)

# 链接
target_link_libraries(nativesdk PRIVATE
        absl::base absl::strings absl::hash absl::synchronization absl::time absl::status
        protobuf::libprotobuf-lite
        utf8_range
        log z atomic m
)