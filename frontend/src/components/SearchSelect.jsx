import { useId, useMemo, useState } from 'react'

const LIMIT = 50

// A select that can be searched by typing, for lists that grow with the company (employees, projects).
// The chosen key is submitted through a hidden input named `name`, so it works inside plain forms.
// Pass `value` + `onChange` to control it, or `defaultValue` to let it manage itself.
export default function SearchSelect({
  items, getKey, getLabel, getDetail, isDisabled, name, value, defaultValue = '', onChange,
  placeholder = '이름 또는 번호로 검색', emptyLabel, noMatch = '검색 결과가 없습니다.', id,
}) {
  const [own, setOwn] = useState(defaultValue)
  const selectedKey = value ?? own
  const selected = items.find((item) => getKey(item) === selectedKey)
  const [text, setText] = useState(null)
  const [open, setOpen] = useState(false)
  const [active, setActive] = useState(0)
  const listId = useId()
  const query = (text ?? '').trim().toLowerCase()
  const matches = useMemo(() => (query
    ? items.filter((item) => `${getLabel(item)} ${getKey(item)}`.toLowerCase().includes(query))
    : items), [items, query, getKey, getLabel])
  const options = [...(emptyLabel ? [null] : []), ...matches.slice(0, LIMIT)]

  function choose(item) {
    const key = item ? getKey(item) : ''
    if (value === undefined) setOwn(key)
    onChange?.(key)
    setText(null); setOpen(false)
  }
  function keyDown(event) {
    if (event.key === 'ArrowDown' || event.key === 'ArrowUp') {
      event.preventDefault()
      setOpen(true)
      setActive((current) => (current + (event.key === 'ArrowDown' ? 1 : -1) + options.length) % Math.max(options.length, 1))
    } else if (event.key === 'Enter' && open) {
      event.preventDefault()
      const item = options[active]
      if (item !== undefined && !(item && isDisabled?.(item))) choose(item)
    } else if (event.key === 'Escape') {
      setText(null); setOpen(false)
    }
  }
  const shown = text ?? (selected ? `${getLabel(selected)} · ${getKey(selected)}` : '')
  return <div className="search-select">
    <input id={id} role="combobox" aria-expanded={open} aria-controls={listId} aria-autocomplete="list" autoComplete="off"
      value={shown} placeholder={selected || !emptyLabel ? placeholder : emptyLabel}
      onFocus={(event) => { event.target.select(); setOpen(true) }}
      onChange={(event) => { setText(event.target.value); setActive(emptyLabel && event.target.value ? 1 : 0); setOpen(true) }}
      onBlur={() => { if (text === '' && emptyLabel) choose(null); setText(null); setOpen(false) }}
      onKeyDown={keyDown} />
    {name && <input type="hidden" name={name} value={selectedKey} />}
    {open && <ul className="search-select-list" id={listId} role="listbox">
      {options.map((item, index) => {
        const key = item ? getKey(item) : ''
        const disabled = Boolean(item && isDisabled?.(item))
        return <li key={key || '__empty'} role="option" aria-selected={key === selectedKey} aria-disabled={disabled}
          className={`${index === active ? 'active' : ''} ${disabled ? 'disabled' : ''}`}
          onMouseDown={(event) => event.preventDefault()} onMouseEnter={() => setActive(index)}
          onClick={() => { if (!disabled) choose(item) }}>
          {item ? <><strong>{getLabel(item)}</strong><span>{key}{getDetail ? ` · ${getDetail(item)}` : ''}</span></> : <strong>{emptyLabel}</strong>}
        </li>
      })}
      {!matches.length && <li className="search-select-empty">{noMatch}</li>}
      {matches.length > LIMIT && <li className="search-select-empty">{matches.length - LIMIT}개 더 있습니다. 검색어를 더 입력해 주세요.</li>}
    </ul>}
  </div>
}
