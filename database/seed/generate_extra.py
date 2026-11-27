"""시연용 추가 데이터 — 2025년에 비어 있던 인력으로 소규모 고도화·ISP 프로젝트를 더 수행한 것으로 본다.

generate_seed.py 의 데이터(직원·프로젝트·투입·평가)를 그대로 만든 뒤, 그 위에 EXTRA 프로젝트를 얹어
02_insert_data.sql 전체를 다시 쓴다. 기존 데이터는 바뀌지 않는다 (같은 난수 순서로 먼저 만든 뒤 추가).

- 인력: 해당 기간에 다른 투입이 없는 개발자만 배치 (겹치기 투입 없음), 직무 자격·투입 시점은 generate_seed 와 같은 규칙
- 규모: 월별 동시 수행 13건 이하 (가정: 월 평균 10개 안팎)
- 평가: generate_seed 의 평가 규칙과 문구 은행을 그대로 사용 (같은 문장이 몰리지 않게 사용 횟수를 이어서 셈)
- 번호: 2025년 착수 프로젝트를 착수일 순으로 다시 매김 (이관 때 착수일 순으로 번호를 붙였다는 기존 가정 유지)

사용: python database/seed/generate_extra.py   (generate_seed.py sql 대신 이것만 실행하면 됨)
"""
import csv
import sys
from collections import defaultdict
from datetime import date, timedelta
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import generate_seed as gs  # noqa: E402

# (고객사, 프로젝트명, 유형, 착수일, 종료일, 기술, 인원(PM 포함), 주요 기능)
EXTRA = [
    # 2025년 1~4월: 연초 착수 프로젝트가 적어 인력이 남던 시기
    ("한울에너지", "설비 데이터 수집 체계 정보화전략계획(ISP)", "ISP", "2025-01-06", "2025-03-28", "BE", 3, []),
    ("동진정밀", "구매 발주 시스템 개선", "UP", "2025-01-06", "2025-02-28", "BE", 3,
     ["구매 요청 결재", "발주서 출력", "입고 예정 조회"]),
    ("다온커머스", "판매자센터 상품 등록 개선", "UP", "2025-01-13", "2025-03-28", "BE FE", 4,
     ["상품 일괄 등록", "옵션 관리 화면", "등록 오류 안내"]),
    ("가람시설관리공단", "공단 홈페이지 개편", "UP", "2025-01-13", "2025-04-11", "FE BE", 4,
     ["메인 화면 개편", "게시판 통합", "웹 접근성 개선"]),
    ("누리헬스케어", "건강검진 결과 조회 서비스 구축", "SI", "2025-02-03", "2025-04-30", "BE FE", 5,
     ["검진 결과 조회 화면", "결과지 PDF 발급", "본인인증 연계"]),
    ("한빛캐피탈", "채권 추심 관리 기능 고도화", "UP", "2025-03-04", "2025-04-30", "BE FE", 4,
     ["추심 대상 조회", "상담 이력 관리", "추심 실적 리포트"], {"PM": "송기훈"}),
    ("새롬물류", "운송장 출력 모듈 개선", "UP", "2025-03-17", "2025-04-30", "BE", 3,
     ["운송장 출력", "택배사 연동", "출력 이력 관리"]),
    # 2025년 8~12월: 상반기 프로젝트가 끝나고 하반기 대형 착수 전
    ("청솔제약", "영업 실적 보고 자동화", "UP", "2025-08-04", "2025-09-19", "BE DA", 4,
     ["실적 집계 배치", "영업 보고서 화면", "실적 데이터 마트"]),
    ("가람시청", "민원 안내 챗봇 시범 구축", "SI", "2025-09-01", "2025-11-28", "BE FE", 5,
     ["질의응답 시나리오", "챗봇 상담 화면", "상담 이력 관리"]),
    ("한결손해보험", "보험료 산출 배치 성능 개선", "UP", "2025-09-15", "2025-11-28", "BE DA", 4,
     ["보험료 계산 모듈", "산출 배치", "배치 성능 테스트"]),
    ("온누리마트", "모바일 전단·쿠폰 앱 개선", "UP", "2025-10-13", "2025-12-12", "MO BE", 4,
     ["모바일 전단 화면", "쿠폰 발급 API", "푸시 알림"]),
]
MAX_CONCURRENT = 13
# 시연용 일반직원 계정(송기훈)이 PM평가·고객평가 입력을 시연할 수 있도록, 평가 대기 중인
# P2026010(11/20 종료)의 PM을 맡긴다. 겹치는 다른 투입은 그 앞뒤로 정리한다.
DEMO_PM = ("송기훈", "P2026010")
LIGHT = ("SM", "ISP")  # 다른 프로젝트 PM과 겸임할 수 있는 유형 (AS-08)


