# -*- coding: utf-8 -*-
"""
시연용 초기 데이터(02_insert_data.sql) 생성기.

가정 (프로젝트 가이드 1. Problem Description + 요구사항정의서 AS·DAR)
  - ㈜프람트솔루션: 2011년 설립된 SI 업체, 재직 100명
    = 개발 70명 + 마케팅 9 · 경영관리 13 · 연구개발 8 (30명). 이 밖에 퇴직자 8명의 이력 보관
  - 개발자가 월 평균 10개 안팎의 프로젝트를 동시에 수행 (구축·고도화·운영유지보수·컨설팅)
  - 시스템 도입 시 2025-01-01 이후 끝난 프로젝트부터 이관 (그 전에 끝난 2024년 프로젝트는 번호만 비어 있음)
  - 데이터 기준일 2026-11-25, 최종 시연일 2026-12-10 (두 날짜 사이에 상태가 바뀌는 날짜를 두지 않음,
    그 사이에 시작할 투입은 11-23로 당기거나 12-14로 미룸)
  - 직무별 투입 시점: 분석가·설계자는 초반, 프로그래머는 중반, 테스터는 후반, PM·PL은 전 기간

사용 (프로젝트 루트에서)
  1) python database/seed/generate_seed.py csv
       → .local/seed/seed-employees.csv (email,rrn,password — 가상 주민번호, 깃 제외)
  2) SeedCryptoTool로 암호화 값 생성 (database/README.md 참고)
       --in=.local/seed/seed-employees.csv --out=.local/seed/seed-employees-crypto.csv
  3) python database/seed/generate_seed.py sql
       → database/02_insert_data.sql
  같은 난수 시드를 쓰므로 명단·투입·평가는 매번 같게 나오고, bcrypt 해시만 실행할 때마다 달라진다.
"""
import csv
import random
import sys
from collections import defaultdict
from datetime import date, timedelta
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
CSV_IN = ROOT / ".local" / "seed" / "seed-employees.csv"
CSV_CRYPTO = ROOT / ".local" / "seed" / "seed-employees-crypto.csv"
SQL_OUT = ROOT / "database" / "02_insert_data.sql"

TODAY = date(2026, 11, 25)       # 데이터 기준일 (이관 시점)
DEMO_DAY = date(2026, 12, 10)    # 최종 시연일
FREEZE = (date(2026, 11, 24), date(2026, 12, 10))  # 이 사이에는 시작·종료일을 두지 않는다
EARLY_START = date(2026, 11, 23)  # 시연 기간에 시작할 투입은 가능하면 기준일 전 월요일로 당긴다
PLAN_HORIZON = date(2027, 1, 31)  # 수행 중 프로젝트는 이 날까지 시작하는 투입만 미리 등록돼 있다고 본다

rng = random.Random(20261210)

# ------------------------------------------------------------------
# 달력 (주말·공휴일)
# ------------------------------------------------------------------
HOLIDAYS = {date.fromisoformat(d) for d in """
2024-10-01 2024-10-03 2024-10-09 2024-12-25
2025-01-01 2025-01-27 2025-01-28 2025-01-29 2025-01-30 2025-03-03 2025-05-05 2025-05-06 2025-06-03
2025-06-06 2025-08-15 2025-10-03 2025-10-06 2025-10-07 2025-10-08 2025-10-09 2025-12-25
2026-01-01 2026-02-16 2026-02-17 2026-02-18 2026-03-02 2026-05-05 2026-05-25 2026-06-03 2026-08-17
2026-09-24 2026-09-25 2026-10-05 2026-10-09 2026-12-25
2027-01-01 2027-02-08 2027-02-09 2027-03-01 2027-05-05 2027-05-13
""".split()}


def is_workday(d):
    return d.weekday() < 5 and d not in HOLIDAYS


def next_workday(d):
    while not is_workday(d):
        d += timedelta(days=1)
    return d


def prev_workday(d):
    while not is_workday(d):
        d -= timedelta(days=1)
    return d


def week_start(d):
    """d가 속한 주 또는 다음 주 월요일(공휴일이면 그다음 근무일)."""
    if d.weekday() != 0:
        d += timedelta(days=7 - d.weekday())
    return next_workday(d)


def week_end(d):
    """d가 속한 주 또는 이전 주 금요일(공휴일이면 그 전 근무일)."""
    if d.weekday() != 4:
        d -= timedelta(days=(d.weekday() - 4) % 7)
    return prev_workday(d)


def add_workdays(d, n):
    while n > 0:
        d += timedelta(days=1)
        if is_workday(d):
            n -= 1
    return d


def years_between(a, b):
    return (b - a).days / 365.25


def d(s):
    return date.fromisoformat(s)


# ------------------------------------------------------------------
# 1. 직원 명단 (재직 100 + 퇴직 8)
#   (이름, 성별, 출생연도, 최종학력, 입사일, 직군, 기술등급, 트랙, 입사 전 경력(년), 비고)
#   트랙: PM(사업 수행 리더) BE 백엔드 FE 프론트 MO 모바일 DA 데이터 QA 테스트
#   비고: exec=경영진 권한, pm=PM 가능, retire=YYYY-MM-DD(퇴직, 마지막 근무일), noskill=기술 미등록
# ------------------------------------------------------------------
ROSTER = [
    # 경영관리 13
    ("이상훈", "M", 1968, "석사", "2011-03-02", "경영관리", None, None, 15, "exec 대표이사"),
    ("최준호", "M", 1975, "학사", "2012-07-02", "경영관리", None, None, 8, "exec 경영지원실장"),
    ("오세영", "F", 1979, "학사", "2014-03-03", "경영관리", None, None, 6, "exec 사업관리팀장"),
    ("정미경", "F", 1977, "학사", "2013-05-06", "경영관리", None, None, 9, "재무회계"),
    ("한상우", "M", 1982, "학사", "2016-02-01", "경영관리", None, None, 6, "인사"),
    ("윤혜진", "F", 1986, "학사", "2017-09-04", "경영관리", None, None, 4, "총무"),
    ("서지영", "F", 1988, "학사", "2019-01-02", "경영관리", None, None, 4, "사업관리"),
    ("강태호", "M", 1985, "학사", "2018-04-02", "경영관리", None, None, 5, "구매·계약"),
    ("문수연", "F", 1991, "학사", "2020-03-02", "경영관리", None, None, 2, "인사"),
    ("백승호", "M", 1990, "학사", "2021-06-01", "경영관리", None, None, 3, "사업관리"),
    ("조은비", "F", 1995, "학사", "2022-01-03", "경영관리", None, None, 0, "재무회계"),
    ("안재민", "M", 1994, "학사", "2023-07-03", "경영관리", None, None, 1, "구매·계약"),
    ("송다은", "F", 1999, "전문학사", "2024-03-04", "경영관리", None, None, 2, "총무"),
    # 마케팅(영업·제안) 9
    ("권오현", "M", 1976, "학사", "2013-09-02", "마케팅", None, None, 10, "영업"),
    ("유경민", "M", 1981, "학사", "2015-04-01", "마케팅", None, None, 7, "영업"),
    ("신동욱", "M", 1984, "학사", "2017-03-02", "마케팅", None, None, 6, "제안"),
    ("홍서진", "F", 1987, "학사", "2018-07-02", "마케팅", None, None, 4, "제안"),
    ("김나래", "F", 1992, "학사", "2020-09-01", "마케팅", None, None, 2, "마케팅"),
    ("박준혁", "M", 1993, "학사", "2021-11-01", "마케팅", None, None, 3, "영업"),
    ("임채원", "F", 1996, "학사", "2022-07-04", "마케팅", None, None, 0, "마케팅"),
    ("이하늘", "F", 1998, "학사", "2024-01-02", "마케팅", None, None, 2, "제안"),
    ("정우진", "M", 1997, "학사", "2025-03-04", "마케팅", None, None, 1, "영업"),
    # 연구개발(기술연구소) 8
    ("장성호", "M", 1974, "박사", "2012-03-02", "연구개발", "특급", None, 8, "exec 기술연구소장"),
    ("류지현", "F", 1985, "박사", "2017-03-02", "연구개발", "고급", None, 3, ""),
    ("고민석", "M", 1983, "석사", "2016-08-01", "연구개발", "고급", None, 6, ""),
    ("배수정", "F", 1990, "석사", "2019-03-04", "연구개발", "고급", None, 2, ""),
    ("허재훈", "M", 1992, "석사", "2021-02-01", "연구개발", "중급", None, 1, ""),
    ("노은서", "F", 1995, "석사", "2022-03-02", "연구개발", "중급", None, 0, ""),
    ("하준영", "M", 1996, "석사", "2024-02-01", "연구개발", "초급", None, 1, ""),
    ("차민혁", "M", 1999, "학사", "2025-07-01", "연구개발", "초급", None, 1, ""),
    # 개발 70 — 특급 8
    ("전종훈", "M", 1974, "학사", "2011-05-02", "개발", "특급", "PM", 12, "exec 사업본부장"),
    ("박성진", "M", 1976, "학사", "2012-02-01", "개발", "특급", "PM", 11, "pm"),
    ("이정훈", "M", 1978, "학사", "2013-04-01", "개발", "특급", "PM", 9, "pm"),
    ("최영미", "F", 1979, "석사", "2014-06-02", "개발", "특급", "PM", 7, "pm"),
    ("정재원", "M", 1977, "학사", "2015-01-05", "개발", "특급", "PM", 12, "pm"),
    ("한동욱", "M", 1980, "학사", "2014-09-01", "개발", "특급", "PM", 9, "pm"),
    ("윤상철", "M", 1975, "전문학사", "2016-03-02", "개발", "특급", "PM", 16, "pm"),
    ("김현주", "F", 1981, "학사", "2017-02-01", "개발", "특급", "PM", 10, "pm"),
    # 고급 16
    ("박소연", "F", 1984, "석사", "2015-03-02", "개발", "고급", "DA", 4, "pm"),
    ("이승현", "M", 1983, "학사", "2016-05-02", "개발", "고급", "BE", 6, ""),
    ("조성민", "M", 1985, "학사", "2015-07-01", "개발", "고급", "BE", 4, ""),
    ("강은정", "F", 1984, "학사", "2017-04-03", "개발", "고급", "FE", 7, ""),
    ("임재형", "M", 1986, "학사", "2018-01-02", "개발", "고급", "BE", 6, ""),
    ("서태준", "M", 1982, "학사", "2019-03-04", "개발", "고급", "BE", 11, "pm"),
    ("신혜원", "F", 1987, "석사", "2016-02-01", "개발", "고급", "DA", 3, ""),
    ("오진우", "M", 1986, "학사", "2017-08-01", "개발", "고급", "MO", 5, "pm"),
    ("권민정", "F", 1988, "학사", "2016-07-01", "개발", "고급", "FE", 4, ""),
    ("황준기", "M", 1985, "학사", "2020-02-03", "개발", "고급", "BE", 9, "pm"),
    ("안수진", "F", 1987, "학사", "2018-06-04", "개발", "고급", "QA", 6, ""),
    ("송기훈", "M", 1984, "학사", "2019-09-02", "개발", "고급", "BE", 10, "pm"),
    ("김지훈", "M", 1986, "학사", "2017-03-02", "개발", "고급", "BE", 6, ""),
    ("전상민", "M", 1988, "학사", "2018-10-01", "개발", "고급", "FE", 5, ""),
    ("홍지은", "F", 1989, "석사", "2017-01-02", "개발", "고급", "DA", 3, ""),
    ("양성훈", "M", 1983, "학사", "2021-04-01", "개발", "고급", "BE", 12, "pm"),
    # 중급 25
    ("이지수", "F", 1991, "학사", "2018-07-02", "개발", "중급", "FE", 1, ""),
    ("박민수", "M", 1990, "학사", "2020-01-02", "개발", "중급", "BE", 2, ""),
    ("정다혜", "F", 1992, "학사", "2019-07-01", "개발", "중급", "FE", 0, ""),
    ("최우진", "M", 1991, "학사", "2021-03-02", "개발", "중급", "BE", 2, ""),
    ("강민호", "M", 1993, "학사", "2019-01-02", "개발", "중급", "BE", 0, ""),
    ("조예진", "F", 1993, "학사", "2020-07-01", "개발", "중급", "QA", 1, ""),
    ("윤성원", "M", 1992, "학사", "2022-02-03", "개발", "중급", "MO", 3, ""),
    ("장혜린", "F", 1994, "학사", "2020-01-02", "개발", "중급", "FE", 0, ""),
    ("임동현", "M", 1991, "학사", "2018-03-02", "개발", "중급", "BE", 0, ""),
    ("한지원", "F", 1995, "학사", "2021-01-04", "개발", "중급", "DA", 0, ""),
    ("오승민", "M", 1994, "학사", "2021-07-01", "개발", "중급", "BE", 1, ""),
    ("서민지", "F", 1994, "학사", "2022-01-03", "개발", "중급", "FE", 1, ""),
    ("신재혁", "M", 1990, "전문학사", "2019-04-01", "개발", "중급", "BE", 1, ""),
    ("권태윤", "M", 1995, "학사", "2020-09-01", "개발", "중급", "MO", 0, ""),
    ("황수빈", "F", 1996, "학사", "2021-07-01", "개발", "중급", "QA", 0, ""),
    ("안현수", "M", 1993, "학사", "2022-04-01", "개발", "중급", "BE", 3, ""),
    ("송지혜", "F", 1992, "석사", "2020-03-02", "개발", "중급", "DA", 0, ""),
    ("김지훈", "M", 1994, "학사", "2021-01-04", "개발", "중급", "BE", 0, "dup"),
    ("전민영", "F", 1995, "학사", "2022-07-01", "개발", "중급", "FE", 1, ""),
    ("류승우", "M", 1992, "학사", "2019-10-01", "개발", "중급", "BE", 1, ""),
    ("고은지", "F", 1996, "학사", "2022-01-03", "개발", "중급", "QA", 0, ""),
    ("문태현", "M", 1993, "학사", "2023-03-02", "개발", "중급", "BE", 4, ""),
    ("백지민", "F", 1995, "학사", "2021-09-01", "개발", "중급", "FE", 1, ""),
    ("유진호", "M", 1991, "학사", "2023-01-02", "개발", "중급", "BE", 5, ""),
    ("남윤아", "F", 1996, "학사", "2022-02-03", "개발", "중급", "MO", 0, ""),
    # 초급 19 + 등급 미부여 2
    ("정유나", "F", 1999, "전문학사", "2023-07-03", "개발", "초급", "FE", 0, ""),
    ("이도윤", "M", 2000, "학사", "2024-01-02", "개발", "초급", "BE", 0, ""),
    ("박서연", "F", 1999, "학사", "2023-07-03", "개발", "초급", "QA", 0, ""),
    ("최현우", "M", 1998, "학사", "2024-07-01", "개발", "초급", "BE", 1, ""),
    ("강예린", "F", 2000, "학사", "2024-01-02", "개발", "초급", "FE", 0, ""),
    ("조민재", "M", 1999, "학사", "2025-01-02", "개발", "초급", "BE", 1, ""),
    ("윤채원", "F", 2001, "학사", "2025-01-02", "개발", "초급", "FE", 0, ""),
    ("장준서", "M", 2000, "학사", "2025-07-01", "개발", "초급", "MO", 0, ""),
    ("임하은", "F", 2001, "학사", "2025-07-01", "개발", "초급", "QA", 0, ""),
    ("한도현", "M", 1999, "학사", "2024-03-04", "개발", "초급", "BE", 0, ""),
    ("오수아", "F", 2000, "학사", "2024-07-01", "개발", "초급", "FE", 0, ""),
    ("서준혁", "M", 1998, "학사", "2023-03-02", "개발", "초급", "BE", 0, ""),
    ("신유진", "F", 2001, "전문학사", "2023-01-02", "개발", "초급", "QA", 0, ""),
    ("권지호", "M", 2001, "학사", "2026-01-05", "개발", "초급", "BE", 0, ""),
    ("황민서", "F", 2002, "학사", "2026-01-05", "개발", "초급", "FE", 0, ""),
    ("안태민", "M", 2000, "학사", "2025-03-04", "개발", "초급", "DA", 0, ""),
    ("송하린", "F", 2002, "전문학사", "2025-01-02", "개발", "초급", "QA", 0, ""),
    ("김서진", "M", 2001, "학사", "2026-07-01", "개발", "초급", "BE", 0, ""),
    ("이예준", "M", 1999, "학사", "2025-09-01", "개발", "초급", "MO", 1, ""),
    ("박지안", "F", 2002, "학사", "2026-11-02", "개발", None, "BE", 0, "new"),
    ("정성우", "M", 2001, "학사", "2026-11-02", "개발", None, "FE", 0, "new noskill"),
    # 퇴직 8 (이력 보존, 로그인 불가)
    ("강현우", "M", 1990, "학사", "2017-03-02", "개발", "중급", "BE", 0, "retire=2026-06-30"),
    ("문현서", "F", 1994, "학사", "2020-01-02", "개발", "중급", "FE", 0, "retire=2025-08-29"),
    ("배성호", "M", 1985, "학사", "2016-01-04", "개발", "고급", "BE", 3, "retire=2025-12-31"),
    ("홍민기", "M", 1997, "학사", "2023-01-02", "개발", "초급", "BE", 0, "retire=2025-05-30"),
    ("진수현", "F", 1993, "학사", "2019-07-01", "개발", "중급", "QA", 0, "retire=2026-03-31"),
    ("이재욱", "M", 1988, "학사", "2018-04-02", "개발", "고급", "MO", 4, "retire=2026-09-30"),
    ("최선희", "F", 1983, "학사", "2014-03-03", "마케팅", None, None, 6, "retire=2025-10-31"),
    ("우상진", "M", 1980, "학사", "2013-01-02", "경영관리", None, None, 7, "retire=2025-03-31"),
]

