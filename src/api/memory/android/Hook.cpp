#include "api/memory/Hook.h"
#include <mutex>
#include <set>
#include <type_traits>
#include <unordered_map>

#include "Memory.h"

#include <android/log.h>
#include <chrono>
#include <inttypes.h>

#include "pl/memory/Hook.hpp"
#include "pl/memory/Signature.hpp"

#define LOGI(...)                                                              \
  __android_log_print(ANDROID_LOG_INFO, "LeviLogger", __VA_ARGS__)

namespace memory {

int hook(FuncPtr target, FuncPtr detour, FuncPtr *originalFunc,
         HookPriority priority, bool) {
  return pl::memory::hook(target, detour, originalFunc,
                          static_cast<pl::memory::HookPriority>(priority));
}

bool unhook(FuncPtr target, FuncPtr detour, bool) {
  return pl::memory::unhook(target, detour);
}

FuncPtr resolveIdentifier(char const *identifier) {
  // 0.2.3 的签名是 resolveSignature(string_view, string_view)。
  // string_view 不持有内存，跨库调用不会牵扯分配器 —— 这点比 0.1.18
  // 那个 C 接口安全（它内部构造 std::vector<std::string>，与本库静态
  // 链接的 libc++ 不是同一个分配器，析构时就 abort）。
  if (identifier == nullptr) {
    return nullptr;
  }
  return reinterpret_cast<FuncPtr>(
      pl::memory::resolveSignature(identifier, "libminecraftpe.so"));
}

FuncPtr resolveIdentifier(std::initializer_list<const char *> identifiers) {
  for (const auto &identifier : identifiers) {
    FuncPtr result = resolveIdentifier(identifier);
    if (result != nullptr) {
      return result;
    }
  }
  return nullptr;
}

} // namespace memory