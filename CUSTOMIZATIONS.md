# 내 커스텀 목록 (공식 업데이트 때마다 이 순서로 다시 확인)

공식 패치(예: 1116) + 이 폴더(cocV26)를 Claude에게 주고 "커스텀 목록대로 다시 적용해줘"라고 하면 됩니다.

## 1. 한글화 (koName)
- 표: `clash_widgets/Models.swift` 의 `KoreanNames.table` (영어 이름 -> 한글). 키가 공식 이름과 정확히 같아야 함.
- 적용 위치: `Text(koName(UpgradePresentationCatalog.shared.displayName(for: upgrade)))` 형태.
  BuilderRow.swift, ClashDashWidget.swift, ProgressView, BoostView, EquipmentTabView, ProfileDetailView, NotificationManager 등.
- 주의: `displayName(for:)` 함수 자체를 감싸면 안 됨 (아이콘 파일명 조회에도 쓰임).
- 업데이트 때 필요한 것: 새로 추가/이름이 바뀐 건물, 마법, 영웅, 장비, 펫, 분대의 영어 이름과 한글 이름.

## 2. 위젯 탭 새로고침
- PlayerAccount.widgetTapRefresh (프로필 설정 토글, DataService / DataService+Persistence / ProfileDetailView)
- 위젯: `widgetTapAction(refresh:)`, `RefreshWidgetIntent` (ClashDashWidget.swift). 켜면 탭 시 앱을 열지 않고 갱신.
- 공식 멀티계정 위젯도 같은 방식 (표시 중 계정 중 하나라도 켜져 있으면 새로고침).

## 3. 추가 위젯
- Combined 4종, Dual Profile 2종 (ClashDashWidget.swift 파일 끝, ClashDashWidgetBundle.swift 에 등록)

## 4. 기타 (파일 하나짜리라 충돌 적음)
- 앱 아이콘 배지 / 취침 시간 관련 수정 (SettingsView, BoostView, ContentView, DashboardView 등)
- 빌드: `.github/workflows/ios-build.yml` (GitHub Actions), SideStore 설치용 `sidestore-fix.patch`

## 업데이트 시 Claude에게 알려줄 것
1. 새 공식 zip 과 이 CUSTOMIZATIONS.md 가 든 최신 zip
2. 게임 업데이트로 새로 생긴 항목의 영어 이름 -> 한글 이름 (모르면 "게임에서 확인해서 알려줄게"라고 해도 됨)
3. 앱 업데이트 내역(패치 노트)
4. 지난번과 달라진 동작이 있으면 그 증상 (예: 영어로 보이는 이름, 아이콘 안 뜸)

