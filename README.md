# LineageOS 16.0 device tree for Nubia Z9 Max (NX513J)

Nubia Z9 Max(NX513J, msm8939)용 LineageOS 16.0(Android 9) 디바이스 트리입니다.
Bauuuuu의 [android_device_nubia_nx512j](https://github.com/Bauuuuu/android_device_nubia_nx512j)(NX512J용)를 바탕으로, 실제 NX513J(중국판, 순정 NX513J_7.12)에서 작동하도록 고쳤습니다.
LineageOS 15.1은 `lineage-15.1` 브랜치를 보세요.

이 `los16-gsi-enable` 브랜치는 `lineage-16.0`에 **진짜 vendor 파티션과 Android 9 GSI 지원**을 더한 것입니다. 같은 vendor로 LineageOS 16.0과 GSI(phh AOSP 9) 둘 다 부팅합니다.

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
| WiFi | ✅ | 인터넷 연결 확인, prima 모듈 |
| 블루투스 | ✅ | 켜짐 확인, 페어링 미검증 |
| 카메라 (전·후면) | ✅ | 순정 NX513J 카메라 스택(HAL1), binderized provider |
| 동영상 녹화 / 하드웨어 코덱 | ✅ | 1080p 녹화·재생, 모뎀 파티션의 venus 펌웨어 사용 |
| GApps | ✅ | Open GApps 9.0 pico |
| NFC | ❌ | NX513J에는 NFC 칩이 없음 (NX512J 전용) |
| 소리 | ✅ | 스피커 재생 |
| 센서 | ✅ | 14개 (순정 HAL + 레거시 호환 패치) |
| 손전등 | ❓ | 미검증 |
| GPS | ✅ | 실외 측위 확인. 보조 데이터(XTRA/SUPL)가 없어 첫 측위는 10~15분 걸림 |
| 셀룰러 | ❓ | 미검증 |

SELinux는 permissive입니다. 부팅할 때마다 시계가 초기화되는 문제가 있습니다.

## 파티션 (리파티션 필요)

순정 system 파티션(1.62GB)은 Android 9 + GApps에 모자라서, **userdata 앞쪽 3GB를 새 system 파티션으로 씁니다.**
이 트리로 빌드한 ROM은 리파티션한 기기에서만 설치됩니다.

| 파티션 | 순정 | 리파티션 후 |
|---|---|---|
| system | p22, 1.62GB | **p31, 3GB** (userdata 앞부분) |
| vendor | 없음 | p22, 1.62GB (원래 system 자리) |
| cache | p23, 256MB | p23, 256MB |
| userdata | p30, 26.9GB | p30, 23.9GB |

persist, modem 등 다른 파티션은 건드리지 않고 GPT 항목만 바꿉니다.
`tools/repartition/make-zips.sh`로 리파티션용 zip과 순정 복원용 zip(TWRP용)을 만들어 쓰면 됩니다. zip은 현재 레이아웃을 확인하고, 모르는 레이아웃이면 아무것도 바꾸지 않습니다. 둘 다 **내부저장소를 지웁니다.**

1. zip을 TWRP에서 설치 (파티션 테이블 변경)
2. 리커버리로 재부팅
3. 같은 zip을 다시 설치 (userdata, cache 포맷)
4. ROM 설치

## 빌드 방법

### 1. 소스

LineageOS 16.0 소스를 받은 뒤 `.repo/local_manifests/nx513j.xml`을 추가합니다.

```xml
<?xml version="1.0" encoding="UTF-8"?>
<manifest>
  <remote name="gh" fetch="https://github.com/" />
  <project path="device/nubia/nx513j" name="lq0920084/android_device_nubia_nx513j" remote="gh" revision="los16-gsi-enable" />
  <project path="kernel/nubia/msm8939" name="lq0920084/NX512J_kernel" remote="gh" revision="los16-gsi-enable" />
  <project path="device/qcom/common" name="LineageOS/android_device_qcom_common" remote="gh" revision="lineage-16.0" />
  <project path="external/sony/boringssl-compat" name="LineageOS/android_external_sony_boringssl-compat" remote="gh" revision="lineage-16.0" />
</manifest>
```

### 2. 패치

```bash
git -C system/core am ../../device/nubia/nx513j/patches/system_core-*.patch
git -C hardware/interfaces am ../../device/nubia/nx513j/patches/hardware_interfaces-*.patch
git -C frameworks/base am ../../device/nubia/nx513j/patches/frameworks_base-*.patch
git -C frameworks/hardware/interfaces am ../../../device/nubia/nx513j/patches/frameworks_hardware_interfaces-*.patch
git -C build/make am ../../device/nubia/nx513j/patches/build_make-*.patch
git -C hardware/lineage/interfaces am ../../../device/nubia/nx513j/patches/hardware_lineage_interfaces-*.patch
git -C hardware/qcom/display-caf/msm8916 am ../../../../device/nubia/nx513j/patches/hardware_qcom_display-caf_msm8916-*.patch
```

| 패치 | 이유 |
|---|---|
| `system_core` | 3.10 커널에는 `mmap_rnd_bits`가 없어 init이 부팅을 중단함 |
| `hardware_interfaces` | 순정 센서 HAL(버전 0)을 만나면 system_server가 죽어 부팅 루프에 빠짐. 센서 서비스가 입력 장치를 읽도록 `input` 그룹 추가 |
| `frameworks_hardware_interfaces` | libsensorndkbridge가 스레드마다 looper를 쓰도록 (공유하면 카메라 데몬이 멈춤) |
| `build_make` | vendor가 compatibility.zip 검사를 건너뛸 수 있게 |
| `hardware_lineage_interfaces` | 순정 HAL1의 옛 녹화 메타데이터를 HIDL로 넘김 (별도 프로세스 provider에서 녹화) |
| `hardware_qcom_display-caf_msm8916` | gralloc/hwc를 system 전용 라이브러리 없이 빌드 (GSI의 VNDK 제한) |
| `frameworks_base` | 설정 앱 화면을 회전하면 액션바 예외로 튕김 |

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

결과물: `out/target/product/nx513j/lineage-16.0-*-UNOFFICIAL-nx513j.zip`

### 5. 설치

vendor 파티션을 아는 TWRP([android_device_nubia_nx513j-twrp](https://github.com/lq0920084/android_device_nubia_nx513j-twrp) `los16-gsi-enable` 브랜치)에서, 위의 리파티션을 마친 뒤 설치합니다.
첫 부팅은 앱 최적화 때문에 몇 분 걸립니다.

### 6. GSI 설치

LineageOS 16.0을 한 번 설치해서 boot와 vendor 파티션을 채운 뒤, TWRP에서 GSI system 이미지를 system(p31)에 씁니다.
phh AOSP 9 v123 arm64 **A-only**(`system-arm64-aonly-*.img`)로 확인했습니다. data를 지우고 부팅하세요.

GSI에서 확인한 기능: 화면(GPU 가속), 화면 끄고 켜기, 센서 14개, 밝기, WiFi, 블루투스, 전·후면 카메라와 1080p 녹화, 소리, GPS. 셀룰러는 미검증입니다.
부팅할 때 "기기 내부에 문제가 발생했습니다" 창이 뜨는 것은 system과 vendor의 빌드 정보가 달라서 나오는 정상 경고입니다.

## GSI 지원을 위해 바꾼 점

- **vendor 파티션:** 순정 블롭과 HAL을 `/vendor`에 넣고 커널 DT에서 `/vendor`를 early mount합니다.
- **화면:** gralloc/memalloc/hwc를 libqdutils·libmedia·libhwui 없이 빌드(`TARGET_DISPLAY_NO_SYSTEM_LIBS`). sphal 네임스페이스의 Adreno 드라이버가 찾는 libui 등은 `vndk-compat/`로 `/vendor`에 복사합니다.
- **조명·센서·카메라:** GSI의 system_server는 passthrough HAL을 열지 않으므로 별도 서비스(binderized)로 바꿨습니다.
- **shim:** `libsensndk`(카메라 stats 모듈이 쓰던 libandroid 센서 API), `librilsh`(QMI RIL이 쓰던 AudioSystem 함수), vendor `libcamera_client`(CameraParameters만).
- **블롭:** `libmmcamera2_stats_modules.so`, `libril-qc-qmi-1.so`의 의존성 이름을 같은 길이로 바꿨습니다(vendor 저장소).

## 원본 트리에서 바꾼 점

- **기기 이름:** nx512j → nx513j
- **커널:** 이 기기에서 검증한 [NX512J_kernel](https://github.com/lq0920084/NX512J_kernel) `los16-nx513j`(3.10.49)를 씁니다. 15.1 커널에 더해 Android 9용으로 다음을 넣었습니다.
  - sdcardfs와 그에 필요한 VFS 패치 (Android 9의 sdcard 데몬은 sdcardfs만 지원)
  - ambient capabilities (init이 서비스에 권한을 넘길 때 필요, 없으면 wpa_supplicant가 소켓을 못 엶)
  - binder: 장치를 연 스레드 대신 프로세스 대표 스레드를 기억 (앱에서 코덱 공유 메모리 할당이 실패하던 문제)
  - ipv4: 라우팅 규칙 조회에 loopback을 입력 인터페이스로 사용 (WiFi가 "인터넷 연결 없음"이던 문제)
  - Android 9 빌드용 uapi 헤더 (`O_TMPFILE`, 32비트 `__BITS_PER_LONG`, rmnet)
- **화면:** Android 9에 필수인 composer HAL 서비스 추가. 영상 디코더가 쓰는 gralloc 비공개 플래그를 허용 (`TARGET_ADDITIONAL_GRALLOC_10_USAGE_BITS`)
- **USB/adb:** `sys.usb.ffs.aio_compat=1`
- **WiFi:** Android 9의 HIDL wpa_supplicant 서비스. WCNSS가 준비되면 root 스크립트(`init.nx513j.wlan.sh`)가 설정 파일을 준비하고 `wlan.ko`를 올립니다.
- **블루투스:** 주소가 없으면 무작위 주소를 만들어 저장(`init.nx513j.bt.sh`). SMD 전송이라 펌웨어 다운로드를 건너뛰고, Android 9의 `vendor.*` 속성 이름을 씁니다.
- **카메라:** 순정 카메라 스택을 provider `legacy/0`으로 씁니다. 순정 블롭이 찾는 `libskia.so`는 스텁으로 대신합니다.
- **NFC:** NX513J에는 칩이 없어서 뺐습니다 (`TARGET_HAS_NFC`로 다시 켤 수 있음).
- **센서:** 원본의 소스 센서 HAL 대신 순정 HAL과 `akmd09911`을 씁니다.
- **sdclang:** LineageOS 매니페스트에 없어서 껐습니다.

## 크레딧

- [Bauuuuu](https://github.com/Bauuuuu): NX512J/NX513J 디바이스 트리, msm8939 커널
- The CyanogenMod / LineageOS Project
