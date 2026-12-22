<img src="Artwork/StayLit.png" alt="StayLit app icon" width="128" height="128">

# StayLit

[한국어](#한국어)

StayLit is a macOS menu bar app that keeps your display on. While it is on, the display does not turn off from idling, so idling does not lead to the screen saver or the automatic lock. While it is off, your system settings apply as usual.

## Build and install

Build StayLit on macOS 13 or later with the Xcode Command Line Tools installed.

```sh
./build.sh
```

Quit any running copy of StayLit, drag `build/StayLit.app` to your Applications folder in Finder, and choose **Replace** if prompted. Open StayLit from that folder. Run the tests with `./test.sh`. The icons are drawn by code; `./scripts/make-icons.sh` regenerates them.

The build is ad hoc signed and **not notarized**. It needs no developer account, but a copy downloaded from elsewhere may be blocked by Gatekeeper, so build it yourself.

## Use

- **Click** the menu bar icon to turn StayLit on or off. An outlined display means off; a lit display with a sun means on.
- **Right-click** or **Control-click** to see the current state, the toggle, **Launch at Login**, and **Quit**.
- StayLit always starts off, including after a login launch.
- **Launch at Login** is off until you choose it. If macOS asks for approval, the item says so and opens Login Items in System Settings.

If you do not see the icon, your menu bar may be full. Click the `«` button that shows hidden menu bar items, then Command-drag StayLit to a visible position.

The interface is in Korean when Korean is your preferred language, and in English otherwise.

## How it works

While on, StayLit holds one IOKit power assertion, `PreventUserIdleDisplaySleep`. It releases it when you turn it off or quit, and macOS drops it if the process dies. You can see it with `pmset -g assertions`.

It does not change Energy, Lock Screen, password, or security settings, does not simulate input, needs no administrator rights or privacy permissions, and has no network access or telemetry. If the assertion cannot be created, StayLit stays off and shows the error.

## Limits

StayLit only prevents *idle* display sleep. These still apply:

- Closing the lid.
- Locking the screen yourself, including with a keyboard shortcut or hot corner.
- **Sleep** in the Apple menu, the power button, and low battery.
- Policies from a device management (MDM) profile may still lock the Mac.

The screen saver and automatic lock follow from the display not idling. This has not been verified by waiting out an idle timeout.

## License

[MIT](LICENSE) © 2026 sqncs studio LLC

---

## 한국어

StayLit은 화면이 꺼지지 않게 해 주는 macOS 메뉴 막대 앱입니다. 켜져 있는 동안에는 사용하지 않아도 화면이 꺼지지 않으므로, 유휴 상태 때문에 화면 보호기가 시작되거나 자동으로 잠기지 않습니다. 끄면 원래 시스템 설정이 그대로 적용됩니다.

### 빌드와 설치

macOS 13 이상에서 Xcode Command Line Tools를 설치한 뒤 빌드합니다.

```sh
./build.sh
```

실행 중인 StayLit을 종료하고, Finder에서 `build/StayLit.app`을 응용 프로그램 폴더로 끌어다 놓습니다. 이미 있으면 **대치**를 선택한 뒤 그 폴더에서 실행합니다. 테스트는 `./test.sh`, 아이콘 다시 만들기는 `./scripts/make-icons.sh`입니다.

빌드는 ad hoc 서명이며 **공증(notarization)되지 않았습니다**. 개발자 계정은 필요 없지만, 다른 곳에서 내려받은 사본은 Gatekeeper가 막을 수 있으니 직접 빌드하세요.

### 사용법

- 메뉴 막대 아이콘을 **클릭**하면 켜고 끕니다. 테두리만 있는 화면은 꺼짐, 해가 있는 밝은 화면은 켜짐입니다.
- **오른쪽 클릭**이나 **Control-클릭**을 하면 현재 상태, 켜기/끄기, **로그인 시 자동 실행**, **종료**가 나옵니다.
- 로그인할 때 자동으로 실행된 경우를 포함해, 항상 꺼진 상태로 시작합니다.
- **로그인 시 자동 실행**은 직접 선택하기 전까지 꺼져 있습니다. macOS의 허용이 필요하면 메뉴에 표시되며, 항목을 누르면 시스템 설정의 로그인 항목이 열립니다.

아이콘이 보이지 않으면 메뉴 막대가 가득 찬 것일 수 있습니다. 가려진 메뉴 막대 항목을 보는 `«` 버튼을 누른 뒤, StayLit을 Command-드래그해 보이는 위치로 옮기세요.

선호 언어가 한국어이면 한국어로, 그 밖에는 영어로 표시됩니다.

### 작동 방식

켜져 있는 동안 IOKit 전원 assertion `PreventUserIdleDisplaySleep` 하나를 유지합니다. 끄거나 종료하면 해제하며, 프로세스가 비정상 종료되면 macOS가 없앱니다. `pmset -g assertions`로 확인할 수 있습니다.

에너지, 잠금 화면, 암호, 보안 설정을 바꾸지 않고, 입력을 흉내 내지 않으며, 관리자 권한이나 개인정보 보호 권한이 필요 없고, 네트워크 접속과 원격 수집이 없습니다. assertion을 만들지 못하면 꺼짐 상태를 유지하고 오류를 표시합니다.

### 한계

StayLit은 *유휴 상태*로 화면이 꺼지는 것만 막습니다. 다음은 그대로 적용됩니다.

- 노트북 덮개 닫기
- 직접 화면 잠그기(단축키, 핫 코너 포함)
- Apple 메뉴의 **잠자기**, 전원 버튼, 배터리 부족
- 기기 관리(MDM) 프로파일의 정책에 따른 잠금

화면 보호기와 자동 잠금이 시작되지 않는 것은 화면이 유휴 상태로 꺼지지 않는 데 따른 것이며, 실제 유휴 시간이 지날 때까지 기다려 확인하지는 않았습니다.

### 라이선스

[MIT](LICENSE) © 2026 sqncs studio LLC
