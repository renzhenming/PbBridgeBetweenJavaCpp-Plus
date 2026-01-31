#include "object_a.h"
#include "../proto/generated/common.pb.h"
#include "../proto/generated/business.pb.h"
#include <stdexcept>

std::string ObjectA::callMethod(const std::string& requestBytes) {
    try {
        CommonRequest commonRequest;
        if (!commonRequest.ParseFromString(requestBytes)) {
            return buildErrorResponse(PB_PARSE_ERROR, "解析CommonRequest失败");
        }

        std::string methodName = commonRequest.method_name();
        std::string paramData = commonRequest.param_data();

        if (methodName == "calculate") {
            CalculateRequest request;
            if (!request.ParseFromString(paramData)) {
                return buildErrorResponse(PB_PARSE_ERROR, "解析CalculateRequest失败");
            }
            return calculate(request);
        } else if (methodName == "doSomething") {
            DoSomethingRequest request;
            if (!request.ParseFromString(paramData)) {
                return buildErrorResponse(PB_PARSE_ERROR, "解析DoSomethingRequest失败");
            }
            return doSomething(request);
        } else {
            return buildErrorResponse(METHOD_NOT_SUPPORT, "不支持的方法：" + methodName);
        }
    } catch (const std::exception& e) {
        return buildErrorResponse(BUSINESS_ERROR, "业务异常：" + std::string(e.what()));
    } catch (...) {
        return buildErrorResponse(BUSINESS_ERROR, "未知异常");
    }
}

std::string ObjectA::calculate(const CalculateRequest& request) {
    int a = request.a();
    int b = request.b();
    bool isAdd = request.is_add();
    int result = isAdd ? (a + b) : (a - b);

    CommonResponse response;
    auto* error = response.mutable_error();
    error->set_code(SUCCESS);
    error->set_msg("success");
    error->set_request_id(std::to_string(time(nullptr)) + "_" + std::to_string(rand() % 1000));

    CalculateResponse data;
    data.set_result(result);
    response.set_data(data.SerializeAsString());
    response.set_data_type("CalculateResponse");

    return response.SerializeAsString();
}

std::string ObjectA::doSomething(const DoSomethingRequest& request) {
    std::string input = request.input();
    std::string result = "ObjectA处理结果：" + input;

    CommonResponse response;
    auto* error = response.mutable_error();
    error->set_code(SUCCESS);
    error->set_msg("success");
    error->set_request_id(std::to_string(time(nullptr)) + "_" + std::to_string(rand() % 1000));

    DoSomethingResponse data;
    data.set_result(result);
    response.set_data(data.SerializeAsString());
    response.set_data_type("DoSomethingResponse");

    return response.SerializeAsString();
}