def eligible(e, role, need):
    """generate_seed.staff 의 직무 자격 (프로그래머만 완화)."""
    g = gs.GRADE_RANK[e.grade]
    if e.track == "PM":
        return False
    if role == "PL":
        return g >= 3 and e.track != "QA"
    if role in ("분석가", "설계자"):
        return g >= 2 and e.track != "QA"
    if role == "프로그래머":  # 소규모 고도화라 전문 분야가 달라도 QA가 아니면 개발에 투입
        return e.track != "QA"
    if role == "테스터":
        return e.track == "QA" or g == 1
    return True


def build_extra_projects():
    projs = []
    for customer, name, typ, s, t, tech, size, modules, *fixed in EXTRA:
        p = gs.Proj()
        p.id, p.customer, p.name, p.type, p.size, p.modules = f"X{len(projs):02d}", customer, name, typ, size, modules
        p.fixed = fixed[0] if fixed else {}
        p.start, p.end, p.suspend = gs.d(s), gs.d(t), None
        p.actual_end, p.tech = p.end, tech.split()
        assert gs.is_workday(p.start) and gs.is_workday(p.end), name
        projs.append(p)
    return projs


def busy_map(assigns):
    busy = defaultdict(list)
    for e, p, role, s, t in assigns:
        busy[e].append((p, role, s, t))
    return busy


def can_take(e, s, t, busy, project=None, pm=False):
    """그 기간에 다른 투입이 없는지. PM은 운영·유지보수·ISP의 PM과는 겸임할 수 있다."""
    if e.hire > s - timedelta(days=14) or (e.retire and t > e.retire):
        return False
    for q, role, bs, bt in busy[e]:
        if q is project or not (bs <= t and s <= bt):
            continue
        if pm and role == "PM" and q.type in LIGHT:
            continue
        return False
    return True


def pm_pool(emps):
    """PM 후보: PM 경력자 먼저, 그다음 소규모 프로젝트를 이끌 수 있는 고급·특급 개발자."""
    first = [e for e in emps if e.group == "개발" and e.pm_capable]
    second = [e for e in emps if e.group == "개발" and not e.exec and not e.new and not e.pm_capable
              and gs.GRADE_RANK[e.grade] >= 3 and e.track != "QA"]
    return first, second