# ------------------------------------------------------------------
# 로마자 표기 (이메일 아이디) — 회사 규칙: 성+이름 소문자, 동명이인은 뒤에 숫자
# ------------------------------------------------------------------
SURNAME_ROMAN = {
    "김": "kim", "이": "lee", "박": "park", "최": "choi", "정": "jung", "강": "kang", "조": "cho",
    "윤": "yoon", "장": "jang", "임": "lim", "한": "han", "오": "oh", "서": "seo", "신": "shin",
    "권": "kwon", "황": "hwang", "안": "ahn", "송": "song", "류": "ryu", "전": "jeon", "홍": "hong",
    "고": "ko", "문": "moon", "양": "yang", "손": "son", "배": "bae", "백": "baek", "허": "heo",
    "유": "yoo", "남": "nam", "노": "noh", "하": "ha", "차": "cha", "우": "woo", "진": "jin",
}
INITIAL = ["g", "kk", "n", "d", "tt", "r", "m", "b", "pp", "s", "ss", "", "j", "jj", "ch", "k", "t", "p", "h"]
MEDIAL = ["a", "ae", "ya", "yae", "eo", "e", "yeo", "ye", "o", "wa", "wae", "oe", "yo", "u", "wo", "we",
          "wi", "yu", "eu", "ui", "i"]
FINAL = ["", "k", "k", "k", "n", "n", "n", "t", "l", "k", "m", "l", "l", "l", "p", "l", "m", "p", "p",
         "t", "t", "ng", "t", "t", "k", "t", "p", "t"]
SYLLABLE_OVERRIDE = {
    "수": "soo", "우": "woo", "주": "joo", "구": "koo", "훈": "hoon", "현": "hyun", "영": "young",
    "정": "jung", "성": "sung", "윤": "yoon", "경": "kyung", "기": "ki", "규": "kyu", "근": "geun",
    "연": "yeon", "선": "sun", "준": "jun", "은": "eun", "석": "seok", "철": "chul", "혁": "hyuk",
    "민": "min", "진": "jin", "지": "ji", "태": "tae", "재": "jae", "세": "se", "상": "sang", "호": "ho",
    "희": "hee", "의": "ui", "서": "seo", "원": "won", "형": "hyung", "욱": "wook", "식": "sik",
}


def romanize_syllable(ch):
    if ch in SYLLABLE_OVERRIDE:
        return SYLLABLE_OVERRIDE[ch]
    code = ord(ch) - 0xAC00
    i, m, f = code // 588, (code % 588) // 28, code % 28
    return INITIAL[i] + MEDIAL[m] + FINAL[f]


def email_of(name, used):
    local = SURNAME_ROMAN[name[0]] + "".join(romanize_syllable(c) for c in name[1:])
    base, n = local, 1
    while local in used:
        n += 1
        local = f"{base}{n}"
    used.add(local)
    return f"{local}@prampt.co.kr"


# ------------------------------------------------------------------
# 직원 객체 만들기
# ------------------------------------------------------------------
class Emp:
    pass


def build_employees():
    emps = []
    used = set()
    rrn_used = set()
    for row in ROSTER:
        name, sex, birth, edu, hire, group, grade, track, prior, note = row
        e = Emp()
        e.name, e.sex, e.birth, e.edu = name, sex, birth, edu
        e.hire, e.group, e.grade, e.track, e.prior = d(hire), group, grade, track, prior
        tags = note.split()
        e.note = note
        e.exec = "exec" in tags
        e.title = tags[1] if e.exec and len(tags) > 1 else ""
        e.pm_capable = "pm" in tags or (track == "PM" and not e.exec)
        e.new = "new" in tags
        e.noskill = "noskill" in tags
        e.retire = None
        for t in tags:
            if t.startswith("retire="):
                e.retire = d(t.split("=", 1)[1])
        e.status = "퇴직" if e.retire else "재직"
        e.auth = "경영진" if e.exec else "일반직원"
        e.email = email_of(name, used)
        e.password = "Manager123!" if e.exec else "Employee123!"
        # 가상 주민등록번호: 생년월일 + 성별(1900년대 1·2 / 2000년대 3·4) + 임의 6자리
        while True:
            bd = date(birth, 1, 1) + timedelta(days=rng.randrange(365))
            g = (1 if sex == "M" else 2) + (2 if birth >= 2000 else 0)
            rrn = f"{bd:%y%m%d}-{g}{rng.randrange(0, 10)}{rng.randrange(10**4, 10**5)}"
            if rrn not in rrn_used:
                rrn_used.add(rrn)
                break
        e.rrn = rrn
        e.birthday = bd
        emps.append(e)

    # 직원번호: 입사연도 + 연도별 순번 (이관 전에 퇴사한 사람 몫으로 번호가 비기도 함)
    by_year = defaultdict(list)
    for e in emps:
        by_year[e.hire.year].append(e)
    for year, group in by_year.items():
        group.sort(key=lambda x: (x.hire, x.name))
        seq = 0
        for e in group:
            seq += 1 + (rng.random() < 0.35) + (rng.random() < 0.1)
            e.id = f"{year}{seq:04d}"
    emps.sort(key=lambda x: x.id)

    # 업무 성향 (평가 점수의 기준값) — 대부분 3.6~4.5, 일부는 낮거나 높음
    for e in emps:
        e.work_mu = rng.uniform(3.5, 4.5)
        e.comm_mu = rng.uniform(3.4, 4.6)
    return emps


def grade_by_career(e, at=TODAY):
    total = e.prior + years_between(e.hire, at)
    total += {"석사": 2, "박사": 4}.get(e.edu, 0)
    if total < 4:
        return "초급"
    if total < 10:
        return "중급"
    if total < 19:
        return "고급"
    return "특급"


# ------------------------------------------------------------------
# 2. 기술 목록
# ------------------------------------------------------------------
SKILLS = [
    ("Java", "언어"), ("JavaScript", "언어"), ("TypeScript", "언어"), ("Python", "언어"), ("Kotlin", "언어"),
    ("Swift", "언어"), ("Dart", "언어"), ("SQL", "언어"), ("C#", "언어"),
    ("Spring Boot", "프레임워크"), ("전자정부 표준프레임워크", "프레임워크"), ("MyBatis", "프레임워크"),
    ("JPA", "프레임워크"), ("React", "프레임워크"), ("Vue.js", "프레임워크"), ("Flutter", "프레임워크"),
    ("Android", "프레임워크"), ("PyTorch", "프레임워크"), (".NET", "프레임워크"),
    ("Oracle", "DBMS"), ("Tibero", "DBMS"), ("PostgreSQL", "DBMS"), ("MySQL", "DBMS"), ("MariaDB", "DBMS"),
    ("MS SQL Server", "DBMS"), ("Redis", "DBMS"),
    ("Git", "도구"), ("Jenkins", "도구"), ("Docker", "도구"), ("Kubernetes", "도구"), ("Jira", "도구"),
    ("Linux", "도구"), ("JEUS", "도구"), ("Nexacro", "도구"), ("Selenium", "도구"), ("JMeter", "도구"),
    ("요구사항 분석", "기타"), ("데이터 모델링", "기타"), ("UI/UX 설계", "기타"), ("시큐어코딩", "기타"),
]

