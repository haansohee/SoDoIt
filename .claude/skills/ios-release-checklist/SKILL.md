---
name: ios-release-checklist
description: "SoDoIt 릴리스 전 점검. '릴리스 준비', 'Archive 전 확인', '앱스토어 올리기 전에' 요청 시 트리거."
---

## 목적

Archive·제출 직전에 터지곤 하는 설정 문제를 사전에 잡는다.
각 항목은 실제로 한 번씩 겪은 문제에서 나왔다(PR #24 · #25 · #26).

## 절차

1. **앱 아이콘** — `SoDoIt/Assets.xcassets/AppIcon.appiconset/Contents.json`
   - iOS 18 tinted 모드는 알파 채널 기반이다. tinted 항목에 opaque 이미지를 연결하면
     단색 사각형으로 렌더링되므로 `filename`을 비워 시스템 자동 생성에 위임한다. (PR #24)
2. **빌드 설정** — `SoDoIt.xcodeproj/project.pbxproj`
   - `INFOPLIST_KEY_CFBundleIconName`이 하드코딩이 아니라
     `$(ASSETCATALOG_COMPILER_APPICON_NAME)` 변수 참조인지 Debug·Release 양쪽 확인. (PR #25)
3. **위젯 타깃** — `SoDoItWidget/`
   - App Group `group.sso.SoDoIt` entitlement가 앱·위젯 양쪽에 있는지
   - Pretendard 폰트 4종 사본이 위젯 타깃에 포함되어 있는지
4. **Info.plist / 버전** — 알림 권한 설명 문구, 버전·빌드 번호 증가 여부.
5. **문의처 일관성** — `SoDoIt/Views/Settings/SettingsView.swift`의 피드백 이메일과
   `docs/index.html` · `docs/privacy.html`의 문의 이메일이 같은 주소인지. (PR #26)
6. **빌드** — `bash scripts/build-check.sh` 실행 후 경고 목록 확인.

## 자체 검증 체크리스트

- [ ] Archive가 경고 없이 성공하는가?
- [ ] 위젯이 Small·Medium 양쪽에서 렌더링되는가?
- [ ] AppIcon tinted 항목에 opaque 이미지가 연결돼 있지 않은가?
- [ ] 지원 페이지·개인정보 처리방침의 문의 이메일이 앱 내 설정과 일치하는가?
- [ ] 버전·빌드 번호를 올렸는가?