def staff_extra(emps, extra, assigns):
    busy = busy_map(assigns)
    joined = defaultdict(set)
    for e, p, *_ in assigns:
        joined[e].add(p)
    devs = [e for e in emps if e.group == "개발" and not e.exec and not e.new]
    first, second = pm_pool(emps)
    out = []
    for p in sorted(extra, key=lambda x: ("PM" not in x.fixed, x.start)):  # 지정 PM이 있는 프로젝트부터

        def pick(cands):
            # 참여 프로젝트가 적은 사람, 같은 고객사 경험이 있는 사람을 먼저
            return max(cands, key=lambda x: -len(joined[x]) + gs.rng.uniform(0, 2.5)
                       + (1 if any(q.customer == p.customer for q in joined[x]) else 0))

        members = set()
        for chain, s, t in gs.plan_slots(p):
            roles = chain.split(">")
            if chain == "PM":
                if "PM" in p.fixed:
                    e = next(x for x in emps if x.name == p.fixed["PM"])
                    assert can_take(e, s, t, busy, pm=True), f"{p.name}: 지정 PM이 비어 있지 않음"
                else:
                    cands = [x for x in first if can_take(x, s, t, busy, pm=True)] \
                        or [x for x in second if can_take(x, s, t, busy, pm=True)]
                    if not cands:  # 맡을 PM이 없으면 수주하지 않은 것으로 본다
                        print(f"  [제외] {p.name}: 그 기간에 비어 있는 PM이 없음")
                        break
                    e = pick(cands)
            else:
                pool = [x for x in devs if x not in members and all(eligible(x, r, set(p.tech)) for r in roles)]
                cands = [x for x in pool if can_take(x, s, t, busy)]
                for weeks in (2, 4):  # 전 기간 비는 사람이 없으면 다른 투입을 마치고 몇 주 늦게 합류
                    if cands or (t - (s + timedelta(weeks=weeks))).days < 28:
                        break
                    s2 = gs.week_start(s + timedelta(weeks=weeks))
                    cands = [x for x in pool if can_take(x, s2, t, busy)]
                    if cands:
                        s = s2
                if not cands:
                    print(f"  [참고] {p.name} {chain} {s}~{t} 배치 가능 인원 없음 → 인원 축소")
                    continue
                e = pick(cands)
            members.add(e)
            joined[e].add(p)
            for role, rs, rt in gs.split_chain(chain, s, t):
                busy[e].append((p, role, rs, rt))
                out.append((e, p, role, rs, rt))
    return out


def untangle_pm(emps, assigns):
    """같은 시기에 운영·유지보수·ISP가 아닌 프로젝트 PM을 두 건 맡은 경우, 나중에 착수한 쪽을 비어 있는 사람에게 넘긴다."""
    first, second = pm_pool(emps)
    out = list(assigns)
    kept = set()
    while True:
        pms = [a for a in out if a[2] == "PM" and a[1].type not in LIGHT]
        clash = next(((a, b) for a in pms for b in pms if a[0] is b[0] and a[1] is not b[1] and (a[1], b[1]) not in kept
                      and a[3] <= b[4] and b[3] <= a[4] and (a[3], a[1].id) < (b[3], b[1].id)), None)
        if clash is None:
            return out
        a, b = clash
        target = a if "PM" in b[1].fixed or b[1].id == DEMO_PM[1] else b
        busy = busy_map(out)
        cands = [e for e in first if e is not target[0] and can_take(e, target[3], target[4], busy, target[1], pm=True)] \
            or [e for e in second if can_take(e, target[3], target[4], busy, target[1], pm=True)]
        if not cands:
            print(f"  [PM 겸임 유지] {a[0].name}: {a[1].id} {a[1].name} / {b[1].id} {b[1].name} (넘길 사람 없음)")
            kept.add((a[1], b[1]))
            continue
        new = min(cands, key=lambda e: len({q for q, *_ in busy[e]}) + gs.rng.random())
        print(f"  [PM 정리] {target[1].id} {target[1].name}: {target[0].name} → {new.name}")
        out = [x for x in out if not (x[1] is target[1] and x[0] is new)]
        out[out.index(target)] = (new,) + target[1:]