TRACK_SKILLS = {
    "BE": (["Java", "Spring Boot", "MyBatis", "Oracle", "Git"],
           ["전자정부 표준프레임워크", "Tibero", "PostgreSQL", "MySQL", "JPA", "Jenkins", "Linux", "Docker",
            "JEUS", "SQL", "Redis", "MariaDB"]),
    "FE": (["JavaScript", "TypeScript", "React", "Git"],
           ["Vue.js", "Nexacro", "UI/UX 설계", "Java", "Spring Boot", "Jira"]),
    "MO": (["Kotlin", "Android", "Git"], ["Swift", "Flutter", "Dart", "Java", "Spring Boot", "Jira"]),
    "DA": (["SQL", "Oracle", "Python", "데이터 모델링"],
           ["PostgreSQL", "Tibero", "MS SQL Server", "Java", "MyBatis", "Linux", "MariaDB"]),
    "QA": (["Selenium", "JMeter", "Jira", "SQL"], ["Python", "Java", "JavaScript", "Oracle"]),
    "PM": (["Java", "Oracle", "요구사항 분석", "Jira"],
           ["데이터 모델링", "Spring Boot", "전자정부 표준프레임워크", "Tibero", "MyBatis", "시큐어코딩"]),
}
RND_SKILLS = ["Python", "PyTorch", "SQL", "PostgreSQL", "Linux", "Docker", "Git", "Kubernetes"]


def build_skills(emps):
    pairs = []
    for e in emps:
        if e.noskill:
            continue
        if e.group == "연구개발":
            n = {"특급": 6, "고급": 5}.get(e.grade, 4)
            base = ["Python", "PyTorch", "Git"]
            pairs += [(e, s) for s in base + rng.sample([x for x in RND_SKILLS if x not in base], n - 3)]
            continue
        if e.group != "개발":
            continue
        core, extra = TRACK_SKILLS[e.track]
        if e.track == "MO" and rng.random() < 0.4:
            core = ["Dart", "Flutter", "Git"]
        if e.new:
            pairs += [(e, s) for s in core[:3]]
            continue
        n_extra = {"초급": 1, "중급": 2, "고급": 3, "특급": 3}[e.grade] + rng.randrange(2)
        chosen = list(dict.fromkeys(core + rng.sample(extra, min(n_extra, len(extra)))))
        if e.grade in ("고급", "특급") and e.track != "PM":
            chosen.append(rng.choice(["요구사항 분석", "데이터 모델링", "시큐어코딩", "Jira"]))
        pairs += [(e, s) for s in dict.fromkeys(chosen)]
    return pairs


# ------------------------------------------------------------------
# 3. 입사 전 경력
# ------------------------------------------------------------------
PREV_COMPANIES = {
    "개발": ["㈜이음정보기술", "㈜새빛아이앤씨", "㈜다올시스템", "㈜한마음소프트", "㈜코어브릿지",
           "㈜아름데이타", "㈜그린웨어", "㈜바른정보통신", "㈜태성씨앤에스", "㈜엔에스디지털",
           "㈜하람소프트", "㈜에스엠티정보"],
    "마케팅": ["㈜마루커뮤니케이션즈", "㈜다올시스템", "㈜바른정보통신", "㈜브릿지애드"],
    "경영관리": ["㈜성진무역", "세광회계법인", "㈜다올시스템", "㈜한울물산", "㈜바른정보통신"],
    "연구개발": ["가온대학교 지능정보연구실", "한국지능기술연구원", "㈜에이아이랩스", "㈜코어브릿지"],
}
CAREER_ROLE = {
    "BE": [("백엔드 개발자", "Java/Spring 기반 {d} 백엔드 개발 및 Oracle 쿼리 작성"),
           ("응용 개발자", "{d} 업무 화면·배치 프로그램 개발, 운영 중 장애 대응")],
    "FE": [("웹 퍼블리셔·프론트엔드 개발자", "{d} 웹 화면 퍼블리싱과 React 화면 개발"),
           ("UI 개발자", "Nexacro 기반 {d} 업무 화면 개발")],
    "MO": [("Android 개발자", "{d} Android 앱 개발 및 스토어 배포"),
           ("모바일 앱 개발자", "Flutter 기반 {d} 하이브리드 앱 개발")],
    "DA": [("DB 개발자", "{d} 데이터 이관, 통계 쿼리·프로시저 작성"),
           ("데이터 엔지니어", "{d} 데이터 마트 설계와 ETL 배치 개발")],
    "QA": [("QA 엔지니어", "{d} 통합테스트 수행, 결함 관리"),
           ("테스트 엔지니어", "{d} 테스트 자동화 스크립트 작성과 성능 테스트")],
    "PM": [("PL", "{d} 구축 사업 개발 리딩, 일정·범위 관리"),
           ("프로젝트 관리자", "{d} 구축·운영 사업 수행 관리, 고객 보고")],
}
DOMAINS = ["금융권 여신", "카드사 정산", "공공기관 민원", "제조 생산관리", "유통 주문관리", "병원 원무",
           "대학 학사", "물류 배송관리", "보험 계약관리", "통신사 고객관리"]
EXEC_CAREER = {  # 경영진의 입사 전 경력
    "대표이사": [("SI사업부 개발팀장", "금융·공공 SI 사업 개발 총괄"), ("SI사업본부장", "SI 사업 수주와 수행 조직 총괄")],
    "경영지원실장": [("회계 담당", "결산, 세무 신고, 원가 관리"), ("경영지원팀장", "인사·재무·총무 총괄")],
    "사업관리팀장": [("사업관리 담당", "프로젝트 손익·일정 관리와 계약 관리")],
    "기술연구소장": [("선임연구원", "추천 시스템과 자연어 처리 연구"), ("책임연구원", "지능형 검색·추천 과제 기획과 연구 관리")],
}


def era(work, year):
    """그 시기에 없던 기술이 경력에 나오지 않게 바꾼다."""
    if year < 2009:
        work = work.replace("Java/Spring", "Java/JSP").replace("React 화면", "JSP·JavaScript 화면")
        work = work.replace("Nexacro 기반", "MiPlatform 기반")
    if year < 2015:
        work = work.replace("React 화면", "jQuery 화면")
    if year < 2018:
        work = work.replace("Flutter 기반", "Android 네이티브").replace("하이브리드 앱", "앱")
    return work


NONDEV_ROLE = {
    "마케팅": [("영업 담당", "IT 서비스 영업, 제안서 작성과 고객 관리"), ("마케팅 담당", "B2B 마케팅 기획, 전시회·세미나 운영")],
    "경영관리": [("경영지원 담당", "인사·총무 및 급여 관리"), ("회계 담당", "결산, 세무 신고, 원가 관리"),
             ("구매 담당", "외주 계약과 구매 관리"), ("사업관리 담당", "프로젝트 손익·일정 관리와 계약 관리")],
    "연구개발": [("연구원", "자연어 처리·추천 모델 연구"), ("위촉연구원", "영상 인식 모델 학습과 성능 평가")],
}


def build_careers(emps):
    rows = []
    for e in emps:
        if e.prior <= 0:
            continue
        if e.group != "개발" and rng.random() < 0.3:
            continue  # 비개발 직원 일부는 경력을 아직 등록하지 않음 (본인 등록, AS-02)
        n_jobs = 1 if e.prior <= 4 else 2
        months_total = int(e.prior * 12)
        end = e.hire - timedelta(days=rng.choice([1, 3, 14, 31, 45]))
        end = date(end.year, end.month, 1) - timedelta(days=1) if rng.random() < 0.7 else prev_workday(end)
        pool = PREV_COMPANIES["개발" if e.title in ("대표이사", "사업관리팀장") else e.group]
        companies = rng.sample(pool, n_jobs)
        lengths = [months_total] if n_jobs == 1 else [months_total - (m := int(months_total * rng.uniform(0.35, 0.55))), m]
        cursor_end = end
        segs = []
        for comp, months in zip(companies, lengths):
            sy, sm = cursor_end.year, cursor_end.month - months + 1
            while sm <= 0:
                sm += 12
                sy -= 1
            start = next_workday(date(sy, sm, 2) if sm == 1 else date(sy, sm, 1))
            segs.append((comp, start, cursor_end))
            cursor_end = start - timedelta(days=rng.choice([1, 15, 30, 60]))
            cursor_end = date(cursor_end.year, cursor_end.month, 1) - timedelta(days=1)
        segs.reverse()
        for idx, (comp, s, t) in enumerate(segs):
            if e.title in EXEC_CAREER:
                role, work = EXEC_CAREER[e.title][min(idx, len(EXEC_CAREER[e.title]) - 1)]
            elif e.group == "개발":
                track = e.track
                role, work = CAREER_ROLE[track][idx % len(CAREER_ROLE[track])]
                if e.track == "PM" and idx == 0:
                    role, work = CAREER_ROLE["BE"][0]
                work = era(work, s.year).format(d=rng.choice(DOMAINS))
            else:
                role, work = rng.choice(NONDEV_ROLE[e.group])
            rows.append((e, comp, s, t, role, work))
    return rows


# ------------------------------------------------------------------
# 4. 고객사·담당자 (가상의 회사, 실제 기관과 무관)
# ------------------------------------------------------------------
CUSTOMERS = [
    ("한빛캐피탈", [("김영희", "IT기획팀 차장", "02-6203-4112", "yhkim@hanbitcap.co.kr"),
                ("박정우", "여신관리팀 과장", "02-6203-4231", "jwpark@hanbitcap.co.kr")]),
    ("세운저축은행", [("이수경", "정보전략팀 팀장", "02-3149-2207", "sklee@sewoonbank.co.kr"),
                 ("정해성", "디지털금융팀 대리", "02-3149-2253", "hsjung@sewoonbank.co.kr")]),
    ("한결손해보험", [("오세훈", "보상시스템팀 부장", "02-2071-5530", "shoh@hangyeolins.co.kr"),
                 ("최지은", "IT운영팀 과장", "02-2071-5582", "jechoi@hangyeolins.co.kr")]),
    ("새롬물류", [("장민석", "물류정보팀 차장", "031-8045-1203", "msjang@saeromlogis.co.kr"),
              ("윤아름", "운영기획팀 대리", "031-8045-1251", "aryoon@saeromlogis.co.kr")]),
    ("다온커머스", [("이수현", "플랫폼개발실 실장", "02-6952-0071", "shlee@daoncommerce.com"),
               ("한소희", "정산운영팀 매니저", "02-6952-0145", "shhan@daoncommerce.com")]),
    ("누리헬스케어", [("정지민", "디지털헬스팀 팀장", "02-3410-7720", "jmjung@nurihealth.co.kr"),
                 ("배동건", "정보보호팀 과장", "02-3410-7761", "dgbae@nurihealth.co.kr")]),
    ("가람시청", [("박은지", "정보통신과 주무관", "043-720-3315", "ejpark@garam.go.kr"),
              ("임성규", "민원봉사과 팀장", "043-720-3122", "sglim@garam.go.kr")]),
    ("가람시설관리공단", [("강도윤", "시설운영부 과장", "043-730-1146", "dykang@garamfmc.or.kr")]),
    ("도담대학교", [("유혜원", "정보전산원 팀장", "041-550-1824", "hwyoo@dodam.ac.kr"),
               ("신승호", "학사지원팀 주임", "041-550-1207", "shshin@dodam.ac.kr")]),
    ("동진정밀", [("조현석", "생산기술팀 부장", "055-280-4410", "hscho@dongjinpm.co.kr"),
              ("남궁민", "품질보증팀 과장", "055-280-4472", "nkmin@dongjinpm.co.kr")]),
    ("청솔제약", [("권나연", "품질경영팀 차장", "043-261-5508", "nykwon@chungsolpharm.co.kr"),
              ("서영준", "전산팀 대리", "043-261-5534", "yjseo@chungsolpharm.co.kr")]),
    ("온누리마트", [("황보석진", "SCM기획팀 팀장", "02-2186-3390", "sjhwangbo@onnurimart.co.kr"),
               ("문지아", "IT지원팀 과장", "02-2186-3417", "jamoon@onnurimart.co.kr")]),
    ("한울에너지", [("송태경", "설비관리팀 차장", "052-219-6620", "tksong@hanulenergy.co.kr")]),
    ("미르교육", [("안소율", "에듀테크사업부 팀장", "02-578-9031", "syahn@mireedu.co.kr"),
              ("노현빈", "서비스개발팀 매니저", "02-578-9064", "hbnoh@mireedu.co.kr")]),
]

