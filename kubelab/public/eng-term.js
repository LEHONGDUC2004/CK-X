// Silent automatic English-only terminal input engine.
// Automatically detects and reverses BOTH UniKey/EVKey Telex and VNI inside xterm.js terminals,
// with zero UI clutter, while keeping Vietnamese working normally outside the terminal.
window.engTerm = (() => {
  const TABLE = {}
  function addGroup(chars, base, mod) {
    for (let i = 0; i < chars.length; i++) {
      TABLE[chars[i]] = [base, mod, i]
      const up = chars[i].toUpperCase()
      if (up !== chars[i]) TABLE[up] = [base.toUpperCase(), mod, i]
    }
  }
  addGroup('aáàảãạ', 'a', '')
  addGroup('ăắằẳẵặ', 'a', 'breve')
  addGroup('âấầẩẫậ', 'a', 'circum')
  addGroup('eéèẻẽẹ', 'e', '')
  addGroup('êếềểễệ', 'e', 'circum')
  addGroup('iíìỉĩị', 'i', '')
  addGroup('oóòỏõọ', 'o', '')
  addGroup('ôốồổỗộ', 'o', 'circum')
  addGroup('ơớờởỡợ', 'o', 'horn')
  addGroup('uúùủũụ', 'u', '')
  addGroup('ưứừửữự', 'u', 'horn')
  addGroup('yýỳỷỹỵ', 'y', '')
  TABLE['đ'] = ['d', 'dbar', 0]
  TABLE['Đ'] = ['D', 'dbar', 0]
  for (const ch of 'aeiouyAEIOUY') delete TABLE[ch]

  const TELEX_TONES = ['', 's', 'f', 'r', 'x', 'j']
  const VNI_TONES = ['', '1', '2', '3', '4', '5']

  const isVi = ch => Object.hasOwn(TABLE, ch)
  const hasVi = str => { for (const ch of str) if (isVi(ch)) return true; return false }
  const isWordBreak = ch => /[\s\r\n\t\/\\.,;:!?'"`()\[\]{}<>=|&@#$%^*+~-]/.test(ch)

  // Unambiguous plain-ASCII signatures:
  // - If plain 'w' or vowel+[sfrxj] or aa/ee/oo/dd arrives WITHOUT UniKey intercepting, IME cannot be Telex -> VNI!
  // - If a vowel+[1-5] or [aeo]6 or [ou]7 or a8 or d9 arrives WITHOUT UniKey intercepting, IME cannot be VNI -> Telex!
  const PLAIN_TELEX_PAIR_RE = /([aeiouy][sfrxj]|aa|ee|oo|dd|aw|ow|uw)/i
  const PLAIN_VNI_PAIR_RE = /([aeiouy][1-5]|[aeo]6|[ou]7|a8|d9)/i

  let detectedMode = 'telex'

  function decodeBurst(bsCount, text, mode, extraInWord) {
    // Standalone 'ư'/'Ư' (bs=0) ONLY happens in Telex when pressing 'w'/'W'
    if (bsCount === 0 && (text === 'ư' || text === 'Ư')) {
      detectedMode = 'telex'
      return { out: text === 'ư' ? 'w' : 'W', extraInWord }
    }
    const tones = mode === 'vni' ? VNI_TONES : TELEX_TONES
    let out = ''
    let toneKey = ''
    let modSuffix = ''
    let addedMods = 0

    for (const ch of text) {
      const info = TABLE[ch]
      if (!info) { out += ch; continue }
      const [base, mod, tone] = info
      const upper = base === base.toUpperCase() && base !== base.toLowerCase()
      out += base
      if (mod) {
        if (mode === 'vni') {
          const mk = mod === 'circum' ? '6' : mod === 'horn' ? '7' : mod === 'breve' ? '8' : '9'
          if (text.length === 1) { out += mk; addedMods++ }
          else { modSuffix += mk; addedMods++ }
        } else {
          if (mod === 'circum' || mod === 'dbar') {
            if (text.length === 1) { out += base; addedMods++ }
            else { modSuffix += base; addedMods++ }
          } else if (mod === 'breve' || mod === 'horn') {
            if (bsCount === 0 && base.toLowerCase() === 'u') {
              out = out.slice(0, -1) + (upper ? 'W' : 'w')
            } else {
              const wk = upper ? 'W' : 'w'
              if (text.length === 1) { out += wk; addedMods++ }
              else { modSuffix += wk; addedMods++ }
            }
          }
        }
      }
      if (tone && !toneKey) {
        const tk = tones[tone]
        toneKey = (upper && mode === 'telex') ? tk.toUpperCase() : tk
      }
    }

    const finalText = out + modSuffix + toneKey
    const realBs = bsCount > 0 ? bsCount + extraInWord : 0
    const newExtra = bsCount > 0 ? Math.max(0, finalText.length - text.length) : extraInWord + addedMods
    return {
      out: '\x7f'.repeat(realBs) + finalText,
      extraInWord: newExtra
    }
  }

  function createFilter(send) {
    let buf = ''
    let timer = null
    let extraInWord = 0
    let recentPlain = ''

    function observePlain(str) {
      if (str.startsWith('\x1b')) { recentPlain = ''; return }
      for (const ch of str) {
        if (isWordBreak(ch)) {
          extraInWord = 0
          recentPlain = ''
          continue
        }
        if (ch === '\x7f' || ch === '\b') {
          recentPlain = recentPlain.slice(0, -1)
          continue
        }
        if (ch === 'w' || ch === 'W') {
          // Plain 'w' passing unintercepted means Telex is NOT active -> VNI (or EN)
          detectedMode = 'vni'
        }
        recentPlain = (recentPlain + ch).slice(-8)
        if (PLAIN_TELEX_PAIR_RE.test(recentPlain)) detectedMode = 'vni'
        else if (PLAIN_VNI_PAIR_RE.test(recentPlain)) detectedMode = 'telex'
      }
    }

    function flush() {
      timer = null
      if (!buf) return
      const chunk = buf
      buf = ''
      if (!hasVi(chunk)) {
        if (chunk === '\x7f' && extraInWord > 0) extraInWord--
        observePlain(chunk)
        send(chunk)
        return
      }
      let bs = 0
      while (bs < chunk.length && (chunk[bs] === '\x7f' || chunk[bs] === '\b')) bs++
      const rest = chunk.slice(bs)
      const decoded = decodeBurst(bs, rest, detectedMode, extraInWord)
      extraInWord = decoded.extraInWord ?? extraInWord
      recentPlain = ''
      send(decoded.out)
    }

    return function onData(data) {
      if (buf) {
        if (data.startsWith('\x1b') || data === '\r' || data === '\n' || data === '\t' || data === ' ') {
          clearTimeout(timer)
          flush()
          extraInWord = 0
          recentPlain = ''
          send(data)
          return
        }
        buf += data
        clearTimeout(timer)
        let bs = 0
        while (bs < buf.length && (buf[bs] === '\x7f' || buf[bs] === '\b')) bs++
        const rest = buf.slice(bs)
        if (bs > 0 && rest.length >= bs && hasVi(rest)) {
          flush()
        } else if (bs === 0 && hasVi(buf)) {
          flush()
        } else {
          timer = setTimeout(flush, 26)
        }
        return
      }

      if (hasVi(data)) {
        buf = data
        flush()
        return
      }

      if (data === '\x7f' || data === '\b') {
        buf = data
        timer = setTimeout(flush, 26)
        return
      }

      observePlain(data)
      send(data)
    }
  }

  // No visible toggle button needed — silent auto-protection is always active.
  function mountToggle() {}

  return { createFilter, mountToggle, getDetectedMode: () => detectedMode }
})()
