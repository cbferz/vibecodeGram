#include <jni.h>

#include "native_core.hpp"

extern "C" JNIEXPORT jstring JNICALL
Java_com_vibecodegram_NativeBridge_engineInfo(JNIEnv* env, jobject) {
    const std::string info = vibecodegram::core::engine_info();
    return env->NewStringUTF(info.c_str());
}
