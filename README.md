# LineageOS 15.1 device tree for Nubia Z9 Max (NX513J)

Nubia Z9 Max(NX513J, msm8939)용 LineageOS 15.1(Android 8.1) 디바이스 트리입니다.
Bauuuuu의 [android_device_nubia_nx512j](https://github.com/Bauuuuu/android_device_nubia_nx512j) `lineage-15.1` 브랜치(NX512J용)를 바탕으로, 실제 NX513J(중국판, 순정 NX513J_7.12)에서 작동하도록 고쳤습니다.

| 항목 | 내용 |
|---:|:---|
| SoC | Qualcomm MSM8939 Snapdragon 615 (Cortex-A53 4+4) |
| GPU | Adreno 405 (Vulkan 미지원) |
| 화면 | 1080x1920 |
| 후면 카메라 | 13MP (IMX214) |
| 전면 카메라 | 8MP (IMX219) |
| 순정 펌웨어 | NX513J_7.12 (Android 5.1.1) |

## 작동 현황

2026-12-07 기준, 실제 기기에서 확인한 결과입니다.

| 기능 | 상태 | 비고 |
|---|:---:|---|
| 부팅 | ✅ | |
| WiFi | ✅ | 2.4/5GHz, prima 모듈 |
| 블루투스 | ✅ | |
| 소리 | ✅ | |
| 카메라 (전·후면) | ✅ | 순정 NX513J 카메라 스택 |
| 동영상 녹화 / 하드웨어 코덱 | ✅ | 모뎀 파티션의 venus 펌웨어 사용 |
| 손전등 | ✅ | |
| 센서 (나침반 포함) | ✅ | 순정 HAL + 레거시 호환 패치 |
| GPS | ❓ | HAL 동작, 위성 수신 미검증 |
| 셀룰러 | ❓ | 미검증 |

SELinux는 permissive입니다.

## 빌드 방법

### 1. 소스

LineageOS 15.1 소스를 받은 뒤 `.repo/local_manifests/nx513j.xml`을 추가합니다.

```xml
<?xml version="1.0" encoding="UTF-8"?>
<manifest>
  <remote name="gh" fetch="https://github.com/" />
  <project path="device/nubia/nx513j" name="lq0920084/android_device_nubia_nx513j" remote="gh" revision="lineage-15.1" />
  <project path="kernel/nubia/msm8939" name="lq0920084/NX512J_kernel" remote="gh" revision="los15-nx513j" />
  <project path="device/qcom/common" name="LineageOS/android_device_qcom_common" remote="gh" revision="lineage-15.1" />
  <project path="external/sony/boringssl-compat" name="LineageOS/android_external_sony_boringssl-compat" remote="gh" revision="lineage-15.1" />
</manifest>
```

### 2. 패치

```bash
git -C system/core am ../../device/nubia/nx513j/patches/system_core-*.patch
git -C hardware/interfaces am ../../device/nubia/nx513j/patches/hardware_interfaces-*.patch
git -C frameworks/base am ../../device/nubia/nx513j/patches/frameworks_base-*.patch
```

| 패치 | 이유 |
|---|---|
| `system_core` | 3.10 커널에는 `mmap_rnd_bits`가 없어 init이 부팅을 중단함 |
| `hardware_interfaces` | 순정 센서 HAL(버전 0)을 만나면 system_server가 죽어 부팅 루프에 빠짐 |
| `frameworks_base` | 설정 앱 화면을 회전하면 액션바 예외로 튕김 (AOSP 8.1 버그) |

### 3. 벤더 블롭

`vendor/nubia/nx513j`가 필요합니다. 블롭은 이 저장소에 포함되어 있지 않습니다.
카메라와 센서는 순정 NX513J_7.12 블롭을 써야 합니다.
venus(영상 코덱) 펌웨어는 시스템에 넣지 마세요. 기기 모뎀 파티션(`/firmware/image`)의 것만 TZ 인증을 통과합니다.

### 4. 빌드

Ubuntu 16.04 + OpenJDK 8 환경(Docker 권장)에서 빌드합니다.

```bash
source build/envsetup.sh
lunch lineage_nx513j-userdebug
make -j$(nproc) bacon
```

결과물: `out/target/product/nx513j/lineage-15.1-*-UNOFFICIAL-nx513j.zip`

### 5. 설치

기기를 `NX513J`로 인식하는 TWRP([android_device_nubia_nx513j-twrp](https://github.com/lq0920084/android_device_nubia_nx513j-twrp))에서 설치합니다. 다른 버전에서 넘어올 때는 data를 초기화하세요.

## 원본 트리에서 바꾼 점

- **기기 이름:** nx512j → nx513j, 파티션 크기를 실제 NX513J 값으로 수정
- **커널:** 이 기기에서 검증한 [NX512J_kernel](https://github.com/lq0920084/NX512J_kernel) `los15-nx513j`(3.10.49)를 씁니다. LineageOS 14.1 커널에 더해 다음을 고쳤습니다.
  - binder 장치(`binder`, `hwbinder`, `vndbinder`)와 Oreo 오디오 HAL용 uapi 헤더
  - `prctl(PR_SET_VMA_ANON_NAME)`이 범위 끝을 잘못 넘겨 vma가 겹치던 버그 (링커 CFI 섀도에서 커널 BUG)
  - nl80211의 CAF 키 관리 오프로드 속성이 업스트림 `SOCKET_OWNER` 등과 번호가 겹쳐 WiFi 연결이 `-ERANGE`로 실패하던 문제
- **WiFi:** Oreo WiFi HAL은 모듈을 올릴 권한이 없어서, WCNSS가 준비되면 root 스크립트(`init.nx513j.wlan.sh`)가 `wlan.ko`를 올립니다.
- **센서:** 원본의 소스 센서 HAL 대신 순정 HAL과 `akmd09911`을 씁니다.
- **카메라:** 순정 카메라 스택을 쓰고, CPP 펌웨어를 `/system/vendor/firmware`에 설치합니다.
- **sdclang:** LineageOS 15.1 매니페스트에 없어서 껐습니다.

## 크레딧

- [Bauuuuu](https://github.com/Bauuuuu): NX512J/NX513J 디바이스 트리, msm8939 커널
- The CyanogenMod / LineageOS Project