# ------------------------------------------------------------------
# 5. 프로젝트
#   (번호, 고객사, 이름, 유형, 착수, 종료, 중단, 기술, 인원, 주요 업무(평가 문구용), 고정 배치)
#   유형: SI 구축 / UP 고도화 / SM 운영·유지보수 / ISP 컨설팅
#   고정 배치: 시연 시나리오에 필요한 사람을 직무에 미리 지정 (직무: 이름)
# ------------------------------------------------------------------
PROJECTS = [
    # 2024년 착수, 2025년 이후 종료 → 이관 대상 (그 전에 끝난 2024년 프로젝트는 이관하지 않아 번호가 빔)
    ("P2024014", "가람시청", "가람시 스마트 민원포털 구축", "SI", "2024-08-01", "2025-03-31", None, "BE FE", 12,
     ["민원 신청 화면", "전자 결재 연계", "민원 처리 현황 통계", "본인인증 연계"], {}),
    ("P2024016", "새롬물류", "창고관리시스템(WMS) 고도화", "UP", "2024-09-02", "2025-02-28", None, "BE FE", 7,
     ["입출고 처리 화면", "재고 실사 기능", "바코드 스캐너 연동"], {}),
    ("P2024018", "도담대학교", "도담대학교 차세대 학사정보시스템 구축", "SI", "2024-10-02", "2025-08-29", None, "BE FE", 14,
     ["수강신청", "성적 관리", "등록금 고지·수납", "학적 변동 처리", "졸업 사정"], {"PM": "이정훈"}),
    ("P2024019", "청솔제약", "품질관리(QMS) 시스템 구축", "SI", "2024-11-01", "2025-05-30", None, "BE FE", 9,
     ["일탈 관리", "변경 관리", "시험 성적서 관리", "전자서명(GMP) 기능"], {}),
    ("P2024021", "다온커머스", "정산 배치 성능 개선", "UP", "2024-12-02", "2025-02-28", None, "BE DA", 5,
     ["판매자 정산 배치", "정산 집계 쿼리", "정산 대사 리포트"], {"PM": "박소연"}),
    # 2025년 착수
    ("P2025001", "한빛캐피탈", "한빛캐피탈 정보시스템 운영·유지보수(2025)", "SM", "2025-01-02", "2025-12-31", None, "BE", 4,
     ["여신 원장 배치", "고객 상담 화면", "월말 결산 지원"], {"PM": "황준기"}),
    ("P2025002", "세운저축은행", "세운저축은행 정보시스템 운영·유지보수(2025)", "SM", "2025-01-02", "2025-12-31", None, "BE", 3,
     ["수신 업무 화면", "대외기관 연계", "규제 보고 자료"], {"PM": "송기훈"}),
    ("P2025003", "온누리마트", "POS 연동 재고관리 시스템 구축", "SI", "2025-02-03", "2025-07-31", None, "BE FE", 9,
     ["POS 판매 데이터 수집", "점포별 재고 조회", "자동 보충 발주"], {}),
    ("P2025004", "한결손해보험", "보상업무 시스템 고도화", "UP", "2025-03-04", "2025-08-29", None, "BE FE", 7,
     ["보상 접수 화면", "지급 심사 배치", "손해사정 연계 API"], {}),
    ("P2025005", "동진정밀", "생산관리(MES) 구축 1단계", "SI", "2025-03-04", "2025-09-30", None, "BE FE", 10,
     ["작업 지시", "설비 가동 모니터링", "생산 실적 집계", "LOT 추적"], {"PM": "윤상철"}),
    ("P2025006", "누리헬스케어", "모바일 진료예약 앱 구축", "SI", "2025-04-01", "2025-09-30", None, "MO BE", 9,
     ["진료 예약 화면", "예약 알림 푸시", "병원 예약 API", "모바일 문진표"], {}),
    ("P2025007", "가람시설관리공단", "시설물 관리 정보화전략계획(ISP)", "ISP", "2025-04-01", "2025-06-30", None, "BE", 3,
     ["현행 업무 분석", "목표 시스템 설계", "이행 계획 수립"], {"PM": "최영미"}),
    ("P2025008", "미르교육", "학습관리시스템(LMS) 구축", "SI", "2025-05-02", "2025-11-28", "2025-08-14", "BE FE", 10,
     ["강좌 개설", "학습 진도 관리", "과제 제출"], {}),
    ("P2025009", "새롬물류", "배송관제 대시보드 구축", "UP", "2025-06-02", "2025-09-30", None, "FE BE", 6,
     ["배송 현황 지도", "지연 배송 알림", "기사별 배송 실적"], {}),
    ("P2025010", "한빛캐피탈", "비대면 대출 심사 자동화", "SI", "2025-06-02", "2025-12-31", None, "BE DA", 11,
     ["신용평가 연계", "심사 규칙 엔진", "대출 신청 화면", "심사 결과 통지"], {"PM": "김현주"}),
    ("P2025011", "다온커머스", "상품 추천 데이터 마트 구축", "UP", "2025-07-01", "2025-10-31", None, "DA BE", 5,
     ["구매 이력 데이터 마트", "추천 집계 배치", "추천 결과 API"], {"PM": "박소연"}),
    ("P2025012", "가람시청", "공공데이터 개방 포털 고도화", "UP", "2025-08-01", "2025-12-19", None, "BE FE", 7,
     ["데이터셋 등록 화면", "오픈 API 관리", "이용 통계"], {}),
    ("P2025013", "도담대학교", "학사정보시스템 안정화·유지보수", "SM", "2025-09-01", "2026-08-31", None, "BE", 4,
     ["수강신청 성능 점검", "성적 처리 지원", "학적 데이터 정비"], {"PM": "서태준"}),
    ("P2025014", "청솔제약", "전자결재·문서관리 연계", "UP", "2025-09-01", "2025-12-31", None, "BE", 5,
     ["결재 연계 인터페이스", "문서 버전 관리", "감사 추적 로그"], {}),
    ("P2025015", "한울에너지", "설비자산관리(EAM) 시스템 구축", "SI", "2025-10-01", "2026-06-30", None, "BE FE MO", 12,
     ["설비 대장 관리", "예방 정비 계획", "작업 지시 모바일 앱", "자재 재고 연계"], {"PM": "정재원"}),
    ("P2025016", "동진정밀", "생산관리(MES) 구축 2단계", "SI", "2025-10-01", "2026-04-30", None, "BE FE", 10,
     ["품질 검사 실적", "설비 보전 관리", "원자재 입고 검사", "생산 현황판"], {"PM": "윤상철"}),
    ("P2025017", "세운저축은행", "모바일뱅킹 앱 리뉴얼", "SI", "2025-11-03", "2026-05-29", None, "MO BE FE", 10,
     ["간편 로그인", "계좌 이체 화면", "비대면 계좌 개설", "앱 보안 모듈"], {}),
    ("P2025018", "온누리마트", "통합 회원·포인트 시스템 구축", "SI", "2025-12-01", "2026-07-31", None, "BE FE", 10,
     ["통합 회원 가입", "포인트 적립·사용", "제휴사 포인트 연동", "회원 등급 산정 배치"], {}),
    ("P2025019", "누리헬스케어", "원무·수납 시스템 고도화", "UP", "2025-10-13", "2026-01-30", None, "BE FE", 6,
     ["외래 수납 화면", "진료비 정산 배치", "실손보험 청구 연계"], {}),
    # 2026년 착수
    ("P2026001", "한빛캐피탈", "한빛캐피탈 정보시스템 운영·유지보수(2026)", "SM", "2026-01-02", "2026-12-31", None, "BE", 4,
     ["여신 원장 배치", "고객 상담 화면", "월말 결산 지원"], {"PM": "황준기"}),
    ("P2026002", "세운저축은행", "세운저축은행 정보시스템 운영·유지보수(2026)", "SM", "2026-01-02", "2026-12-31", None, "BE", 3,
     ["수신 업무 화면", "대외기관 연계", "규제 보고 자료"], {"PM": "송기훈"}),
    ("P2026003", "가람시청", "스마트 민원포털 운영·유지보수(2026)", "SM", "2026-01-02", "2026-12-31", None, "BE FE", 4,
     ["민원 신청 화면", "민원 처리 현황 통계"], {"PM": "양성훈"}),
    ("P2026004", "미르교육", "학습관리시스템(LMS) 2차 구축", "SI", "2026-01-05", "2026-07-31", None, "BE FE", 9,
     ["강좌 개설", "학습 진도 관리", "과제 제출·채점", "수료증 발급"], {}),
    ("P2026005", "한결손해보험", "차세대 보험금 청구 시스템 구축", "SI", "2026-02-02", "2026-08-31", None, "BE FE", 11,
     ["모바일 청구 접수", "청구 서류 OCR 연계", "지급 심사 화면", "지급 결과 알림"], {"PM": "박성진"}),
    ("P2026006", "누리헬스케어", "병원 통합예약 플랫폼 고도화", "UP", "2026-02-02", "2026-06-30", None, "MO BE", 7,
     ["다기관 예약 연동", "대기 순번 알림", "예약 변경·취소"], {}),
    ("P2026007", "새롬물류", "WMS 모바일 확장", "UP", "2026-04-01", "2026-10-30", None, "MO BE", 7,
     ["모바일 입고 검수", "피킹 지시 앱", "재고 이동 등록"], {"PM": "오진우"}),
    ("P2026008", "가람시설관리공단", "시설물 통합관리시스템 구축", "SI", "2026-06-01", "2027-02-26", None, "BE FE MO", 12,
     ["시설물 대장", "점검 일정 관리", "현장 점검 모바일 앱", "민원·하자 처리"], {"PM": "최영미"}),
    ("P2026009", "다온커머스", "오픈마켓 입점 연동 플랫폼 구축", "SI", "2026-05-04", "2026-12-31", "2026-08-14", "BE FE", 10,
     ["입점 신청 화면", "상품 연동 API", "주문 수집 배치"], {}),
    ("P2026010", "동진정밀", "품질검사 데이터 분석 시스템 구축", "UP", "2026-07-01", "2026-11-20", None, "DA BE", 6,
     ["검사 데이터 수집 배치", "불량 원인 분석 화면", "공정별 품질 지표"], {"PM": "박소연", "프로그래머": "한지원"}),
    ("P2026011", "청솔제약", "품질관리(QMS) 시스템 고도화", "UP", "2026-07-01", "2027-01-29", None, "BE FE", 7,
     ["CAPA 관리", "교육 이력 관리", "QMS 대시보드"], {}),
    ("P2026012", "한빛캐피탈", "여신관리시스템 차세대 구축", "SI", "2026-08-03", "2027-05-31", None, "BE FE DA", 14,
     ["여신 원장", "상환 스케줄 계산", "연체 관리", "데이터 이관", "여신 심사 화면"],
     {"PM": "김현주", "설계자": "김지훈#1", "프로그래머": "김지훈#2"}),
    ("P2026013", "도담대학교", "모바일 학생서비스 앱 구축", "SI", "2026-09-01", "2027-02-26", None, "MO BE", 9,
     ["모바일 학생증", "강의 시간표", "출결 확인", "학사 공지 푸시"], {}),
    ("P2026014", "온누리마트", "물류센터 자동발주 시스템 구축", "SI", "2026-09-01", "2027-03-31", None, "BE DA", 10,
     ["수요 예측 배치", "자동 발주 규칙", "발주 승인 화면", "협력사 EDI 연계"], {"PM": "이정훈"}),
    ("P2026015", "한울에너지", "설비자산관리(EAM) 운영·유지보수", "SM", "2026-07-01", "2027-06-30", None, "BE MO", 3,
     ["설비 대장 관리", "작업 지시 모바일 앱"], {"PM": "정재원"}),
    ("P2026016", "누리헬스케어", "개인정보 보호 강화 진단·개선", "UP", "2026-10-12", "2027-01-29", None, "BE", 5,
     ["개인정보 암호화", "접속 기록 관리", "권한 관리 개선"], {}),
    ("P2026017", "미르교육", "AI 학습 분석 정보화전략계획(ISP)", "ISP", "2026-11-02", "2027-01-29", None, "DA", 3,
     ["현행 데이터 분석", "AI 학습 분석 모델 검토", "이행 계획 수립"], {"PM": "한동욱"}),
    ("P2026018", "세운저축은행", "오픈뱅킹 연계 고도화", "UP", "2026-09-14", "2027-02-26", None, "BE MO", 7,
     ["오픈뱅킹 계좌 조회", "이체 한도 관리", "대외 API 게이트웨이"], {}),
    # 2027년 착수 (수주 확정, 착수 전)
    ("P2027001", "한빛캐피탈", "한빛캐피탈 정보시스템 운영·유지보수(2027)", "SM", "2027-01-04", "2027-12-31", None, "BE", 4,
     ["여신 원장 배치", "고객 상담 화면"], {"PM": "황준기"}),
    ("P2027002", "다온커머스", "오픈마켓 입점 연동 플랫폼 재착수", "SI", "2027-02-01", "2027-07-30", None, "BE FE", 0,
     [], {"PM": "송기훈"}),
    ("P2027003", "가람시청", "스마트 민원포털 운영·유지보수(2027)", "SM", "2027-01-04", "2027-12-31", None, "BE FE", 0,
     [], {}),
]

