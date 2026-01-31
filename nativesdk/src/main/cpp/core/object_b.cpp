#include "object_b.h"
#include "common.pb.h"
#include "business.pb.h"
#include <stdexcept>
#include <random>

std::string ObjectB::callMethod(const std::string& requestBytes) {
    try {
        CommonRequest commonRequest;
        if (!commonRequest.ParseFromString(requestBytes)) {
            return buildErrorResponse(PB_PARSE_ERROR, "解析CommonRequest失败");
        }

        std::string methodName = commonRequest.method_name();
        std::string paramData = commonRequest.param_data();

        if (methodName == "getUserInfo") {
            GetUserInfoRequest request;
            if (!request.ParseFromString(paramData)) {
                return buildErrorResponse(PB_PARSE_ERROR, "解析GetUserInfoRequest失败");
            }
            return getUserInfo(request);
        } else if (methodName == "checkPermission") {
            CheckPermissionRequest request;
            if (!request.ParseFromString(paramData)) {
                return buildErrorResponse(PB_PARSE_ERROR, "解析CheckPermissionRequest失败");
            }
            return checkPermission(request);
        } else {
            return buildErrorResponse(METHOD_NOT_SUPPORT, "不支持的方法：" + methodName);
        }
    } catch (const std::exception& e) {
        return buildErrorResponse(BUSINESS_ERROR, "业务异常：" + std::string(e.what()));
    } catch (...) {
        return buildErrorResponse(BUSINESS_ERROR, "未知异常");
    }
}

std::string ObjectB::getUserInfo(const GetUserInfoRequest& request) {
    std::string userId = request.user_id();

    UserInfo userInfo;
    userInfo.set_id(userId);
    userInfo.set_name("用户_" + userId);

    std::random_device rd;
    std::mt19937 gen(rd());
    std::uniform_int_distribution<> dis(20, 30);
    userInfo.set_age(dis(gen));

    auto* extra = userInfo.mutable_extra();
    extra->insert({"device", "Android"});
    extra->insert({"sdk_version", "1.0.0"});

    CommonResponse response;
    auto* error = response.mutable_error();
    error->set_code(SUCCESS);
    error->set_msg("success");
    error->set_request_id(std::to_string(time(nullptr)) + "_" + std::to_string(rand() % 1000));

    response.set_data(userInfo.SerializeAsString());
    response.set_data_type("UserInfo");

    return response.SerializeAsString();
}

std::string ObjectB::checkPermission(const CheckPermissionRequest& request) {
    std::string permission = request.permission();
    bool isAllowed = (permission == "android.permission.READ_EXTERNAL_STORAGE");

    CommonResponse response;
    auto* error = response.mutable_error();
    error->set_code(SUCCESS);
    error->set_msg("success");
    error->set_request_id(std::to_string(time(nullptr)) + "_" + std::to_string(rand() % 1000));

    CheckPermissionResponse data;
    data.set_is_allowed(isAllowed);
    response.set_data(data.SerializeAsString());
    response.set_data_type("CheckPermissionResponse");

    return response.SerializeAsString();
}