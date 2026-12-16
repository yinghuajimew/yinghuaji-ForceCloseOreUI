add_rules("mode.debug", "mode.release")

add_repositories("liteldev-repo https://github.com/LiteLDev/xmake-repo.git")
if is_plat("windows") then
    add_requires("detours v4.0.1-xmake.1")
elseif is_plat("android") then   
    add_requires("preloader_android 0.1.18")
end
add_requires("nlohmann_json v3.11.3")

target("ForceCloseOreUI")
    set_kind("shared")
    add_files("src/**.cpp")
    add_includedirs("src")
    set_languages("c++20")
    set_strip("all")
    add_linkdirs("lib")
    add_packages("nlohmann_json")
    if is_plat("windows") then
        add_packages("detours")
        remove_files("src/api/memory/android/**.cpp","src/api/memory/android/**.h")
        add_cxflags("/utf-8", "/EHa")
        add_syslinks("Shell32")
    elseif is_plat("android") then
        remove_files("src/api/memory/win/**.cpp","src/api/memory/win/**.h")
        -- z: mc_version.h 解压 APK 里的 AndroidManifest.xml（libz 在 NDK sysroot 里）
        -- -fno-omit-frame-pointer: 崩溃回溯靠 x29 链，-O3 默认会省掉
        add_cxflags("-O3", "-fno-omit-frame-pointer")
        add_syslinks("z")
        add_packages("preloader_android")
        add_cxxflags("-DLLVM_TARGETS_TO_BUILD=\"ARM;AArch64;BPF\"")
        -- 16KB 页对齐。Android 15+ / 天玑 9400+ 的设备页大小是 16384，
        -- NDK r26 默认仍按 4KB 对齐产出 LOAD 段，加载器会因此拒绝该 so，
        -- 即使能加载，地址计算也可能错位。独立版一直带着这个参数，
        -- 依赖版漏了 —— 这是两者最关键的差异之一。
        -- 必须用 add_shflags：xmake 对 shared 目标走 clang++ 链接，
        -- 只有 shflags 会真正进到链接命令行，add_ldflags 会被丢掉。
        add_shflags("-Wl,-z,max-page-size=16384")
    end