# 시연 시나리오용 추가 투입 (직원 이름, 프로젝트, 직무, 시작, 종료)
EXTRA_ASSIGNMENTS = [
    # 신입 박지안: 입문 교육을 마치고 12월 둘째 주 투입 예정 → 시작 전 투입 취소(B-12) 시연 대상
    ("박지안", "P2026012", "프로그래머", "2026-12-14", "2027-03-31"),
]

# 직무별 투입 구간 (프로젝트 기간 대비 비율) — "언제 들어가고 언제 나오는지"
TEMPLATES = {
    "SI": [("PL", 0, 1), ("분석가>설계자>프로그래머", 0, 1), ("분석가", 0, .25), ("설계자", .12, .45),
           ("프로그래머", .25, 1), ("프로그래머", .25, 1), ("프로그래머", .3, .95), ("테스터", .65, 1),
           ("프로그래머", .3, 1), ("설계자>프로그래머", .12, .95), ("테스터", .7, 1), ("프로그래머", .35, 1),
           ("프로그래머", .4, .9), ("프로그래머", .3, 1)],
    "UP": [("설계자>프로그래머", 0, 1), ("프로그래머", .15, 1), ("테스터", .7, 1), ("프로그래머", .2, 1),
           ("PL", 0, 1), ("프로그래머", .25, .95), ("프로그래머", .2, 1)],
    "SM": [("프로그래머", 0, 1), ("프로그래머", 0, 1), ("프로그래머", 0, 1)],
    "ISP": [("분석가", 0, 1), ("분석가>설계자", 0, 1), ("설계자", .4, 1)],
}
GRADE_RANK = {"초급": 1, "중급": 2, "고급": 3, "특급": 4, None: 0}
ROLE_GRADES = {"PL": (3, 4), "분석가": (2, 3), "설계자": (2, 3), "프로그래머": (1, 3), "테스터": (1, 2)}


class Proj:
    pass


def build_projects(customers):
    projs = []
    for row in PROJECTS:
        p = Proj()
        (p.id, p.customer, p.name, p.type, s, t, sus, tech, p.size, p.modules, p.fixed) = row
        p.start, p.end, p.suspend = d(s), d(t), d(sus) if sus else None
        p.actual_end = p.suspend or p.end
        p.tech = tech.split()
        for x in (p.start, p.end) + ((p.suspend,) if p.suspend else ()):
            assert is_workday(x), f"{p.id} 날짜가 휴일: {x}"
        projs.append(p)
    return projs


def frac_date(p, f):
    return p.start + timedelta(days=round((p.end - p.start).days * f))


def plan_slots(p):
    """프로젝트 하나의 직무 구간 목록 [(직무 체인, 시작일, 종료일)]"""
    if p.size == 0:
        return [("PM", p.start, p.end)] if "PM" in p.fixed else []
    slots = [("PM", p.start, p.end)]
    tmpl = TEMPLATES[p.type][: p.size - 1]
    for chain, a, b in tmpl:
        s = p.start if a == 0 else week_start(frac_date(p, a))
        t = p.end if b == 1 else week_end(frac_date(p, b))
        if s < t:
            slots.append((chain, s, t))
    return slots


def split_chain(chain, s, t):
    """'분석가>설계자>프로그래머' 같은 직무 전환을 기간별 투입으로 나눈다 (AS-31: 기존 투입 종료 후 새 직무)."""
    roles = chain.split(">")
    if len(roles) == 1:
        return [(roles[0], s, t)]
    cuts = {2: [.3], 3: [.25, .45]}[len(roles)]
    pieces, cur = [], s
    for i, r in enumerate(roles):
        if i < len(roles) - 1:
            end = week_end(s + timedelta(days=round((t - s).days * cuts[i])))
            if (end - cur).days < 20:  # 3주도 안 되는 직무는 두지 않고 다음 직무로 바로 시작
                continue
            pieces.append((r, cur, end))
            cur = week_start(end + timedelta(days=1))
        else:
            pieces.append((r, cur, t))
    return pieces


def staff(emps, projs):
    by_name = defaultdict(list)
    for e in emps:
        by_name[e.name].append(e)
    devs = [e for e in emps if e.group == "개발" and not e.exec and not e.new]
    busy = defaultdict(list)       # 직원 → [(시작, 종료, 프로젝트, 겸임가능)]
    history = defaultdict(set)     # 직원 → 일한 고객사
    assignments = []               # (직원, 프로젝트, 직무, 시작, 종료)

    def resolve(name):
        if "#" in name:
            n, i = name.split("#")
            return sorted(by_name[n], key=lambda x: x.id)[int(i) - 1]
        return by_name[name][0]

    def free(e, s, t, p, light):
        if e.hire > s - timedelta(days=14):
            return False
        if e.retire and t > e.retire:
            return False
        for (bs, bt, bp, blight) in busy[e]:
            if bp is p:
                continue
            if bs <= t and s <= bt and not (light or blight):
                return False
        return True

    def eligible(e, role, need):
        """직무별 자격: 등급과 전문 분야로 거른다 (기술등급은 직무 제한이 아니라 배치 기준, AS-03)."""
        g = GRADE_RANK[e.grade]
        if e.track == "PM":
            return False  # PM급 특급은 PM으로만 배치
        if role == "PL":
            return g >= 3 and e.track != "QA"
        if role in ("분석가", "설계자"):
            return g >= 2 and e.track != "QA"
        if role == "프로그래머":
            return e.track in need or (e.track == "BE" and "DA" in need) or (e.track == "DA" and "BE" in need)
        if role == "테스터":
            return e.track == "QA" or g == 1
        return True

    def pick(p, roles, s, t, light, exclude):
        role = roles[0]
        need = set(p.tech)
        cands = []
        for e in devs:
            if e in exclude or not free(e, s, t, p, light):
                continue
            if not all(eligible(e, r, need) for r in roles):
                continue
            score = 0.0
            if role == "테스터":
                score += 4 if e.track == "QA" else 0
            elif role in ("분석가", "설계자"):
                score += 2 if e.track in ("DA", "BE") else 0
                score += 1.5 if e.track in need else 0
            elif role == "PL":
                score += 3 if e.track in need else 0
            elif role == "프로그래머":
                score += 2 if e.track in need else 0
                score -= 1.5 if e.grade == "고급" else 0
            if p.customer in history[e]:
                score += 1.5
            idle = min((s - max([bt for (_, bt, _, _) in busy[e]] or [s - timedelta(days=90)])).days, 120)
            score += idle / 60
            score += rng.uniform(0, 1.2)
            cands.append((score, e))
        if not cands:
            return None
        cands.sort(key=lambda x: -x[0])
        return cands[0][1]

    def pick_pm(p, s, t):
        light = p.type in ("SM", "ISP")
        pool = [e for e in emps if e.group == "개발" and e.pm_capable]
        best = []
        for e in pool:
            if not free(e, s, t, p, light):
                continue
            score = (3 if e.track == "PM" else 0) + (1.5 if p.customer in history[e] else 0)
            if p.type in ("SM", "UP", "ISP") and e.track != "PM":
                score += 2
            score += rng.uniform(0, 1.5)
            best.append((score, e))
        if not best:  # 모두 바쁘면 작은 프로젝트 PM을 겸임 (AS-08)
            best = [(rng.random() - len(busy[e]) / 10, e) for e in pool
                    if e.hire <= s and not (e.retire and t > e.retire)]
        best.sort(key=lambda x: -x[0])
        return best[0][1]

    for p in sorted(projs, key=lambda x: (x.start, x.id)):
        slots = plan_slots(p)
        if p.suspend:  # 중단된 프로젝트 인원은 중단일 이후 다른 프로젝트에 배치된다
            slots = [(c, s, min(t, p.suspend)) for (c, s, t) in slots if s <= p.suspend]
        members = set()
        fixed = dict(p.fixed)
        for chain, s, t in slots:
            if p.start > TODAY and chain != "PM" and p.size == 0:
                continue
            light = p.type == "SM" and chain == "PM"
            first_role = chain.split(">")[0]
            if chain == "PM":
                e = resolve(fixed.pop("PM")) if "PM" in fixed else pick_pm(p, s, t)
                light = p.type in ("SM", "ISP")
            elif first_role in fixed:
                e = resolve(fixed.pop(first_role))
            elif chain.split(">")[-1] in fixed and ">" in chain:
                e = resolve(fixed.pop(chain.split(">")[-1]))
            else:
                e = pick(p, chain.split(">"), s, t, light, members)
                # 전 기간 비는 사람이 없으면 다른 프로젝트에서 철수한 뒤 몇 주 늦게 투입
                for weeks in (2, 4, 6, 8):
                    if e is not None:
                        break
                    s2 = week_start(s + timedelta(weeks=weeks))
                    if (t - s2).days < 45:
                        break
                    e = pick(p, chain.split(">"), s2, t, light, members)
                    if e is not None:
                        s = s2
                if e is None:
                    print(f"  [참고] {p.id} {chain} {s}~{t} 배치 가능 인원 없음 → 인원 축소")
                    continue
            members.add(e)
            history[e].add(p.customer)
            for role, rs, rt in split_chain(chain, s, t):
                assignments.append([e, p, role, rs, rt])
            busy[e].append((s, t, p, light))
        # PL이 초반 분석을 겸하는 경우 (AS-07 겸직)
        pl = [a for a in assignments if a[1] is p and a[2] == "PL"]
        if pl and p.type == "SI" and rng.random() < 0.6:
            e = pl[0][0]
            assignments.append([e, p, "분석가", p.start, week_end(frac_date(p, .2))])

    for name, pid, role, s, t in EXTRA_ASSIGNMENTS:
        p = next(x for x in projs if x.id == pid)
        assignments.append([resolve(name), p, role, d(s), d(t)])

    # 수행 중 프로젝트: 아직 먼 미래에 시작할 투입은 등록 전으로 본다
    assignments = [a for a in assignments if not (a[1].start <= TODAY and a[3] > PLAN_HORIZON)]
    # 착수 전 프로젝트: PM과 확정 인원만 (수주 확정 후 인력 배정 계획)
    # 중단된 프로젝트: AS-30 정리 (중단일 뒤 시작 → 삭제, 이어지는 투입 → 종료일 = 중단일)
    out, moved = [], []
    for a in assignments:
        e, p, role, s, t = a
        if p.suspend:
            if s > p.suspend:
                continue
            t = min(t, p.suspend)
        # 시연 기간에는 날짜 경계를 두지 않는다 (리허설과 시연 결과가 같도록)
        # 종료 → 12-11(금), 시작 → 12-14(월)로 옮겨 직무 전환이 끊기지 않게 한다
        if FREEZE[0] <= t <= FREEZE[1]:
            t = date(2026, 12, 11) if p.actual_end >= date(2026, 12, 11) else date(2026, 11, 20)
        late = FREEZE[0] <= s <= FREEZE[1]
        if late:
            s = date(2026, 12, 14)
        if t < s:
            continue
        out.append([e, p, role, s, t])
        if late:
            moved.append(out[-1])
    # 그 사람이 11-23 ~ 12-13에 다른 투입이 없으면 시작을 11-23(월)로 당긴다
    # (12-14로 미루기만 하면 직무 전환 사이에 3주 공백이 생기고 시연일 미투입 인원이 늘어난다)
    for a in moved:
        e, p = a[0], a[1]
        if p.start > EARLY_START:
            continue
        if not any(b is not a and b[0] is e and b[3] <= date(2026, 12, 13) and b[4] >= EARLY_START for b in out):
            a[3] = EARLY_START
    out = [tuple(a) for a in out]
    out.sort(key=lambda a: (a[1].id, a[3], a[0].id, a[2]))
    return out


