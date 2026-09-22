---
name: swiftui-feature-scaffold
description: "SoDoIt 신규 기능의 Repository·ViewModel·View 3계층 뼈대 생성. '새 기능 추가', '화면 하나 만들어줘', '스캐폴드' 요청 시 트리거."
---

## 목적

기능 이름을 받아 SoDoIt 아키텍처 규약(MVVM + Repository + CoreData)에 맞는
3계층 뼈대를 한 번에 생성한다. 규약은 `CLAUDE.md`를 따른다.

## 절차

1. **입력 확인** — 기능 이름, 다루는 CoreData 엔티티(`TodoItem` / `Category`), 폼 화면 여부.
2. **Repository** — `SoDoIt/Services/Repository/<Name>Repository.swift`
   - CoreData CRUD를 캡슐화하고 실패 시 `throws`
   - 모든 실패 경로에서 `context.rollback()`
3. **ViewModel** — `SoDoIt/ViewModels/<Name>/<Name>ViewModel.swift`
   - `@Observable` 매크로 사용
   - `catch`에서 OSLog `Logger`에 기록하고, 사용자에게 보여줄 한글 오류 값을 상태로 노출
   - `import`는 `Foundation` / `CoreData` / `Observation` 만
4. **View** — `SoDoIt/Views/<Name>/<Name>View.swift`
   - `.alert(item:)`으로 한글 오류 메시지 표시
   - 빈 상태는 공용 `Views/Common/EmptyStateView` 재사용
5. **폼 화면인 경우** — `ViewModels/Common/TodoFormViewModel`을 상속하고
   `Views/Common/TodoFormBodyView`를 재사용할 수 있는지 먼저 검토한다.
6. **빌드 검증** — `bash scripts/build-check.sh` 실행.

## 자체 검증 체크리스트

- [ ] ViewModel이 `Foundation` / `CoreData` / `Observation` 외의 모듈을 import하지 않는가?
- [ ] Repository의 모든 실패 경로에 `context.rollback()`이 있는가?
- [ ] 오류 메시지가 한국어인가?
- [ ] 빈 상태를 공용 `EmptyStateView`로 처리했는가?
- [ ] 폼 화면이라면 `TodoFormViewModel` / `TodoFormBodyView` 재사용을 검토했는가?
- [ ] `bash scripts/build-check.sh`가 에러 없이 통과하는가?
