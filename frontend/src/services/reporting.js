export function periodError(from, to) {
  if (Boolean(from) !== Boolean(to)) return '조회 시작일과 종료일을 함께 입력해 주세요.'
  if (from && from > to) return '조회 종료일은 시작일보다 빠를 수 없습니다.'
  return ''
}

export function historyDateError(date, today) {
  if (!date) return '조회 날짜를 선택해 주세요.'
  if (date > today) return '오늘 또는 과거 날짜만 조회할 수 있습니다.'
  return ''
}