# ------------------------------------------------------------------
# 6. 평가
# ------------------------------------------------------------------
WORK = {
    "PM": {5: ["프로젝트 전반을 책임지고 관리해 {m}까지 계획한 일정대로 오픈함",
               "변경 요청마다 영향과 일정을 근거를 들어 협의해 범위가 흔들리지 않았음",
               "위험 요소를 미리 보고하고 대안을 함께 제시해 의사결정이 빨랐음"],
           4: ["주간 보고가 정확하고 일정·이슈 관리가 안정적이었음",
               "요구사항 변경이 많았지만 우선순위를 정리해 오픈 일정을 지킴",
               "산출물 검토와 품질 관리를 꼼꼼히 챙김"],
           3: ["일정은 맞췄으나 막바지에 추가 요청이 몰려 품질 확인 기간이 짧았음",
               "이슈 대응은 무난했으나 범위 변경 협의가 늦어진 때가 있었음"],
           2: ["일정 지연 보고가 늦어 오픈 일정을 한 차례 조정함"]},
    "PL": {5: ["개발 표준과 공통 모듈을 먼저 정리해 팀 전체 개발 속도를 높임",
               "기술 이슈를 앞서 해결해 팀원들이 막힘 없이 {m} 개발을 진행함",
               "코드 리뷰를 꾸준히 운영해 통합테스트 결함이 크게 줄었음"],
           4: ["진척 관리를 꾸준히 해 일정 위험을 미리 알림",
               "{m} 기술 검토를 먼저 해 개발 방향을 빨리 정함",
               "신규 인원의 개발 환경 구성과 온보딩을 잘 지원함",
               "{m} 설계 방향을 잡고 팀원 질의에 빠르게 답함",
               "개발 범위와 일정을 현실적으로 조정해 무리 없이 마무리함"],
           3: ["개발 관리는 무난하나 변경 요청 반영이 늦어진 때가 있음",
               "팀원별 업무량 편차를 더 일찍 조정했으면 좋았음"],
           2: ["개발 범위 관리가 느슨해 막바지에 추가 작업이 몰림"]},
    "분석가": {5: ["현업 인터뷰를 체계적으로 진행해 요구사항 누락이 거의 없었음",
                "{m} 업무 흐름을 빠르게 파악해 요구사항을 명확하게 정리함"],
            4: ["요구사항 정의서를 기한 안에 작성하고 변경 이력도 잘 관리함",
                "{m} 업무 규칙을 사례 중심으로 정리해 설계자가 이해하기 쉬웠음",
                "현업 담당자와 회의 내용을 바로 정리해 확인받음"],
            3: ["요구사항 정리는 마쳤으나 일부 항목이 모호해 설계 단계에서 다시 확인함"],
            2: ["요구사항 누락이 있어 설계 이후 재작업이 생김"]},
    "설계자": {5: ["{m} 테이블과 화면 설계를 꼼꼼히 해 개발 중 설계 변경이 거의 없었음",
                "데이터 모델을 업무 규칙에 맞게 정규화해 이후 기능 추가가 쉬웠음"],
            4: ["설계 산출물을 표준에 맞게 작성하고 개발자 질의에 빠르게 답함",
                "{m} 화면 설계서에 예외 처리 기준까지 적어 개발 문의가 줄었음",
                "{m} 테이블 설계 변경 이력을 잘 관리함",
                "{m} 인터페이스 정의가 명확해 연계 개발이 순조로웠음"],
            3: ["설계 일정은 맞췄으나 일부 화면 설계가 늦게 확정됨"],
            2: ["설계 변경이 잦아 개발 일정에 영향을 줌"]},
    "프로그래머": {5: ["{m} 개발을 일정보다 먼저 마치고 다른 화면 개발까지 지원함",
                  "{m} 구현 품질이 높아 통합테스트에서 결함이 거의 나오지 않음",
                  "{m} 조회 성능 문제를 스스로 찾아 쿼리와 인덱스를 개선함",
                  "까다로운 {m} 로직을 맡아 예외 상황까지 꼼꼼히 처리함"],
              4: ["{m} 개발을 일정 안에 안정적으로 마침",
                  "맡은 {m} 기능을 요구사항대로 구현했고 결함 수정도 빠름",
                  "코드 리뷰 의견을 잘 반영하며 {m} 개발을 마무리함",
                  "{m} 개발 중 막히는 부분을 빨리 공유해 일정 지연이 없었음",
                  "{m} 단위테스트를 충실히 작성해 수정 이후에도 안정적이었음",
                  "{m} 공통 함수를 정리해 다른 개발자도 재사용할 수 있게 함",
                  "처음 맡은 {m} 업무도 빠르게 익혀 일정 안에 마침",
                  "{m} 운영 이관 문서를 꼼꼼히 작성함"],
              3: ["{m} 개발은 마쳤으나 결함 수정에 시간이 걸린 편임",
                  "{m} 개발 속도는 빠르나 코드 표준을 지키지 않은 부분이 있어 보완함",
                  "{m} 기능 일부가 요구사항과 달라 수정이 필요했음",
                  "기본 기능 구현은 무난하나 예외 처리 보완이 필요함",
                  "일정은 맞췄지만 단위테스트가 부족해 통합테스트 결함이 다소 나옴"],
              2: ["{m} 개발이 두 차례 지연되어 다른 인원이 일부를 나눠 맡음",
                  "요구사항을 잘못 이해해 {m} 일부를 다시 개발함"]},
    "테스터": {5: ["통합테스트 시나리오를 빠짐없이 작성해 오픈 전 주요 결함을 대부분 찾아냄",
                "{m} 경계값과 예외 경로까지 테스트해 운영 결함을 크게 줄임"],
            4: ["테스트 결과와 결함 내역을 정리해 개발자에게 빠르게 전달함",
                "{m} 테스트 케이스를 업무 흐름별로 정리해 누락을 줄임",
                "결함 재현 절차를 자세히 남겨 수정 시간이 짧아짐",
                "{m} 회귀 테스트를 반복 수행해 오픈 품질을 높임"],
            3: ["테스트 수행은 무난하나 결함 재현 절차 기록이 부족한 편임",
                "{m} 테스트 범위를 일부 놓쳐 오픈 후 결함이 나옴",
                "결함 등록은 충실하나 우선순위 구분이 부족했음"],
            2: ["테스트 일정이 밀려 일부 시나리오를 오픈 후에 수행함"]},
}
COMM = {5: ["팀원과 고객 사이에서 의견을 잘 조율하고 회의 내용을 빠르게 공유함",
            "모르는 부분을 적극적으로 묻고 자신이 아는 내용도 팀에 잘 나눔",
            "어려운 상황에서도 차분하게 소통해 팀 분위기를 안정시킴",
            "{m} 관련 질문에 늘 친절하게 답해 주어 신규 투입 인원이 빨리 적응함",
            "현업 담당자와 직접 일정을 조율해 불필요한 대기 시간이 없었음",
            "회의 전에 안건을 미리 정리해 와 논의가 짧고 분명하게 끝남",
            "다른 팀원의 일까지 살피며 먼저 도움을 제안함",
            "회의록과 결정 사항을 당일에 공유해 모두가 같은 내용을 알고 일할 수 있었음",
            "다른 파트 담당자에게 먼저 연락해 연계 이슈를 미리 정리함",
            "후배 개발자의 질문에 시간을 내어 차근차근 설명해 줌",
            "의견이 갈릴 때 양쪽 입장을 정리해 합의점을 찾아냄",
            "{m} 관련 쟁점을 현업과 직접 확인해 빠르게 결론을 냄"],
        4: ["진행 상황을 제때 공유하고 요청에 빠르게 응답함",
            "회의에서 의견을 분명하게 말하고 협업 태도가 좋음",
            "다른 파트와의 협의가 원활했음",
            "문서와 메신저로 작업 내용을 꼼꼼히 남겨 인수인계가 쉬웠음",
            "{m} 변경 사항을 관련 담당자에게 빠짐없이 알림",
            "일일 점검 회의에서 막힌 점을 솔직하게 말해 조치가 빨랐음",
            "요청받은 내용의 의도를 다시 확인하고 작업해 재작업이 적었음",
            "이견이 있을 때도 근거를 들어 차분히 설명함",
            "고객 문의에 정중하고 정확하게 응대함",
            "작업 전에 범위를 확인하고 끝나면 결과를 바로 알려 줌",
            "협업 요청에 늘 협조적이고 응답이 빠름",
            "{m} 진행 상황을 주간 회의에서 알기 쉽게 설명함",
            "모르는 부분은 바로 질문해 오해 없이 작업을 진행함",
            "질문에 성실하게 답하고 필요한 자료를 먼저 공유함",
            "업무를 넘길 때 필요한 내용을 빠짐없이 정리해 전달함",
            "이슈를 숨기지 않고 일찍 알려 대응할 시간을 벌어 줌",
            "다른 사람의 의견을 끝까지 듣고 자기 생각을 정리해 말함"],
        3: ["필요한 내용은 공유하지만 진행 상황 보고가 늦을 때가 있음",
            "말로는 잘 공유하지만 문서로 남기는 부분이 부족함",
            "다른 파트와의 협의를 다른 사람에게 미루는 편임",
            "바쁠 때 응답이 늦어 일정 확인이 어려웠던 적이 있음",
            "문제를 혼자 해결하려다 공유가 늦어진 적이 있음",
            "회의 중 의견 표현이 적어 생각을 파악하기 어려울 때가 있음",
            "메신저 응답이 늦어 협업 대기 시간이 생긴 적이 있음",
            "작업 내용 기록이 부족해 인수인계에 시간이 걸림"],
        2: ["이슈 공유가 늦어 일정 조정에 어려움이 있었음",
            "요청 사항을 확인하지 않고 진행해 재작업이 생긴 적이 있음"]}
CUSTOMER_WORK = {5: ["현업 요구를 정확히 이해하고 {m}에 반영해 현업 만족도가 높았음",
                     "오픈 이후 안정화 대응이 빨라 업무 공백이 없었음",
                     "{m} 개선으로 실제 업무 처리 시간이 눈에 띄게 줄었음",
                     "{m} 요구사항을 업무 담당자보다 더 꼼꼼히 챙겨 줌",
                     "기존 업무 방식의 문제점까지 짚어 {m} 개선안을 제안함"],
                 4: ["요청한 기능을 기한 안에 반영하고 결과물 품질도 안정적임",
                     "{m} 관련 문의에 정확하게 답변해 줌",
                     "테스트 기간 중 요청한 수정 사항을 빠르게 처리함",
                     "{m} 사용자 교육 자료를 알기 쉽게 만들어 현업 적응이 빨랐음",
                     "{m} 오류를 신속하게 원인 분석해 조치함",
                     "일정 변경 요청에도 범위를 조정해 오픈 일정을 지켜 줌",
                     "{m} 화면이 현업 업무 흐름에 맞게 구성됨"],
                 3: ["기능은 요구대로 구현됐으나 일부 화면 사용성이 아쉬움",
                     "결과물은 무난하나 문의 응답이 늦을 때가 있었음",
                     "{m} 일부 기능이 오픈 직전에 수정되어 현업 확인 시간이 부족했음",
                     "요구사항 해석에 차이가 있어 몇 차례 다시 설명이 필요했음"],
                 2: ["오픈 직후 결함이 많아 현업 불편이 있었음",
                     "{m} 일정이 지연되어 현업 업무 일정에 영향이 있었음"]}
