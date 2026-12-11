# SoDoIt - 프로젝트 개요

## 앱 소개

**SoDoIt**는 iOS용 할 일 관리(투두리스트) 앱입니다. SwiftUI 기반의 선언형 UI와 CoreData 영구 저장소를 사용하며, 외부 의존성 없이 Apple 프레임워크만으로 구축되었습니다.

### 핵심 기능

- **할 일 CRUD**: 생성, 조회, 수정, 삭제
- **우선순위 관리**: 높음 / 보통 / 낮음 3단계
- **마감일 설정**: 날짜 + 시간 지정, 마감 임박·초과 시각적 표시
- **카테고리 분류**: 커스텀 색상·아이콘이 있는 카테고리로 할 일 분류
- **카테고리 필터링**: 상단 필터 바로 카테고리별 할 일 필터링
- **완료 관리**: 스와이프로 완료/미완료 토글, 섹션 자동 분리

---

## 기술 스택

| 항목 | 기술 |
|------|------|
| UI 프레임워크 | SwiftUI |
| 데이터 저장 | CoreData (NSPersistentContainer) |
| 반응형 갱신 | NSFetchedResultsController + @Observable |
| 아키텍처 | MVVM (Model-View-ViewModel) |
| 언어 | Swift 5.0 |
| 외부 의존성 | 없음 (Apple 프레임워크만 사용) |
| Xcode | 26.2 |
| 지원 기기 | iPhone + iPad |

---

## 아키텍처

```
┌─────────────────────────────────────────────────┐
│  View Layer (SwiftUI)                           │
│  TodoListView · AddTodoView · EditTodoView      │
│  CategoryListView · TodoFormBodyView · ...       │
├─────────────────────────────────────────────────┤
│  ViewModel Layer (@Observable)                  │
│  TodoListViewModel · AddTodoViewModel           │
│  EditTodoViewModel · TodoFormViewModel(기반)     │
│  CategoryListViewModel · AddCategoryViewModel   │
├─────────────────────────────────────────────────┤
│  Service Layer (Repository Pattern)             │
│  TodoRepository · CategoryRepository            │
│  CoreDataManager (싱글톤)                        │
├─────────────────────────────────────────────────┤
│  Data Layer (CoreData)                          │
│  TodoItem · Category 엔티티                      │
└─────────────────────────────────────────────────┘
```

---

## 데이터 모델

### TodoItem

| 속성 | 타입 | 설명 |
|------|------|------|
| id | UUID | 고유 식별자 (자동 생성) |
| title | String | 할 일 제목 (필수) |
| memo | String? | 메모 |
| dueDate | Date? | 마감일 |
| priority | Int16 | 우선순위 (0=높음, 1=보통, 2=낮음) |
| isCompleted | Bool | 완료 여부 |
| completedAt | Date? | 완료 시각 |
| createdAt | Date | 생성일 (자동 생성) |
| category | Category? | 소속 카테고리 (다대일) |

### Category

| 속성 | 타입 | 설명 |
|------|------|------|
| id | UUID | 고유 식별자 (자동 생성) |
| name | String | 카테고리 이름 (필수) |
| colorHex | String | 색상 Hex 코드 (기본: #007AFF) |
| iconName | String | SF Symbol 아이콘명 (기본: folder.fill) |
| createdAt | Date | 생성일 (자동 생성) |
| todoItems | NSSet? | 소속된 할 일들 (일대다) |

**관계**: TodoItem ↔ Category (다대일, optional, 삭제 시 Nullify)

---

## 화면 구성

### 메인 화면 (TodoListView)

할 일 목록을 **진행 중** / **완료됨** 섹션으로 나누어 표시합니다.

- 상단 카테고리 필터 바 (토글식 필터링)
- 각 행에 우선순위 색상, 제목, 마감일 뱃지, 카테고리 뱃지 표시
- 좌측 스와이프 → 완료/미완료 토글
- 우측 스와이프 → 삭제
- 행 탭 → 수정 화면으로 이동
- 정렬: 미완료 우선 → 우선순위 높은 순 → 최신 생성순

### 할 일 추가 (AddTodoView)

모달 시트로 열리며, 공통 폼(TodoFormBodyView)을 사용합니다.

- 제목 입력 (필수)
- 메모 입력
- 마감일 토글 + 날짜/시간 선택
- 우선순위 선택 (세그먼트)
- 카테고리 선택

### 할 일 수정 (EditTodoView)

Navigation push로 이동하며, 기존 데이터가 폼에 채워집니다. 추가 화면과 동일한 폼 UI를 공유합니다.

### 카테고리 관리 (CategoryListView)

모달 시트로 열리는 카테고리 목록입니다.

- 각 행에 아이콘, 이름, 진행 중인 할 일 수 표시
- 행 탭 → 인라인 편집 (이름, 색상, 아이콘 변경)
- 스와이프 → 삭제

### 카테고리 추가 (AddCategoryView)

- 이름 입력
- 10가지 색상 팔레트에서 선택
- 18가지 SF Symbol 아이콘에서 선택
- 실시간 미리보기

---

## 오류 처리

모든 데이터 작업(저장, 삭제, 토글, 필터)에 일관된 오류 처리를 적용합니다.

1. **Repository**: `throws` + 실패 시 `context.rollback()`으로 데이터 일관성 보장
2. **ViewModel**: catch에서 `TodoListError` enum으로 에러 상태 설정 + Logger로 기록
3. **View**: `.alert(item:)` 수정자로 사용자에게 한글 오류 메시지 표시

---

## 디렉토리 구조

```
SoDoIt/
├── Models/              CoreData 엔티티, Priority enum
├── Services/
│   ├── Manager/         CoreDataManager 싱글톤
│   └── Repository/      TodoRepository, CategoryRepository
├── ViewModels/
│   ├── Common/          TodoFormViewModel (공통 기반 클래스)
│   ├── TodoList/        TodoListViewModel
│   ├── AddTodo/         AddTodoViewModel
│   ├── EditTodo/        EditTodoViewModel
│   └── Category/        CategoryListViewModel, AddCategoryViewModel
├── Views/
│   ├── Common/          TodoFormBodyView (공통 폼 UI)
│   ├── TodoList/        TodoListView, TodoRowView, CategoryFilterBar
│   ├── AddTodo/         AddTodoView
│   ├── EditTodo/        EditTodoView
│   └── Category/        CategoryListView, AddCategoryView, CategoryRowView
│                        Components/ (ColorPaletteView, IconPickerView)
├── Extensions/          Color+Hex
└── Assets.xcassets/     앱 아이콘, AccentColor
```

---

## Git 전략 (Git Flow)

```
main ← 프로덕션 릴리스
├── develop ← 통합 브랜치
├── release ← 릴리스 후보
└── feature/* ← 기능 브랜치 (develop에서 분기)
```

커밋 컨벤션: `feat:`, `fix:`, `refactor:`, `docs:` 접두사 사용
