#include "native_object_manager.h"

NativeObjectManager& NativeObjectManager::getInstance() {
    static NativeObjectManager instance;
    return instance;
}

jlong NativeObjectManager::addObject(std::unique_ptr<INativeBase> obj) {
    std::lock_guard<std::mutex> lock(mutex_);
    if (!obj) return 0;
    jlong ptrId = next_ptr_id_++;
    objects_[ptrId] = std::move(obj);
    return ptrId;
}

INativeBase* NativeObjectManager::getObject(jlong ptrId) {
    std::lock_guard<std::mutex> lock(mutex_);
    auto it = objects_.find(ptrId);
    return (it != objects_.end()) ? it->second.get() : nullptr;
}

void NativeObjectManager::removeObject(jlong ptrId) {
    std::lock_guard<std::mutex> lock(mutex_);
    objects_.erase(ptrId);
}