CUSTOMER_COMM = {5: ["보고가 명확하고 현업 담당자와의 소통이 매우 원활함",
                     "회의마다 결정 사항을 정리해 공유해 줘 신뢰가 감",
                     "어려운 요청도 가능한 대안을 먼저 제시해 줘 협의가 수월했음",
                     "현업 부서마다 다른 의견을 잘 정리해 합의를 이끌어 냄"],
                 4: ["요청 사항과 진행 상황을 명확하게 공유함", "현업 의견을 귀담아듣고 대안을 제시함",
                     "주간 보고 내용이 충실하고 이해하기 쉬움", "문의에 빠르게 회신해 줌",
                     "현업 담당자를 존중하는 태도로 응대함"],
                 3: ["진행 상황 공유가 조금 더 자주 있었으면 함",
                     "전문 용어가 많아 현업이 이해하기 어려운 설명이 있었음"],
                 2: ["연락이 닿지 않는 때가 있어 일정 협의가 어려웠음"]}

PEER_ONLY = {  # 동료 시선의 문구 (PM을 평가할 때)
    "PM": {5: ["팀원 의견을 잘 듣고 고객 요청을 정리해 전달해 줘 일하기 편했음",
               "무리한 일정 요청을 고객과 잘 조율해 팀을 보호해 줌"],
           4: ["업무 분장이 명확하고 필요한 결정을 빠르게 내려 줌", "이슈가 생기면 먼저 나서서 고객과 협의함",
               "고객 요청의 우선순위를 정리해 줘 무엇부터 할지 분명했음",
               "{m} 일정이 밀릴 때 인력을 재배치해 부담을 나눠 줌",
               "주간 회의에서 팀원 의견을 듣고 일정에 반영해 줌"],
           3: ["업무 지시가 자주 바뀌어 혼선이 있었던 때가 있음"],
           2: ["팀원 업무량을 잘 살피지 못함"]},
}


def score(mu, bias):
    return max(1, min(5, round(rng.gauss(mu + bias, 0.55))))


def band(s):
    return 2 if s <= 2 else s


TEXT_USE = defaultdict(int)  # 전체에서 덜 쓴 문구를 먼저 골라 같은 문장이 몰리지 않게 한다
RECEIVED = defaultdict(set)  # 직원 → 이미 받은 문구 (한 사람의 평가 이력에 같은 문장이 반복되지 않게)


def pick_text(bank, s, p, used, who):
    options = bank[band(s)]
    got = RECEIVED[who.id]
    fresh = ([o for o in options if o not in used and o not in got]
             or [o for o in options if o not in got] or [o for o in options if o not in used] or options)
    low = min(TEXT_USE[o] for o in fresh)
    text = rng.choice([o for o in fresh if TEXT_USE[o] <= low + 1])
    TEXT_USE[text] += 1
    used.add(text)
    got.add(text)
    return text.format(m=rng.choice(p.modules)) if p.modules else text.replace("{m} ", "").replace("{m}", "")


def main_role(assigns):
    roles = {a[2] for a in assigns}
    for r in ("PM", "PL"):
        if r in roles:
            return r
    return max(assigns, key=lambda a: (a[4] - a[3]).days)[2]


def active_on(e, day):
    return e.retire is None or e.retire >= day


def build_evaluations(projs, assigns, contacts):
    evals = []
    EVAL_MODE = {"P2025008": "pm", "P2026007": "pm", "P2026009": "none", "P2026010": "none"}
    for p in projs:
        if p.actual_end >= date(2026, 11, 1):
            continue
        mode = EVAL_MODE.get(p.id, "full")
        if mode == "none":
            continue
        pa = defaultdict(list)
        for a in assigns:
            if a[1] is p:
                pa[a[0]].append(a)
        pm = next((e for e, xs in pa.items() if any(x[2] == "PM" for x in xs)), None)
        if pm is None:
            continue
        used = set()
        members = sorted(pa, key=lambda e: e.id)
        # PM평가: PM → 팀원 전원
        for e in members:
            if e is pm:
                continue
            day = add_workdays(p.actual_end, rng.randint(4, 10))
            if not active_on(e, day):
                continue
            role = main_role(pa[e])
            w, c = score(e.work_mu, 0), score(e.comm_mu, 0)
            evals.append((p, "PM", e, pm, None, None, w, pick_text(WORK[role], w, p, used, e),
                          c, pick_text(COMM, c, p, used, e), day))
        if mode == "pm":
            continue
        # 고객평가: 발주처 담당자 → PM·PL·핵심 인원, 입력은 PM
        cs = contacts[p.customer]
        contact = cs[0] if len(cs) == 1 or rng.random() < 0.6 else cs[1]
        key = [pm] + [e for e in members if e is not pm and main_role(pa[e]) == "PL"]
        others = sorted((e for e in members if e not in key),
                        key=lambda e: -sum((a[4] - a[3]).days for a in pa[e]))
        key += others[: rng.randint(1, 2) if p.type in ("SI", "UP") else 1]
        for e in key:
            day = add_workdays(p.actual_end, rng.randint(7, 15))
            if not active_on(e, day):
                continue
            w, c = score(e.work_mu, .15), score(e.comm_mu, .15)
            evals.append((p, "고객", e, None, contact, pm, w, pick_text(CUSTOMER_WORK, w, p, used, e),
                          c, pick_text(CUSTOMER_COMM, c, p, used, e) if rng.random() < 0.8 else None, day))
        # 동료평가: PM이 아닌 참여자 → 같은 시기에 일한 동료 1~3명 (PM 포함 가능)
        for ev in members:
            if ev is pm:
                continue
            day = add_workdays(p.actual_end, rng.randint(3, 12))
            if not active_on(ev, day) or rng.random() < 0.2:
                continue  # 평가 실시 여부는 강제하지 않음 (AS-12)
            s1, t1 = min(a[3] for a in pa[ev]), max(a[4] for a in pa[ev])
            mates = [e for e in members if e is not ev and active_on(e, day)
                     and min(a[3] for a in pa[e]) <= t1 and s1 <= max(a[4] for a in pa[e])]
            rng.shuffle(mates)
            for e in mates[: rng.randint(1, 3)]:
                role = main_role(pa[e])
                bank = PEER_ONLY.get(role, WORK.get(role))
                w, c = score(e.work_mu, .2), score(e.comm_mu, .2)
                wt = pick_text(bank, w, p, used, e) if rng.random() < 0.7 else None
                ct = pick_text(COMM, c, p, used, e) if rng.random() < 0.55 else None
                evals.append((p, "동료", e, ev, None, None, w, wt, c, ct, day))
    return evals


# ------------------------------------------------------------------
# 검증 (애플리케이션·트리거가 맡는 업무 규칙을 데이터가 지키는지)
# ------------------------------------------------------------------
def validate(emps, skills, careers, projs, assigns, evals):
    errs = []
    for e in emps:
        if e.id[:4] != str(e.hire.year) or e.id[4:] == "0000":
            errs.append(f"직원번호 규칙 {e.id}")
        if not is_workday(e.hire):
            errs.append(f"입사일 휴일 {e.name} {e.hire}")
        if e.group == "개발" and e.grade and grade_by_career(e, e.retire or TODAY) != e.grade:
            print(f"  [참고] 등급 차이 {e.name} {e.grade} (경력 기준 {grade_by_career(e, e.retire or TODAY)})")
        age_at_hire = e.hire.year - e.birth
        if age_at_hire < 20:
            errs.append(f"입사 나이 {e.name}")
    by_emp = defaultdict(list)
    for (e, comp, s, t, *_) in careers:
        if not (s <= t < e.hire):
            errs.append(f"경력 기간 {e.name} {s}~{t}")
        by_emp[e].append((s, t))
    for e, xs in by_emp.items():
        xs.sort()
        for (a, b), (c, _) in zip(xs, xs[1:]):
            if c <= b:
                errs.append(f"경력 겹침 {e.name}")
    pm_count = defaultdict(set)
    seen = defaultdict(list)
    for (e, p, role, s, t) in assigns:
        if not (p.start <= s <= t <= p.actual_end):
            errs.append(f"투입 기간 {p.id} {e.name} {role} {s}~{t}")
        if s < e.hire:
            errs.append(f"입사 전 투입 {e.name}")
        if e.group != "개발":
            errs.append(f"비개발 투입 {e.name}")
        if e.retire and t > e.retire:
            errs.append(f"퇴직 후 투입 {e.name}")
        if e.retire and t > TODAY:
            errs.append(f"퇴직자 미종료 투입 {e.name}")
        if role == "PM":
            pm_count[p.id].add(e)
        for (s2, t2) in seen[(e, p, role)]:
            if s2 <= t and s <= t2:
                errs.append(f"같은 직무 겹침 {e.name} {p.id} {role}")
        seen[(e, p, role)].append((s, t))
        for x in (s, t):
            if FREEZE[0] <= x <= FREEZE[1] and x not in (p.start, p.end):
                errs.append(f"시연 기간 날짜 경계 {p.id} {e.name} {x}")
    for pid, s in pm_count.items():
        if len(s) > 1:
            errs.append(f"PM 2명 {pid}")
    if len({(e.id, sk) for e, sk in skills}) != len(skills):
        errs.append("직원 기술 중복")
    known = {n for n, _ in SKILLS}
    errs += [f"없는 기술 {sk}" for _, sk in skills if sk not in known]
    part = {(a[0], a[1]) for a in assigns}
    pms = {(a[0], a[1]) for a in assigns if a[2] == "PM"}
    keys = set()
    for (p, typ, ee, er, ct, inp, w, wt, c, cc, day) in evals:
        if (ee, p) not in part:
            errs.append(f"피평가자 비참여 {p.id} {ee.name}")
        if not active_on(ee, day):
            errs.append(f"퇴직자 평가 {ee.name}")
        if day <= p.actual_end or day >= TODAY:
            errs.append(f"평가일 {p.id} {day}")
        if typ == "PM" and (er, p) not in pms:
            errs.append("PM평가 평가자 PM 아님")
        if typ == "동료" and ((er, p) in pms or (er, p) not in part or er is ee):
            errs.append("동료평가 평가자 오류")
        if typ == "고객" and (inp, p) not in pms:
            errs.append("고객평가 입력자 PM 아님")
        k = (p.id, typ, ee.id, er.id if er else None, ct[0] if ct else None)
        if k in keys:
            errs.append(f"평가 중복 {k}")
        keys.add(k)
    return errs


def stats(emps, projs, assigns, evals):
    print("\n[월별 수행 중 프로젝트 수 / 투입 인원(개발 재직 기준)]")
    m = date(2025, 1, 15)
    while m <= date(2027, 1, 15):
        act = [p for p in projs if p.start <= m <= p.actual_end]
        ppl = {a[0] for a in assigns if a[3] <= m <= a[4]}
        devs = [e for e in emps if e.group == "개발" and e.hire <= m and active_on(e, m)]
        print(f"  {m:%Y-%m}  프로젝트 {len(act):2d}  투입 {len(ppl):2d}/{len(devs)}명")
        m = date(m.year + (m.month == 12), m.month % 12 + 1, 15)
    for day in (TODAY, DEMO_DAY):
        st = defaultdict(int)
        for p in projs:
            st[status(p, day)] += 1
        ppl = {a[0] for a in assigns if a[3] <= day <= a[4]}
        print(f"\n[{day}] 상태 {dict(st)}  투입 인원 {len(ppl)}명")
    print(f"\n직원 {len(emps)} (재직 {sum(e.status == '재직' for e in emps)}) / 프로젝트 {len(projs)} / "
          f"투입 {len(assigns)} / 참여 {len({(a[0], a[1]) for a in assigns})} / 평가 {len(evals)}")


def status(p, day):
    if day < p.start:
        return "예정"
    if day <= p.actual_end:
        return "수행 중"
    return "중단" if p.suspend else "종료"