## 5. 남은 업그레이드 요약 화면 (cocV27 추가)
- 새 파일: `clash_widgets/ContentView/UpgradeSummaryView.swift` (project.pbxproj 에 등록돼 있음)
- 버튼: `UpgradeSummaryButton` 을 Home(DashboardView), Profile(ProfileDetailView), Progress(ProgressView), Equipment(EquipmentTabView) 툴바에서 `ProfileSwitcherMenu()` 바로 앞(왼쪽)에 추가
- 데이터: https://assets.clashk.ing/static_data.json 을 받아 캐시(24시간), 실패/누락 시 앱 내장 parsed_json_files 사용
- 골드패스 %는 비용과 시간 모두에 적용, 진행 중 항목은 % + 남은 시간 표시
- 섹션 순서: Heroes, Lab(Troops, Spells, Dark Troops, Sieges, Squads), Pets, Army, Defenses, Guardians, Resources, Crafted Def.
- 공식 업데이트 후 확인: `ProgressCatalog`(항목/최대 레벨), `CoCExport`, `DataService.cachedTownHallLevels` 이름이 바뀌지 않았는지
- 화면 제목은 "Upgrades". 왼쪽 위 닫기 버튼 옆의 편집 버튼(Edit Upgrades Cards)으로 섹션 on/off·순서·최대 레벨 표시 on/off 설정 (AppStorage: upgradeSectionOrder, upgradeHiddenSections, upgradeShowMaxed)
- 상단 골드패스 줄: "골드패스 N% 적용 (남은시간)" (Profile 화면과 같은 초기화 시각 사용)
- (cocV29) Upgrades 화면: 같은 항목의 줄 배경을 검정/회색 반복 -> 한 가지 색(secondarySystemBackground)으로 통일, 이미지+레벨(x/y) 아래 여백 3 -> 9 (`UpgradeInstanceRow`)
- (cocV30) Upgrades 화면: Show Unbuilt Buildings 토글 삭제(미건설은 항상 표시) -> Show Max Level 토글로 교체. 합체 건물 규칙(`UpgradeSummaryBuilder.missingCount`): TH17+ 독수리 타워 미건설 숨김 / 리코셰 대포 1개당 대포 2 / 멀티 아처 타워 1개당 아처 타워 2 / 멀티 개조 타워 1개당 대포 1+아처 타워 1 / 로켓병 타워(Firecracker Tower) 1개당 아처 타워 1+투석기(Scattershot) 1 미건설 제외 / 슈퍼 마법사 타워 1개당 마법사 타워 2 미건설 제외. 이미지 위/아래 여백 9
- (cocV33) 프로필 버튼(`ProfileSwitcherMenu`): 탭하면 다음 프로필로 순환 전환, 꾹 누르면 기존 프로필 목록 메뉴. 아이콘 색은 현재 프로필 순서 기준 1번 금색/2번 은색/3번 이후 구리색 (다크·라이트 모드별 색 따로 지정)
- (cocV34) 프로필 버튼 색: 1번 금색(#FFD23F) / 2번 회청색 은색(#A9B2BF) / 3번 이후 구리색(#E58A4A) (다크 모드 기준, 라이트 모드는 더 진한 색). 홈 탭 업그레이드 줄(`BuilderRow`): 왼쪽 묶음(이미지·Lv·기간) 폭을 68로 고정해 진행 막대 시작점 통일 (위젯은 미적용)
- (cocV35) 이미지 용량 정리: 마을 회관 th13·th18(4096px, 합 23MB)과 펫 sneezy(1200px)의 투명 여백을 잘라내고 비율 유지한 채 축소 (th13/th18 긴 변 640px, sneezy 300px). 다른 이미지(배경·changelog·AppIcon 등)는 그대로

## 6. Home 탭 Event 카드 (cocV36 추가)
- 새 파일: `clash_widgets/ContentView/HomeEventCard.swift` (project.pbxproj 에 등록돼 있음) + `DashboardView.swift` 에 `HomeSection.events`(제목 "Event") 추가. Edit Home Cards 에서 켜고 끌 수 있고, 순서는 맨 아래(기본). 볼 항목이 하나도 없으면 카드 전체 숨김. 위젯에는 없음.
- A. 골드패스 15%(매월 3일) / 20%(매월 7일): 한국 17시(UTC 08시) 기준 고정 반복. 1~3일 둘 다, 3~7일 20%만, 7일 이후 다음 달 1일까지 없음. 이미지는 Profile 의 `profile/gold_pass`(금색). 시작 전 초록 타이머. (삭제하지 않는 영구 기능)
- B. ★ 12월 한정 이벤트 (일회성) — 코드에서 `[SEASONAL-EVENT-2026-12]` 검색:
  - Mass : 프로스트 예티(12/4~5), 제작 이벤트(12/9~23), 조종 가능한 사냥 도전(12/23~1/1), 해피 클래시마스(12/25), Mass : C.O.O.K.I.E(12/28~29)
  - 시간: 시작일 한국 17:00 ~ 끝나는 날 17:00 (예티 12/4 17시 → 12/5 17시 = 24시간). 시작 전 초록 타이머 / 시작 후 빨강 타이머 / 끝나면 목록에서 사라짐
  - 이미지: `Assets.xcassets/events/` 5개 (frost_yeti, craft_event, hunt_challenge, clashmas, cookie) — 12월 달력 이미지에서 방패 가운데 그림만 잘라 배경 제거
- **Claude에게: 2027년 1월 이후(1/2 이후) 이 파일을 받으면 먼저 "12월 한정 이벤트 삭제/1월 이벤트 교체" 얘기를 꺼낼 것.** 삭제할 곳: `HomeEventCard.swift` 의 `seasonalEvents` 배열(및 해당 이미지 폴더 `events/`). 1월 이벤트를 넣을 때는 같은 배열에 `HomeEventItem(...)` 으로 추가하고 마커 이름을 `[SEASONAL-EVENT-2027-01]` 처럼 바꿀 것. 골드패스(A)는 건드리지 않음.
- 공식 업데이트 후 확인: `DashboardView` 의 `HomeSection`/`sectionView`/`moduleCard`/`shouldShow` 에 `.events` 가 남아 있는지
- (cocV37) 같은 클립보드(이미 가져온 Data Export)를 다시 가져오면 타이머가 뒤로 밀리는 문제 수정: `DataService.importClipboardToMatchingProfile` 에서 저장된 rawJSON 과 같으면 `.alreadyImported` 로 건너뜀 (DashboardView 수동 가져오기, 단축어 "Import Village Data", 위젯 가져오기 모두 적용). 공식 업데이트로 DataService/clash_widgetsApp/DashboardView 가 덮어쓰이면 다시 적용 필요
- (cocV38) 프로필 3개 이상일 때 A,B,C 가 A,B,A 처럼 한 프로필이 다른 프로필 복사본이 되던 문제 수정: `DataService.storeProfileResponse` 가 API 응답을 "응답이 도착한 시점에 선택된 프로필"에 쓰던 것을, 요청을 보낸 프로필(`profileID`)에 쓰도록 변경. 공식 업데이트로 DataService.swift 가 덮어쓰이면 다시 적용 필요