def assign_demo_pm(emps, projs, assigns):
    """DEMO_PM 직원을 그 프로젝트 PM으로 두고, 그 직원의 다른 투입이 PM 기간과 겹치면(가벼운 PM 제외) 앞뒤로 정리한다."""
    name, pid = DEMO_PM
    e = next(x for x in emps if x.name == name)
    p = next(x for x in projs if x.id == pid)
    out = [(e,) + a[1:] if a[1] is p and a[2] == "PM" else a for a in assigns if not (a[1] is p and a[0] is e)]
    # 그 직원이 맡은 PM 기간 (가벼운 유형 제외) 과 겹치는 다른 직무를 줄인다
    spans = [(a[1], a[3], a[4]) for a in out if a[0] is e and a[2] == "PM" and a[1].type not in LIGHT]
    result = []
    for a in out:
        who, q, role, rs, rt = a
        if who is e and role != "PM":
            for _, s, t in spans:
                if rs <= t and s <= rt:
                    if rs < s:
                        rt = min(rt, gs.week_end(s - timedelta(days=7)))
                    else:
                        rs = max(rs, gs.week_start(t + timedelta(days=3)))
            if gs.FREEZE[0] <= rs <= gs.FREEZE[1]:  # 시연 기간에는 시작일을 두지 않는다
                rs = date(2026, 12, 14)
            if rs > rt:
                continue
        result.append((who, q, role, rs, rt))
    return result


def renumber_2025(projs):
    """2025년 착수 프로젝트를 착수일 순으로 P2025001부터 다시 매긴다. {옛 번호: 새 번호}"""
    targets = sorted((p for p in projs if p.start.year == 2025), key=lambda p: (p.start, p.id.startswith("X"), p.id))
    moved = {}
    for i, p in enumerate(targets, 1):
        new = f"P2025{i:03d}"
        if p.id != new:
            moved[p.id] = new
        p.id = new
    return moved


def main():
    emps = gs.build_employees()
    skills = gs.build_skills(emps)
    careers = gs.build_careers(emps)
    contacts = {c: people for c, people in gs.CUSTOMERS}
    projs = gs.build_projects(contacts)
    assigns = gs.staff(emps, projs)
    suspended = next(p for p in projs if p.id == "P2025008")

    extra = build_extra_projects()
    assigns = assign_demo_pm(emps, projs, assigns)
    assigns = untangle_pm(emps, assigns + staff_extra(emps, extra, assigns))
    extra = [p for p in extra if any(a[1] is p for a in assigns)]
    projs = projs + extra
    # PM이 바뀐 프로젝트가 있으므로 평가는 최종 배치 기준으로 한 번에 만든다.
    evals = gs.build_evaluations(projs, assigns, contacts)

    for m in range(24):
        day = date(2025 + m // 12, m % 12 + 1, 15)
        active = sum(p.start <= day <= p.actual_end for p in projs)
        assert active <= MAX_CONCURRENT, f"{day:%Y-%m} 동시 수행 {active}건"
    moved = renumber_2025(projs)
    projs.sort(key=lambda p: p.id)
    assigns.sort(key=lambda a: (a[1].id, a[3], a[0].id, a[2]))
    errs = gs.validate(emps, skills, careers, projs, assigns, evals)
    if errs:
        sys.exit("\n".join(["[규칙 위반]"] + errs))

    crypto = {}
    with gs.CSV_CRYPTO.open(encoding="utf-8") as f:
        for row in csv.DictReader(f):
            crypto[row["email"]] = (row["passwordHash"], row["rrnEncrypted"], row["rrnHash"])
    gs.write_sql(emps, skills, careers, projs, assigns, evals, crypto)
    sql = gs.SQL_OUT.read_text(encoding="utf-8")
    sql = sql.replace("중단 프로젝트 P2025008은", f"중단 프로젝트 {suspended.id}은").replace(
        "-- 이 파일은 database/seed/generate_seed.py 로 생성했습니다.",
        "-- 이 파일은 database/seed/generate_extra.py (generate_seed.py 데이터 + 2025년 소규모 프로젝트) 로 생성했습니다.")
    gs.SQL_OUT.write_text(sql, encoding="utf-8")
    gs.stats(emps, projs, assigns, evals)
    print("\n[2025년 번호 변경]", ", ".join(f"{a}→{b}" for a, b in moved.items() if not a.startswith("X")))
    print("[추가 프로젝트]", ", ".join(f"{p.id} {p.name}" for p in extra))


if __name__ == "__main__":
    main()