# ------------------------------------------------------------------
# SQL 출력
# ------------------------------------------------------------------
def q(s):
    return "NULL" if s is None else "'" + str(s).replace("'", "''") + "'"


def dt(x):
    return f"DATE '{x.isoformat()}'"


def write_sql(emps, skills, careers, projs, assigns, evals, crypto):
    L = []
    w = L.append
    years = defaultdict(int)
    for p in projs:
        years[int(p.id[1:5])] = max(years[int(p.id[1:5])], int(p.id[5:]))
    act = sum(e.status == "재직" for e in emps)
    w(f"""-- ============================================================
-- MJU Database Project
-- File: 02_insert_data.sql
-- DBMS: Oracle 12c+
-- Purpose: Insert initial/demo data
--
-- 이 파일은 database/seed/generate_seed.py 로 생성했습니다. 직접 고치지 말고 생성기를 고친 뒤 다시 만드세요.
--
-- [가정] 프로젝트 가이드의 회사 규모를 그대로 따릅니다.
--   - ㈜프람트솔루션: 2011년 설립 SI 업체, 재직 {act}명 = 개발 70 + 마케팅 9 · 경영관리 13 · 연구개발 8
--     퇴직자 {len(emps) - act}명은 이력 보존을 위해 함께 적재 (재직 여부 = 퇴직, 로그인 불가)
--   - 개발자 70명이 월 평균 10개 안팎의 프로젝트를 동시에 수행
--     (구축 SI · 고도화 · 연간 운영·유지보수 SM · 정보화전략계획 ISP)
--   - 시스템 도입 시 2025-01-01 이후 종료된 프로젝트부터 이관 (DAR-019)
--     → 2024년 착수분은 원래 번호를 유지해 번호가 비어 있음 (P2024014, P2024016 ...)
--   - 데이터 기준일 {TODAY}, 최종 시연일 {DEMO_DAY}: 두 날짜 사이에는 착수·종료·투입 경계가 없음
--     (그 사이에 시작할 투입은 {EARLY_START}(월)로 당기고, 그날 다른 투입이 있으면 2026-12-14(월)로 미룸)
--   - 투입 시점은 직무별로 다름: 분석가·설계자는 초반, 프로그래머는 중반, 테스터는 후반, PM·PL은 전 기간
--   - 고객사·담당자·이전 직장은 모두 가상의 이름이며 실제 기관과 무관
--
-- Password / RRN_Encrypted / RRN_Hash는 SeedCryptoTool로 생성했습니다 (가상 주민번호).
-- 실행 시 백엔드와 같은 암호화 키를 사용해야 합니다.
-- 초기 비밀번호: 경영진 Manager123! / 그 외 Employee123!
-- ============================================================

-- 예상하지 못한 SQL 오류가 발생하면 실행을 중단합니다.
WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK

SET DEFINE OFF
SET SQLBLANKLINES ON
SET FEEDBACK OFF

-- ============================================================
-- 1. IdCounter — 연도별 마지막 프로젝트 번호
-- ============================================================
""")
    for y in sorted(years):
        w(f"INSERT INTO IdCounter (CounterType, CounterYear, LastNo) VALUES ('프로젝트', {y}, {years[y]});")

    w(f"""
-- ============================================================
-- 2. Employee — 재직 {act}명 + 퇴직 {len(emps) - act}명
-- 직원번호 = 입사연도 + 연도별 순번 (이관 전에 퇴사한 직원 몫으로 번호가 빈 곳이 있음)
-- 기술등급은 경영진이 경력을 보고 부여 (대략 총 경력 4년 미만 초급 / 10년 미만 중급 / 19년 미만 고급 / 그 이상 특급, 석사 +2년·박사 +4년)
-- 2026-11-02 입사한 신입 2명은 아직 등급 미부여
-- ============================================================
""")
    cols = ("EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, "
            "FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus")
    for e in emps:
        pw, enc, hs = crypto[e.email]
        memo = " / ".join(x for x in [e.group, e.title or None, e.grade, e.status if e.retire else None,
                                      f"마지막 근무일 {e.retire}" if e.retire else None] if x)
        w(f"-- {e.name} ({memo})")
        w(f"INSERT INTO Employee ({cols}) VALUES ({q(e.id)}, {q(e.email)}, {q(pw)}, {q(e.name)}, "
          f"{q(enc)}, {q(hs)}, {q(e.edu)}, {dt(e.hire)}, {q(e.group)}, {q(e.auth)}, {q(e.grade)}, {q(e.status)});")

    w("""
-- ============================================================
-- 3. Skill — 국내 SI 현장에서 쓰는 기술 목록
-- ============================================================
""")
    for name, cat in SKILLS:
        w(f"INSERT INTO Skill (SkillName, Category) VALUES ({q(name)}, {q(cat)});")

    w("""
-- ============================================================
-- 4. Customer / CustomerContact — 발주처와 고객평가를 하는 담당자
-- ============================================================
""")
    for cname, _ in CUSTOMERS:
        w(f"INSERT INTO Customer (CustomerName) VALUES ({q(cname)});")
    w("")
    for cname, people in CUSTOMERS:
        for (nm, title, tel, mail) in people:
            info = f"{title} · {tel} · {mail}"
            assert len(info) <= 100
            w(f"INSERT INTO CustomerContact (CustomerID, ContactName, ContactInfo) "
              f"SELECT CustomerID, {q(nm)}, {q(info)} FROM Customer WHERE CustomerName = {q(cname)};")

    w(f"""
-- ============================================================
-- 5. Career — 입사 전 경력 (모든 종료일 < 입사일, 같은 직원 경력끼리 겹치지 않음)
-- 신입 입사자는 경력 없음, 비개발 직원 일부는 아직 등록하지 않음
-- ============================================================
""")
    for (e, comp, s, t, role, work) in sorted(careers, key=lambda r: (r[0].id, r[2])):
        w(f"INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) "
          f"VALUES ({q(e.id)}, {q(comp)}, {dt(s)}, {dt(t)}, {q(role)}, {q(work)});")

    w(f"""
-- ============================================================
-- 6. EmployeeSkill — 직원 본인이 등록한 보유 기술
-- 정성우(신입)는 아직 미등록, 마케팅·경영관리 직원은 등록하지 않음
-- ============================================================
""")
    for e, sname in sorted(skills, key=lambda x: (x[0].id, x[1])):
        w(f"INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT {q(e.id)}, SkillID FROM Skill WHERE SkillName = {q(sname)};")

    w(f"""
-- ============================================================
-- 7. Project — {len(projs)}건 (상태는 저장하지 않고 날짜로 계산, AS-22)
-- 기준일 {DEMO_DAY} 상태:""")
    for stname in ("수행 중", "종료", "중단", "예정"):
        ids = [p.id for p in projs if status(p, DEMO_DAY) == stname]
        w(f"--   {stname} {len(ids)}건: {', '.join(ids)}")
    w("-- ============================================================\n")
    for p in projs:
        note = {"SI": "구축", "UP": "고도화", "SM": "운영·유지보수", "ISP": "컨설팅"}[p.type]
        if p.suspend:
            note += f", {p.suspend} 중단"
        w(f"-- {p.id} {p.name} ({note})")
        w(f"INSERT INTO Project (ProjectID, ProjectName, CustomerID, StartDate, EndDate, SuspendDate) "
          f"SELECT {q(p.id)}, {q(p.name)}, CustomerID, {dt(p.start)}, {dt(p.end)}, "
          f"{dt(p.suspend) if p.suspend else 'NULL'} FROM Customer WHERE CustomerName = {q(p.customer)};")

    w("""
-- ============================================================
-- 8. Participation — 직원·프로젝트마다 1건 (투입이 1건 이상 있는 참여만, DAR-020)
-- ============================================================
""")
    parts = sorted({(a[1].id, a[0].id) for a in assigns})
    for pid, eid in parts:
        w(f"INSERT INTO Participation (EmployeeID, ProjectID) VALUES ({q(eid)}, {q(pid)});")

    w("""
-- ============================================================
-- 9. Assignment — 직무·기간별 투입
-- 같은 사람이 직무를 바꾸면 기존 투입을 끝내고 새로 등록 (예: 분석가 → 설계자 → 프로그래머, AS-31)
-- PL이 초반 분석가를 겸하는 경우 기간이 겹침 (직무가 다르면 허용, AS-07)
-- 중단된 프로젝트는 중단일 기준으로 정리된 상태 (AS-30)
-- ============================================================
""")
    cur = None
    for (e, p, role, s, t) in assigns:
        if p is not cur:
            w(f"-- {p.id} {p.name}")
            cur = p
        w(f"INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) "
          f"VALUES ({q(e.id)}, {q(p.id)}, {q(role)}, {dt(s)}, {dt(t)}) /* {e.name} */;")

    w("""
-- ============================================================
-- 10. Evaluation — 종료된 프로젝트의 고객·PM·동료 평가
-- 평점: 1 매우 미흡 · 2 미흡 · 3 보통 · 4 우수 · 5 매우 우수 (DAR-015)
-- 평가일은 실제 종료일 이후 (DAR-014). 고객평가는 PM이 대리 입력 (AS-13)
-- 평가 대기: P2026010(11/20 종료, 평가 전) / P2026007(PM평가만 완료, 고객·동료 평가 전)
-- 중단 프로젝트 P2025008은 PM평가만, P2026009는 평가 없음
-- ============================================================
""")
    cur = None
    for (p, typ, ee, er, ct, inp, wsc, wt, csc, cm, day) in sorted(evals, key=lambda x: (x[0].id, x[10], x[1], x[2].id)):
        if p is not cur:
            w(f"-- {p.id} {p.name}")
            cur = p
        if typ == "고객":
            w(f"INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, "
              f"EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) "
              f"SELECT {q(p.id)}, '고객', {q(ee.id)}, NULL, cc.ContactID, {q(inp.id)}, {wsc}, {q(wt)}, {csc}, {q(cm)}, "
              f"{dt(day)} FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID "
              f"WHERE c.CustomerName = {q(p.customer)} AND cc.ContactName = {q(ct[0])};")
        else:
            w(f"INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, "
              f"EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) "
              f"VALUES ({q(p.id)}, {q(typ)}, {q(ee.id)}, {q(er.id)}, NULL, NULL, {wsc}, {q(wt)}, {csc}, {q(cm)}, {dt(day)});")

    w("""
COMMIT;

SET FEEDBACK ON
PROMPT ============================================================
PROMPT 02_insert_data.sql completed successfully.
PROMPT ============================================================""")
    SQL_OUT.write_text("\n".join(L) + "\n", encoding="utf-8")
    print(f"→ {SQL_OUT.relative_to(ROOT)} ({len(L)}줄)")


def build_all():
    emps = build_employees()
    skills = build_skills(emps)
    careers = build_careers(emps)
    contacts = {c: people for c, people in CUSTOMERS}
    projs = build_projects(contacts)
    assigns = staff(emps, projs)
    evals = build_evaluations(projs, assigns, contacts)
    errs = validate(emps, skills, careers, projs, assigns, evals)
    if errs:
        print("\n[규칙 위반]")
        for x in errs:
            print("  " + x)
        sys.exit(1)
    return emps, skills, careers, projs, assigns, evals


def main():
    mode = sys.argv[1] if len(sys.argv) > 1 else "stats"
    emps, skills, careers, projs, assigns, evals = build_all()
    if mode == "csv":
        CSV_IN.parent.mkdir(parents=True, exist_ok=True)
        with CSV_IN.open("w", encoding="utf-8", newline="") as f:
            f.write("email,rrn,password\n")
            for e in emps:
                f.write(f"{e.email},{e.rrn},{e.password}\n")
        print(f"→ {CSV_IN} ({len(emps)}명)")
    elif mode == "sql":
        crypto = {}
        with CSV_CRYPTO.open(encoding="utf-8") as f:
            for row in csv.DictReader(f):
                crypto[row["email"]] = (row["passwordHash"], row["rrnEncrypted"], row["rrnHash"])
        missing = [e.email for e in emps if e.email not in crypto]
        if missing:
            sys.exit(f"암호화 값이 없는 직원: {missing[:5]} … csv 단계부터 다시 실행하세요")
        write_sql(emps, skills, careers, projs, assigns, evals, crypto)
    stats(emps, projs, assigns, evals)


if __name__ == "__main__":
    main()
