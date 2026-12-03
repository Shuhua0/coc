import SwiftUI

// =====================================================================
//  Home 탭 "Event" 카드 (cocV36 추가)
//
//  구성
//   A. 골드패스 15% / 20%  ->  매달 반복되는 고정 이벤트 (삭제하지 않음)
//   B. 12월 한정 이벤트    ->  ★ 일회성. 2027년 1월에 삭제/교체 ★
//
//  ★★★ [SEASONAL-EVENT-2026-12] ★★★
//  아래 "B" 구역과 Assets.xcassets/events/ 폴더(이미지 5개)는
//  2026년 12월 한정입니다. 2027년 1월 이후 이 파일을 보게 되면
//  (Claude 포함) 지난 이벤트를 지우고 1월 이벤트로 교체할 차례라는 뜻입니다.
//  -> 코드에서 [SEASONAL-EVENT-2026-12] 를 검색하면 지울 곳이 나옵니다.
//  (이벤트 시간이 모두 지나면 화면에서는 자동으로 사라지지만, 코드는 남아 있습니다)
// =====================================================================

struct HomeEventItem: Identifiable {
    let id: String
    let title: String
    let imageName: String
    let start: Date
    /// nil 이면 "시작 전 타이머"만 있는 이벤트 (골드패스)
    let end: Date?
}

enum HomeEventSchedule {

    // 게임 기준 시각 = UTC 08:00 = 한국 17:00
    private static var utc: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(secondsFromGMT: 0) ?? .gmt
        return c
    }

    private static func kst(_ year: Int, _ month: Int, _ day: Int, hour: Int = 17) -> Date {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(secondsFromGMT: 9 * 3600) ?? .gmt
        var d = DateComponents()
        d.year = year; d.month = month; d.day = day; d.hour = hour; d.minute = 0; d.second = 0
        return c.date(from: d) ?? Date.distantPast
    }

    // ------------------------------------------------------------------
    // A. 골드패스 (매달 반복)
    //    1일 17시(한국) ~ 3일 17시: 15%, 20% 둘 다 표시
    //    3일 ~ 7일 17시: 20%만 표시 / 7일 이후: 다음 달 1일까지 없음
    // ------------------------------------------------------------------
    private static func goldPassItems(at now: Date) -> [HomeEventItem] {
        let cal = utc
        let comps = cal.dateComponents([.year, .month], from: now)
        func day(_ d: Int) -> Date {
            var c = DateComponents()
            c.year = comps.year; c.month = comps.month; c.day = d
            c.hour = 8; c.minute = 0; c.second = 0
            return cal.date(from: c) ?? Date.distantPast
        }
        let cycleStart = day(1)
        guard now >= cycleStart else { return [] }

        let key = "\(comps.year ?? 0)-\(comps.month ?? 0)"
        var items: [HomeEventItem] = []
        let d3 = day(3)
        let d7 = day(7)
        if now < d3 {
            items.append(HomeEventItem(id: "gp15-\(key)", title: "골드패스 15%",
                                       imageName: "profile/gold_pass", start: d3, end: nil))
        }
        if now < d7 {
            items.append(HomeEventItem(id: "gp20-\(key)", title: "골드패스 20%",
                                       imageName: "profile/gold_pass", start: d7, end: nil))
        }
        return items
    }

    // ------------------------------------------------------------------
    // B. ★ [SEASONAL-EVENT-2026-12] 2026년 12월 한정 이벤트 ★
    //    2027년 1월에 이 목록을 지우고 1월 이벤트로 교체하세요.
    //    시간: 한국 17:00 시작 ~ 마지막 날 17:00 종료
    //    이미지: Assets.xcassets/events/*  (달력 이미지에서 잘라낸 것)
    // ------------------------------------------------------------------
    private static let seasonalEvents: [HomeEventItem] = [
        HomeEventItem(id: "2026-12-frost-yeti", title: "Mass : 프로스트 예티",
                      imageName: "events/frost_yeti",
                      start: kst(2026, 12, 4), end: kst(2026, 12, 5)),
        HomeEventItem(id: "2026-12-craft", title: "제작 이벤트",
                      imageName: "events/craft_event",
                      start: kst(2026, 12, 9), end: kst(2026, 12, 23)),
        HomeEventItem(id: "2026-12-hunt", title: "조종 가능한 사냥 도전",
                      imageName: "events/hunt_challenge",
                      start: kst(2026, 12, 23), end: kst(2027, 1, 1)),
        HomeEventItem(id: "2026-12-clashmas", title: "해피 클래시마스",
                      imageName: "events/clashmas",
                      start: kst(2026, 12, 25), end: kst(2026, 12, 26)),
        HomeEventItem(id: "2026-12-cookie", title: "Mass : C.O.O.K.I.E",
                      imageName: "events/cookie",
                      start: kst(2026, 12, 28), end: kst(2026, 12, 29))
    ]
    // ★ [SEASONAL-EVENT-2026-12] 끝 ★

    /// 지금 화면에 보여줄 항목 (골드패스 맨 위, 나머지는 시작 빠른 순, 끝난 것은 제외)
    static func visibleItems(at now: Date) -> [HomeEventItem] {
        let seasonal = seasonalEvents
            .filter { event in
                guard let end = event.end else { return true }
                return now < end
            }
            .sorted { $0.start < $1.start }
        return goldPassItems(at: now) + seasonal
    }
}

/// Event 카드 안쪽 내용 (1초마다 갱신)
struct HomeEventRows: View {
    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { context in
            let items = HomeEventSchedule.visibleItems(at: context.date)
            VStack(spacing: 10) {
                ForEach(items) { item in
                    HomeEventRow(item: item, now: context.date)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

private struct HomeEventRow: View {
    let item: HomeEventItem
    let now: Date

    // 시작 전: 초록 (시작까지) / 시작 후: 빨강 (끝날 때까지)
    private var isRunning: Bool { now >= item.start }
    private var target: Date { isRunning ? (item.end ?? item.start) : item.start }
    private var timerColor: Color { isRunning ? .red : .green }

    var body: some View {
        HStack(spacing: 12) {
            Image(item.imageName)
                .resizable()
                .scaledToFit()
                .frame(width: 48, height: 48)
                .accessibilityHidden(true)
            Text(item.title)
                .font(.subheadline.weight(.semibold))
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 8)
            Text(Self.format(target.timeIntervalSince(now)))
                .font(.subheadline.weight(.bold))
                .monospacedDigit()
                .foregroundStyle(timerColor)
        }
    }

    // Profile 의 골드패스 타이머와 같은 모양: 2d 5h -> 5h 12m -> 12m 30s
    private static func format(_ interval: TimeInterval) -> String {
        let diff = max(Int(interval), 0)
        let days = diff / 86400
        let hours = (diff % 86400) / 3600
        let minutes = (diff % 3600) / 60
        let seconds = diff % 60
        if days > 0 { return "\(days)d \(hours)h" }
        if hours > 0 { return "\(hours)h \(minutes)m" }
        return "\(minutes)m \(seconds)s"
    }
}
