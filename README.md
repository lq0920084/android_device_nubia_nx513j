# LineageOS 14.1 device tree for Nubia Z9 Max (NX513J)

Nubia Z9 Max(NX513J, msm8939)용 LineageOS 14.1(Android 7.1.2) 디바이스 트리입니다.
Bauuuuu의 [android_device_nubia_nx512j](https://github.com/Bauuuuu/android_device_nubia_nx512j) `cm-14.1-nx513j` 브랜치를 바탕으로, 실제 NX513J(중국판, 순정 NX513J_7.12)에서 작동하도록 고쳤습니다.

| 항목 | 내용 |
|---:|:---|
| SoC | Qualcomm MSM8939 Snapdragon 615 (Cortex-A53 4+4) |
| GPU | Adreno 405 |
| 화면 | 1080x1920 |
| 후면 카메라 | 13MP (IMX214) |
| 전면 카메라 | 8MP (IMX219) |
| 순정 펌웨어 | NX513J_7.12 (Android 5.1.1) |

## 작동 현황

2026-12-06 기준, 실제 기기에서 확인한 결과입니다.

| 기능 | 상태 | 비고 |
|---|:---:|---|
| 부팅 | ✅ | 첫 부팅 약 4분(dex2oat), 이후 약 1분 |
| WiFi | ✅ | prima 모듈(`wlan.ko`) |
| 카메라 (전·후면) | ✅ | 순정 NX513J 카메라 스택 |
| 손전등 | ✅ | SystemUI 패치 필요 (아래 참고) |
| 센서 (나침반 포함) | ✅ | 순정 `sensors.msm8916.so`, `akmd09911` |
| GPS | ✅ | |
| 미디어 서비스 | ✅ | 커널 seccomp 백포트 |
| Google 앱 | ✅ | OpenGApps arm64 7.1 pico 설치 확인 |
| 소리, 블루투스, 동영상 녹화, 셀룰러 | ❓ | 미검증 |

알려진 사항:

- SELinux는 permissive입니다.
- 부팅 직후 순정 카메라 데몬(`mm-qcamera-daemon`)이 한 번 멈췄다가 재시작합니다. 첫 카메라 세션을 닫을 때 stats 모듈의 `gyro_port_deinit`이 멈추기 때문입니다. 카메라 사용에는 영향이 없고, 손전등은 SystemUI 패치로 해결합니다.

## 빌드 방법

### 1. 소스

LineageOS 14.1 (`cm-14.1`) 소스를 받은 뒤 `.repo/local_manifests/nx513j.xml`을 추가합니다.

```xml
<?xml version="1.0" encoding="UTF-8"?>
<manifest>
  <remote name="gh" fetch="https://github.com/" />
  <project path="device/nubia/nx513j" name="lq0920084/android_device_nubia_nx513j" remote="gh" revision="lineage-14.1" />
  <project path="kernel/nubia/msm8939" name="lq0920084/NX512J_kernel" remote="gh" revision="los14-nx513j" />
  <project path="device/qcom/common" name="LineageOS/android_device_qcom_common" remote="gh" revision="cm-14.1" />
  <project path="external/stlport" name="LineageOS/android_external_stlport" remote="gh" revision="cm-14.1" />
  <project path="external/sony/boringssl-compat" name="LineageOS/android_external_sony_boringssl-compat" remote="gh" revision="cm-14.1" />
</manifest>
```

```bash
repo sync -c -j8
# webview 등 LFS 파일이 포인터로만 받아졌다면
(cd external/chromium-webview/prebuilt/arm64 && git lfs pull)   # arm, x86, x86_64도 동일
```

### 2. 패치

```bash
git -C frameworks/base am ../../device/nubia/nx513j/patches/frameworks_base-SystemUI-retry-flashlight-init.patch
```

부팅 중 카메라 데몬이 잠깐 응답하지 않을 때 SystemUI가 손전등 초기화를 다시 시도하게 합니다. 없으면 손전등 타일이 작동하지 않습니다.

### 3. 벤더 블롭

`vendor/nubia/nx513j`가 필요합니다. 블롭은 이 저장소에 포함되어 있지 않습니다.
카메라와 센서는 순정 NX513J_7.12 블롭을 써야 합니다. Bauuuuu의 cm-14.1 카메라 블롭은 imx234/imx179용이라 이 기기의 센서를 찾지 못합니다.

### 4. 빌드

Ubuntu 16.04 + OpenJDK 8 환경(Docker 권장)에서 빌드합니다.

```bash
export USER=$(whoami)
export ANDROID_JACK_VM_ARGS="-Xmx8g -Dfile.encoding=UTF-8 -XX:+TieredCompilation"
source build/envsetup.sh
lunch lineage_nx513j-userdebug
make -j$(nproc) bacon
```

Jack 서버가 "SSL error"로 시작하지 않으면, 최신 OpenJDK 8이 TLSv1을 막은 것입니다. TLSv1을 허용하는 보안 설정 파일을 만들어 `JAVA_TOOL_OPTIONS="-Djava.security.properties=<파일>"`로 지정하세요. 파일 내용 예:

```
jdk.tls.disabledAlgorithms=SSLv3, RC4, DES, MD5withRSA, DH keySize < 1024, EC keySize < 224, 3DES_EDE_CBC, anon, NULL
```

결과물: `out/target/product/nx513j/lineage-14.1-*-UNOFFICIAL-nx513j.zip`

### 5. 설치

기기를 `NX513J`로 인식하는 TWRP([android_device_nubia_nx513j-twrp](https://github.com/lq0920084/android_device_nubia_nx513j-twrp))에서 설치합니다. 다른 롬에서 넘어올 때는 data를 초기화하세요.

## 원본 트리에서 바꾼 점

- **커널:**
  - Bauuuuu의 nx513j 커널(3.10.107)은 이 기기에서 로그도 남기지 못하고 부팅 초기에 리셋됩니다.
  - 그래서 이 기기에서 검증한 [NX512J_kernel](https://github.com/lq0920084/NX512J_kernel) `los14-nx513j`(3.10.49)를 씁니다. SELinux policydb 30과 seccomp를 백포트했습니다.
  - 이 커널은 WiFi가 모듈 방식이라 `/system/lib/modules/wlan.ko`가 함께 설치됩니다.
- **파티션 크기:** 실제 NX513J 값으로 고쳤습니다 (boot/recovery 32MB, system 1.6GB).
- **sdclang:** LineageOS 14.1 매니페스트에 없어서 껐습니다.
- **센서:** 원본은 소스 센서 HAL을 요구하지만 트리에 없습니다. 순정 HAL을 벤더에서 씁니다.
- **카메라:**
  - HAL을 `camera.msm8916.so` 이름으로 설치합니다. 원본은 없는 래퍼를 전제로 `camera.vendor.msm8916.so`로 설치합니다.
  - `libmmqjpeg_codec`에 `libboringssl-compat` 심을 추가했습니다.

## 크레딧

- [Bauuuuu](https://github.com/Bauuuuu): NX512J/NX513J 디바이스 트리, msm8939 커널
- The CyanogenMod / LineageOS Project
